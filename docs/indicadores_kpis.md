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

## 2. Quantidade de Produtos Vendidos

**Objetivo**: Identificar quais produtos têm maior volume de vendas.

**Métricas**:
- Quantidade Total Vendida
- Número de Pedidos
- Valor Total de Vendas
- Preço Médio

**Agrupamento**: Por Produto, Categoria, Subcategoria e Período

**Arquivo**: `scripts/queries/kpi_02_quantidade_produtos_vendidos.sql`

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

## 5. Top 10 Produtos Mais Vendidos

**Objetivo**: Identificar os produtos com maior volume de vendas.

**Métricas**:
- Quantidade Total Vendida
- Número de Pedidos
- Valor Total de Vendas
- Preço Médio
- Total de Descontos
- Percentual de Desconto

**Arquivo**: `scripts/queries/kpi_05_top10_produtos_vendidos.sql`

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

## 9. Taxa de Conversão de Pedidos

**Objetivo**: Analisar a eficiência dos processos de vendas.

**Métricas**:
- Total de Pedidos
- Total de Clientes
- Valor Total de Vendas
- Ticket Médio
- Pedidos por Cliente
- Taxa de Conversão Completa

**Segmentação**: Por Tipo de Pedido (Online/Offline) e Status

**Arquivo**: `scripts/queries/kpi_09_taxa_conversao_pedidos.sql`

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

- **KPIs 1, 6, 10**: Foco em análise temporal e tendências
- **KPIs 2, 5, 7**: Foco em produtos e categorias
- **KPI 3**: Foco em comportamento do cliente
- **KPIs 4, 8**: Foco em geografia e pessoas
- **KPI 9**: Foco em eficiência operacional

## Próximos Passos

1. Criar dashboards visuais para cada KPI
2. Implementar alertas automáticos para variações significativas
3. Adicionar análises comparativas (ano anterior, período anterior)
4. Implementar previsões usando machine learning

