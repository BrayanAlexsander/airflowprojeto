# Modelo Multidimensional - AdventureWorks Data Warehouse

## Visão Geral

O Data Warehouse implementa um modelo estrela (Star Schema) otimizado para análises de vendas. O modelo é composto por uma tabela de fatos central (FactVendas) e cinco dimensões (DimTempo, DimProduto, DimCliente, DimVendedor, DimTerritorio).

## Diagrama Estrela

```
                    ┌─────────────┐
                    │  DimTempo   │
                    └──────┬──────┘
                           │
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
┌───────▼──────┐  ┌────────▼────────┐  ┌─────▼──────┐
│ DimProduto   │  │   FactVendas    │  │DimCliente  │
└───────┬──────┘  └────────┬────────┘  └─────┬──────┘
        │                  │                  │
        │         ┌────────┴────────┐         │
        │         │                  │         │
┌───────▼─────────▼──────┐  ┌────────▼─────────▼──────┐
│   DimVendedor          │  │   DimTerritorio         │
└────────────────────────┘  └─────────────────────────┘
```

## Estrutura do Modelo

### Tabela de Fatos (Fact Table)

**FactVendas**: Centraliza todas as transações de vendas
- Contém métricas de negócio (quantidades, valores, descontos)
- Contém chaves estrangeiras para todas as dimensões
- Armazena informações de cada linha de pedido de venda

### Dimensões (Dimension Tables)

1. **DimTempo**: Hierarquia temporal
   - Níveis: Ano → Semestre → Trimestre → Mês → Dia
   - Atributos: Nome do mês, dia da semana, indicadores de fim de semana/feriado

2. **DimProduto**: Hierarquia de produtos
   - Níveis: Categoria → Subcategoria → Produto
   - Atributos: Nome, número, cor, tamanho, peso, preço, modelo

3. **DimCliente**: Informações de clientes
   - Atributos: Nome, email, telefone, endereço, cidade, país, território
   - Tipo: Pessoa física ou loja

4. **DimVendedor**: Informações de vendedores
   - Atributos: Nome, email, telefone, território, meta de vendas, bônus, comissão

5. **DimTerritorio**: Regiões geográficas
   - Atributos: Nome do território, país, grupo regional

## Hierarquias

### Hierarquia Temporal
```
Ano
 └── Semestre
      └── Trimestre
           └── Mês
                └── Dia
```

### Hierarquia de Produtos
```
Categoria
 └── Subcategoria
      └── Produto
```

### Hierarquia Geográfica
```
Grupo Regional
 └── País
      └── Território
```

## Granularidade

A granularidade da tabela de fatos é:
- **Uma linha por item de pedido de venda**
- Identificada por: SalesOrderID + SalesOrderDetailID

## Métricas

### Métricas Aditivas
- OrderQty (Quantidade)
- LineTotal (Total da linha)
- SubTotal (Subtotal)
- TaxAmt (Imposto)
- Freight (Frete)
- TotalDue (Total devido)
- DiscountAmount (Desconto)

### Métricas Semi-Aditivas
- NetAmount (Valor líquido)

### Métricas Não-Aditivas
- UnitPrice (Preço unitário)
- UnitPriceDiscount (Desconto unitário)

## Vantagens do Modelo

1. **Simplicidade**: Modelo estrela é fácil de entender e consultar
2. **Performance**: Menos joins necessários para análises
3. **Flexibilidade**: Permite análises em múltiplas dimensões
4. **Manutenibilidade**: Estrutura clara e bem documentada

## Considerações de Design

1. **Chaves Surrogadas**: Todas as dimensões usam chaves surrogadas para independência do sistema origem
2. **Slowly Changing Dimensions (SCD)**: Dimensões implementam SCD Type 2 para histórico
3. **Índices**: Índices estratégicos para otimizar consultas comuns
4. **Campos Calculados**: Alguns campos são calculados automaticamente (DiscountAmount, NetAmount)

