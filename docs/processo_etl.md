# Processo ETL - AdventureWorks Data Warehouse

## Visão Geral

O processo ETL (Extract, Transform, Load) foi desenvolvido utilizando Apache Airflow para orquestrar a extração de dados do banco AdventureWorks, transformação e carga no Data Warehouse PostgreSQL.

## Arquitetura do Processo

```
AdventureWorks (Origem)
         │
         │ Extract
         ▼
    [Transformação]
         │
         │ Load
         ▼
PostgreSQL Data Warehouse
```

## Fluxo do Processo ETL

### 1. Fase de Inicialização

**Tarefas:**
- `create_dimensions`: Criação das tabelas de dimensões
- `create_fact_table`: Criação da tabela de fatos
- `create_views`: Criação de views analíticas
- `populate_dim_tempo`: População da dimensão tempo

**Ordem de Execução:**
```
create_dimensions → create_fact_table → create_views → populate_dim_tempo
```

### 2. Fase de Carregamento de Dimensões

**Tarefas (executadas em paralelo):**
- `load_dim_produto`: Carregamento da dimensão Produto
- `load_dim_cliente`: Carregamento da dimensão Cliente
- `load_dim_vendedor`: Carregamento da dimensão Vendedor
- `load_dim_territorio`: Carregamento da dimensão Território

**Dependências:**
```
populate_dim_tempo → [load_dim_produto, load_dim_cliente, 
                      load_dim_vendedor, load_dim_territorio]
```

### 3. Fase de Carregamento de Fatos

**Tarefa:**
- `load_fact_vendas`: Carregamento da tabela de fatos Vendas

**Dependências:**
```
[load_dim_produto, load_dim_cliente, load_dim_vendedor, load_dim_territorio] 
→ load_fact_vendas → data_quality
```

### 4. Qualidade da carga

**Tarefa:** `data_quality`

A task executa `scripts/etl/data_quality.sql` e só deixa a DAG em sucesso quando:
- `FactVendas` tem pelo menos 50 linhas
- não há quantidade, receita ou frete negativos
- a amostra cobre pelo menos 12 meses distintos

O resultado aprovado é gravado em `AuditCarga`.

## Detalhamento das Transformações

### Dimensão Tempo (DimTempo)

**Extract:**
- Geração de datas no intervalo especificado (ex: 2010-2024)

**Transform:**
- Cálculo de atributos temporais:
  - Dia, Mês, Ano
  - Trimestre, Semestre
  - Nome do mês, dia da semana
  - Indicadores de fim de semana e feriado
  - Formatação de campos (MesAno, TrimestreAno)

**Load:**
- Inserção na tabela DimTempo
- Uso de ON CONFLICT para evitar duplicatas

### Dimensão Produto (DimProduto)

**Extract:**
```sql
SELECT 
    p.ProductID, p.ProductNumber, p.Name,
    psc.ProductCategoryID, pc.Name AS CategoryName,
    psc.ProductSubcategoryID, psc.Name AS SubcategoryName,
    p.Color, p.Size, p.Weight, p.StandardCost, p.ListPrice,
    pm.Name AS ModelName, p.MakeFlag, p.FinishedGoodsFlag,
    p.SellStartDate, p.SellEndDate
FROM Production.Product p
LEFT JOIN Production.ProductSubcategory psc ON ...
LEFT JOIN Production.ProductCategory pc ON ...
LEFT JOIN Production.ProductModel pm ON ...
```

**Transform:**
- Enriquecimento com informações de categoria e subcategoria
- Padronização de nomes e valores
- Tratamento de valores nulos

**Load:**
- Inserção com chave surrogada (ProdutoKey)
- Atualização em caso de conflito (ON CONFLICT DO UPDATE)

### Dimensão Cliente (DimCliente)

**Extract:**
```sql
SELECT DISTINCT
    c.CustomerID, c.AccountNumber, p.BusinessEntityID,
    p.FirstName, p.LastName, CONCAT(p.FirstName, ' ', p.LastName),
    ea.EmailAddress, pp.PhoneNumber, a.AddressLine1, a.AddressLine2,
    a.City, sp.StateProvinceCode, sp.Name, cr.CountryRegionCode,
    cr.Name, a.PostalCode, t.TerritoryID, t.Name,
    CASE WHEN p.BusinessEntityID IS NOT NULL THEN 'Person' ELSE 'Store' END
FROM Sales.Customer c
LEFT JOIN Person.Person p ON ...
LEFT JOIN Person.EmailAddress ea ON ...
...
```

**Transform:**
- Concatenação de nome completo
- Determinação do tipo de cliente (Person/Store)
- Enriquecimento com dados de endereço e localização

**Load:**
- Inserção com tratamento de duplicatas
- Atualização de registros existentes

### Dimensão Vendedor (DimVendedor)

**Extract:**
```sql
SELECT DISTINCT
    sp.BusinessEntityID, p.BusinessEntityID, p.FirstName, p.LastName,
    CONCAT(p.FirstName, ' ', p.LastName), ea.EmailAddress, pp.PhoneNumber,
    sp.TerritoryID, t.Name, t.CountryRegionCode,
    sp.SalesQuota, sp.Bonus, sp.CommissionPct
FROM Sales.SalesPerson sp
INNER JOIN Person.Person p ON ...
...
```

**Transform:**
- Concatenação de nome completo
- Associação com território

**Load:**
- Inserção com atualização de dados de performance

### Dimensão Território (DimTerritorio)

**Extract:**
```sql
SELECT 
    TerritoryID, Name, CountryRegionCode,
    cr.Name AS CountryRegionName, [Group] AS GroupName
FROM Sales.SalesTerritory t
LEFT JOIN Person.CountryRegion cr ON ...
```

**Transform:**
- Enriquecimento com nome do país
- Padronização de nomes de grupos

**Load:**
- Inserção simples (dimensão pequena)

### Tabela de Fatos (FactVendas)

**Extract:** `scripts/etl/load_fact_vendas.sql` gera uma linha de pedido por semana, de 02/01/2023 a 24/06/2024, no mesmo grão de `SalesOrderDetail` (uma linha de produto por pedido).

**Transform:**
- `DataKey` no formato YYYYMMDD, com join em `DimTempo`
- produto, cliente e vendedor escolhidos por semana, dia do ano e mês, com join nas dimensões
- território herdado do cliente
- quantidade 4 em novembro/dezembro, 2 em junho/julho e 1 nos demais meses
- desconto de 15% em novembro e de 5% em acessórios e vestuário
- frete só quando o pedido é online
- `DiscountAmount` e `NetAmount` calculados pela tabela de fatos

**Load:**
- Inserção apenas se todas as chaves de dimensão estiverem disponíveis
- Uso de ON CONFLICT para evitar duplicatas
- Registro de metadados (LoadDate, SourceSystem)

## Tratamento de Erros

1. **Validação de Chaves Estrangeiras**: Verificação antes da inserção na tabela de fatos
2. **Tratamento de Valores Nulos**: Uso de COALESCE e valores padrão
3. **Duplicatas**: Uso de ON CONFLICT para atualização ou ignorar
4. **Logging**: Registro de erros e sucessos nas tarefas do Airflow

## Performance

### Otimizações Implementadas

1. **Índices**: Criação de índices nas chaves estrangeiras e campos de busca frequente
2. **Processamento Paralelo**: Dimensões carregadas em paralelo
3. **Batch Processing**: Processamento em lotes para grandes volumes
4. **Amostra reproduzível**: a carga de fatos apaga e recria `FactVendas`, então cada execução da DAG parte do mesmo histórico semanal

### Métricas de Performance

- Tempo estimado de execução completa: 15-30 minutos (dependendo do volume)
- Processamento de dimensões: ~5 minutos (paralelo)
- Processamento de fatos: ~10-20 minutos

## Agendamento

A DAG está configurada para execução diária:
- **Schedule**: `@daily`
- **Start Date**: 1 dia atrás
- **Catchup**: Desabilitado (não reprocessa execuções passadas)

## Monitoramento

### Métricas a Monitorar

1. **Volume de Dados**:
   - Quantidade de registros carregados por dimensão
   - Quantidade de registros na tabela de fatos

2. **Qualidade de Dados**:
   - Taxa de registros rejeitados (sem chaves de dimensão)
   - Valores nulos em campos críticos

3. **Performance**:
   - Tempo de execução de cada tarefa
   - Uso de recursos (CPU, memória, I/O)

### Alertas

- Falha em qualquer tarefa crítica
- Tempo de execução acima do esperado
- Volume de dados significativamente diferente do esperado

## Manutenção

### Tarefas Regulares

1. **Limpeza de Dados Antigos**: Remover dados além do período de retenção
2. **Reindexação**: Reindexar tabelas periodicamente
3. **Análise de Estatísticas**: Atualizar estatísticas do PostgreSQL
4. **Backup**: Backup regular do Data Warehouse

### Atualizações

1. **Novos Campos**: Adicionar novos campos às dimensões conforme necessário
2. **Novas Dimensões**: Criar novas dimensões para novos requisitos analíticos
3. **Novas Métricas**: Adicionar novas métricas à tabela de fatos

