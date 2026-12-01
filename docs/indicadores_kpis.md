# Indicadores (KPIs) - AdventureWorks Data Warehouse

## Visão Geral

Este documento descreve os 10 indicadores (KPIs) implementados para análise de negócios do Data Warehouse AdventureWorks.

## 1. Total de Vendas por Período

**Objetivo**: Analisar o desempenho de vendas ao longo do tempo em diferentes granularidades.

**Métricas**:
- Total de Pedidos
- Quantidade Total Vendida
- Total de Vendas Brutas
- Total de Vendas Líquidas
- Total de Descontos
- Ticket Médio

**Granularidades**: Dia, Mês, Trimestre, Ano

**Arquivo**: `scripts/queries/kpi_01_total_vendas_periodo.sql`

## 2. Margem Bruta Estimada

**Objetivo**: Separar produtos que vendem muito dos que realmente geram resultado. A margem usa a receita da linha e o custo padrão do produto.

**Métricas**:
- Quantidade Vendida
- Receita
- Custo Estimado (quantidade × StandardCost)
- Margem Bruta
- Margem Percentual

**Agrupamento**: Por Categoria, Subcategoria e Produto

**Arquivo**: `scripts/queries/kpi_02_margem_bruta.sql`

## 3. Ticket Médio por Cliente

**Objetivo**: Entender o comportamento de compra dos clientes.

**Métricas**:
- Total de Pedidos por Cliente
- Valor Total Gasto
- Ticket Médio
- Primeira e Última Compra
- Dias entre Primeira e Última Compra

**Arquivo**: `scripts/queries/kpi_03_ticket_medio_cliente.sql`

## 4. Vendas por Região/Território

**Objetivo**: Analisar a distribuição geográfica das vendas.

**Métricas**:
- Total de Pedidos
- Total de Clientes
- Total de Vendedores
- Quantidade Total Vendida
- Valor Total de Vendas
- Ticket Médio
- Vendas por Cliente

**Agrupamento**: Por Território, País, Grupo Regional e Período

**Arquivo**: `scripts/queries/kpi_04_vendas_por_regiao.sql`

## 5. Concentração de Receita (Pareto)

**Objetivo**: Medir quanto da receita depende de poucos produtos. O indicador ordena os itens pela receita e marca a classe A quando a participação acumulada chega a 80%.

**Métricas**:
- Receita do produto
- Participação percentual
- Participação acumulada
- Classe Pareto (Classe A ou cauda longa)

**Arquivo**: `scripts/queries/kpi_05_concentracao_receita.sql`

## 6. Crescimento de Vendas (Mês a Mês)

**Objetivo**: Analisar a tendência de crescimento ou queda das vendas.

**Métricas**:
- Total de Vendas do Mês
- Total de Vendas do Mês Anterior
- Variação Absoluta
- Variação Percentual
- Tendência (Crescimento/Queda/Estável)

**Arquivo**: `scripts/queries/kpi_06_crescimento_vendas.sql`

## 7. Vendas por Categoria de Produto

**Objetivo**: Analisar o desempenho por categoria e subcategoria de produtos.

**Métricas**:
- Total de Pedidos
- Total de Produtos Diferentes
- Quantidade Total Vendida
- Valor Total de Vendas
- Ticket Médio
- Total de Descontos
- Percentual de Desconto Médio

**Agrupamento**: Por Categoria, Subcategoria, Ano e Trimestre

**Arquivo**: `scripts/queries/kpi_07_vendas_por_categoria.sql`

## 8. Performance de Vendedores

**Objetivo**: Avaliar o desempenho individual dos vendedores.

**Métricas**:
- Total de Pedidos
- Total de Clientes Atendidos
- Total de Vendas Realizadas
- Ticket Médio
- Vendas por Cliente
- Percentual de Meta Atingida
- Bônus Recebido
- Percentual de Comissão

**Arquivo**: `scripts/queries/kpi_08_performance_vendedores.sql`

## 9. Frete e Desconto por Canal

**Objetivo**: Comparar o peso do frete e do desconto na receita, separando pedidos online de pedidos de loja. Descontos sobem em novembro; frete aparece só no canal online.

**Métricas**:
- Total de Pedidos
- Receita
- Total de Descontos
- Total de Frete
- Desconto sobre a receita
- Frete sobre a receita

**Segmentação**: Por Ano, Mês e Canal (Online ou Loja)

**Arquivo**: `scripts/queries/kpi_09_frete_e_desconto.sql`

## 10. Análise de Sazonalidade

**Objetivo**: Identificar padrões sazonais nas vendas.

**Métricas**:
- Total de Pedidos
- Total de Clientes
- Quantidade Total Vendida
- Valor Total de Vendas
- Ticket Médio
- Tipo de Dia (Dia Útil/Fim de Semana)
- Percentual do Ano (por trimestre)

**Análises**:
- Vendas por Mês e Dia da Semana
- Comparação de Vendas por Trimestre
- Vendas em Dias Úteis vs Fins de Semana

**Arquivo**: `scripts/queries/kpi_10_analise_sazonalidade.sql`

## Como Executar os KPIs

### Via Airflow

1. Ative a DAG `kpi_calculations`
2. Execute manualmente ou aguarde o agendamento diário
3. Verifique os logs de cada tarefa

### Via SQL Direto

1. Conecte-se ao banco Data Warehouse:
```bash
docker exec -it airflowprojeto-postgres_dw-1 psql -U dw_user -d adventureworks_dw
```

2. Execute o script desejado:
```sql
\i scripts/queries/kpi_01_total_vendas_periodo.sql
```

### Via Python (usando psycopg2)

```python
import psycopg2

conn = psycopg2.connect(
    host="localhost",
    port=5433,
    database="adventureworks_dw",
    user="dw_user",
    password="dw_password"
)

cur = conn.cursor()
with open('scripts/queries/kpi_01_total_vendas_periodo.sql', 'r') as f:
    cur.execute(f.read())
    
results = cur.fetchall()
for row in results:
    print(row)
```

## Interpretação dos Resultados

Cada KPI fornece insights específicos:

- **KPIs 1, 6 e 10**: tendência, crescimento e sazonalidade
- **KPI 2**: resultado (margem), não só volume
- **KPI 3**: comportamento do cliente
- **KPIs 4 e 8**: território e vendedor, incluindo meta
- **KPI 5**: concentração da receita em poucos produtos
- **KPI 7**: mix por categoria
- **KPI 9**: custo comercial do canal (frete e desconto)

## Próximos Passos

1. Criar dashboards visuais para cada KPI
2. Implementar alertas automáticos para variações significativas
3. Adicionar análises comparativas (ano anterior, período anterior)
4. Implementar previsões usando machine learning

