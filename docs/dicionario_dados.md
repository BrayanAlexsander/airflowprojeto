# Dicionário de Dados - AdventureWorks Data Warehouse

## 1. Dimensões

### 1.1 DimTempo
Dimensão temporal para análise de vendas por período.

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| DataKey | INTEGER | Chave primária (formato YYYYMMDD) | 20240101 |
| Data | DATE | Data completa | 2024-01-01 |
| Dia | INTEGER | Dia do mês (1-31) | 1 |
| Mes | INTEGER | Mês do ano (1-12) | 1 |
| Ano | INTEGER | Ano (4 dígitos) | 2024 |
| Trimestre | INTEGER | Trimestre (1-4) | 1 |
| Semestre | INTEGER | Semestre (1-2) | 1 |
| NomeMes | VARCHAR(20) | Nome do mês | January |
| NomeDiaSemana | VARCHAR(20) | Nome do dia da semana | Monday |
| DiaSemana | INTEGER | Dia da semana (0-6) | 1 |
| MesAno | VARCHAR(7) | Mês e ano (YYYY-MM) | 2024-01 |
| TrimestreAno | VARCHAR(7) | Trimestre e ano | 2024-Q1 |
| IsFimDeSemana | BOOLEAN | Indica se é fim de semana | FALSE |
| IsFeriado | BOOLEAN | Indica se é feriado | FALSE |

### 1.2 DimProduto
Dimensão de produtos com informações detalhadas.

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| ProdutoKey | INTEGER | Chave primária surrogada | 1 |
| ProductID | INTEGER | ID do produto no sistema origem | 1 |
| ProductNumber | VARCHAR(50) | Número do produto | BK-M82B-42 |
| ProductName | VARCHAR(255) | Nome do produto | Mountain Bike |
| ProductCategoryID | INTEGER | ID da categoria | 1 |
| CategoryName | VARCHAR(100) | Nome da categoria | Bikes |
| ProductSubcategoryID | INTEGER | ID da subcategoria | 1 |
| SubcategoryName | VARCHAR(100) | Nome da subcategoria | Mountain Bikes |
| Color | VARCHAR(20) | Cor do produto | Black |
| Size | VARCHAR(10) | Tamanho | 42 |
| Weight | DECIMAL(10,2) | Peso | 25.00 |
| StandardCost | DECIMAL(19,4) | Custo padrão | 1000.00 |
| ListPrice | DECIMAL(19,4) | Preço de lista | 1500.00 |
| ModelName | VARCHAR(100) | Nome do modelo | Mountain-100 |
| MakeFlag | BOOLEAN | Indica se é fabricado | TRUE |
| FinishedGoodsFlag | BOOLEAN | Indica se é produto acabado | TRUE |
| StartDate | DATE | Data de início de venda | 2010-01-01 |
| EndDate | DATE | Data de fim de venda | NULL |
| IsCurrent | BOOLEAN | Indica se é registro atual | TRUE |

### 1.3 DimCliente
Dimensão de clientes com informações demográficas e de localização.

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| ClienteKey | INTEGER | Chave primária surrogada | 1 |
| CustomerID | INTEGER | ID do cliente no sistema origem | 1 |
| AccountNumber | VARCHAR(20) | Número da conta | AW00000001 |
| PersonID | INTEGER | ID da pessoa | 1 |
| FirstName | VARCHAR(50) | Primeiro nome | John |
| LastName | VARCHAR(50) | Sobrenome | Doe |
| FullName | VARCHAR(101) | Nome completo | John Doe |
| EmailAddress | VARCHAR(100) | Email | john.doe@example.com |
| Phone | VARCHAR(25) | Telefone | 555-0100 |
| AddressLine1 | VARCHAR(100) | Endereço linha 1 | 123 Main St |
| AddressLine2 | VARCHAR(100) | Endereço linha 2 | Apt 4B |
| City | VARCHAR(50) | Cidade | Seattle |
| StateProvinceCode | VARCHAR(5) | Código do estado | WA |
| StateProvinceName | VARCHAR(100) | Nome do estado | Washington |
| CountryRegionCode | VARCHAR(5) | Código do país | US |
| CountryRegionName | VARCHAR(100) | Nome do país | United States |
| PostalCode | VARCHAR(15) | CEP | 98101 |
| TerritoryID | INTEGER | ID do território | 1 |
| TerritoryName | VARCHAR(100) | Nome do território | Northwest |
| CustomerType | VARCHAR(20) | Tipo de cliente | Person |
| StartDate | DATE | Data de início | 2010-01-01 |
| EndDate | DATE | Data de fim | NULL |
| IsCurrent | BOOLEAN | Indica se é registro atual | TRUE |

### 1.4 DimVendedor
Dimensão de vendedores com informações de performance.

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| VendedorKey | INTEGER | Chave primária surrogada | 1 |
| SalesPersonID | INTEGER | ID do vendedor | 1 |
| BusinessEntityID | INTEGER | ID da entidade de negócio | 274 |
| FirstName | VARCHAR(50) | Primeiro nome | Stephen |
| LastName | VARCHAR(50) | Sobrenome | Jiang |
| FullName | VARCHAR(101) | Nome completo | Stephen Jiang |
| EmailAddress | VARCHAR(100) | Email | stephen.jiang@adventure-works.com |
| Phone | VARCHAR(25) | Telefone | 555-0100 |
| TerritoryID | INTEGER | ID do território | 1 |
| TerritoryName | VARCHAR(100) | Nome do território | Northwest |
| CountryRegionCode | VARCHAR(5) | Código do país | US |
| SalesQuota | DECIMAL(19,4) | Meta de vendas | 250000.00 |
| Bonus | DECIMAL(19,4) | Bônus recebido | 0.00 |
| CommissionPct | DECIMAL(5,2) | Percentual de comissão | 0.02 |
| StartDate | DATE | Data de início | 2010-01-01 |
| EndDate | DATE | Data de fim | NULL |
| IsCurrent | BOOLEAN | Indica se é registro atual | TRUE |

### 1.5 DimTerritorio
Dimensão de territórios/regiões de vendas.

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| TerritorioKey | INTEGER | Chave primária surrogada | 1 |
| TerritoryID | INTEGER | ID do território | 1 |
| TerritoryName | VARCHAR(100) | Nome do território | Northwest |
| CountryRegionCode | VARCHAR(5) | Código do país | US |
| CountryRegionName | VARCHAR(100) | Nome do país | United States |
| GroupName | VARCHAR(50) | Nome do grupo regional | North America |
| StartDate | DATE | Data de início | 2010-01-01 |
| EndDate | DATE | Data de fim | NULL |
| IsCurrent | BOOLEAN | Indica se é registro atual | TRUE |

## 2. Tabela de Fatos

### 2.1 FactVendas
Tabela de fatos contendo as transações de vendas.

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| VendaKey | BIGSERIAL | Chave primária surrogada | 1 |
| DataKey | INTEGER | FK para DimTempo | 20240101 |
| ProdutoKey | INTEGER | FK para DimProduto | 1 |
| ClienteKey | INTEGER | FK para DimCliente | 1 |
| VendedorKey | INTEGER | FK para DimVendedor | 1 |
| TerritorioKey | INTEGER | FK para DimTerritorio | 1 |
| SalesOrderID | INTEGER | ID do pedido de venda | 1 |
| SalesOrderDetailID | INTEGER | ID do detalhe do pedido | 1 |
| OrderQty | INTEGER | Quantidade pedida | 1 |
| UnitPrice | DECIMAL(19,4) | Preço unitário | 1500.00 |
| UnitPriceDiscount | DECIMAL(19,4) | Desconto unitário | 0.00 |
| LineTotal | DECIMAL(19,4) | Total da linha | 1500.00 |
| SubTotal | DECIMAL(19,4) | Subtotal do pedido | 1500.00 |
| TaxAmt | DECIMAL(19,4) | Valor do imposto | 120.00 |
| Freight | DECIMAL(19,4) | Valor do frete | 50.00 |
| TotalDue | DECIMAL(19,4) | Total devido | 1670.00 |
| DiscountAmount | DECIMAL(19,4) | Valor total do desconto (calculado) | 0.00 |
| NetAmount | DECIMAL(19,4) | Valor líquido (calculado) | 1500.00 |
| OrderDate | DATE | Data do pedido | 2024-01-01 |
| DueDate | DATE | Data de vencimento | 2024-01-15 |
| ShipDate | DATE | Data de envio | 2024-01-05 |
| Status | VARCHAR(20) | Status do pedido | 5 |
| OnlineOrderFlag | BOOLEAN | Indica se é pedido online | TRUE |
| LoadDate | TIMESTAMP | Data de carregamento | 2024-01-01 10:00:00 |
| SourceSystem | VARCHAR(50) | Sistema de origem | AdventureWorks |

### AuditCarga

Registro da última validação bem-sucedida da carga.

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| AuditKey | BIGSERIAL | Chave primária | 1 |
| NomeProcesso | VARCHAR(100) | DAG ou processo auditado | etl_adventureworks_dw_v2 |
| DataExecucao | TIMESTAMP | Momento do registro | 2024-06-24 10:00:00 |
| QtdFatos | INTEGER | Linhas em FactVendas | 78 |
| QtdProdutos | INTEGER | Linhas em DimProduto | 6 |
| QtdClientes | INTEGER | Linhas em DimCliente | 8 |
| Status | VARCHAR(20) | Resultado da validação | SUCESSO |
| Mensagem | TEXT | Regra atendida | Carga valida |

## 3. Relacionamentos

- FactVendas.DataKey → DimTempo.DataKey
- FactVendas.ProdutoKey → DimProduto.ProdutoKey
- FactVendas.ClienteKey → DimCliente.ClienteKey
- FactVendas.VendedorKey → DimVendedor.VendedorKey
- FactVendas.TerritorioKey → DimTerritorio.TerritorioKey

## 4. Índices

### DimTempo
- PRIMARY KEY: DataKey
- UNIQUE: Data
- INDEX: Data, Ano+Mes

### DimProduto
- PRIMARY KEY: ProdutoKey
- UNIQUE: ProductID
- INDEX: CategoryName, SubcategoryName

### DimCliente
- PRIMARY KEY: ClienteKey
- UNIQUE: CustomerID
- INDEX: TerritoryID, CountryRegionName

### DimVendedor
- PRIMARY KEY: VendedorKey
- UNIQUE: SalesPersonID
- INDEX: TerritoryID

### DimTerritorio
- PRIMARY KEY: TerritorioKey
- UNIQUE: TerritoryID
- INDEX: CountryRegionCode, GroupName

### FactVendas
- PRIMARY KEY: VendaKey
- UNIQUE: SalesOrderID + SalesOrderDetailID
- INDEX: DataKey, ProdutoKey, ClienteKey, VendedorKey, TerritorioKey, OrderDate
- INDEX COMPOSTO: (DataKey, ProdutoKey), (DataKey, ClienteKey), (DataKey, TerritorioKey)

