SELECT 'DimTempo' AS Tabela, COUNT(*) AS Total_Registros FROM DimTempo
UNION ALL
SELECT 'DimProduto', COUNT(*) FROM DimProduto
UNION ALL
SELECT 'DimCliente', COUNT(*) FROM DimCliente
UNION ALL
SELECT 'DimVendedor', COUNT(*) FROM DimVendedor
UNION ALL
SELECT 'DimTerritorio', COUNT(*) FROM DimTerritorio
UNION ALL
SELECT 'FactVendas', COUNT(*) FROM FactVendas
ORDER BY Tabela;

SELECT '=== DIMENSÃO TEMPO (primeiros 5 registros) ===' AS Info;
SELECT DataKey, Data, Dia, Mes, Ano, NomeMes, NomeDiaSemana 
FROM DimTempo 
ORDER BY DataKey 
LIMIT 5;

SELECT '=== DIMENSÃO PRODUTO ===' AS Info;
SELECT ProdutoKey, ProductID, ProductName, CategoryName, ListPrice 
FROM DimProduto 
ORDER BY ProdutoKey;

SELECT '=== DIMENSÃO CLIENTE ===' AS Info;
SELECT ClienteKey, CustomerID, FullName, City, CountryRegionName 
FROM DimCliente 
ORDER BY ClienteKey;

SELECT '=== DIMENSÃO VENDEDOR ===' AS Info;
SELECT VendedorKey, SalesPersonID, FullName, TerritoryName, SalesQuota 
FROM DimVendedor 
ORDER BY VendedorKey;

SELECT '=== DIMENSÃO TERRITÓRIO ===' AS Info;
SELECT TerritorioKey, TerritoryID, TerritoryName, CountryRegionName, GroupName 
FROM DimTerritorio 
ORDER BY TerritorioKey;

SELECT '=== FATOS VENDAS ===' AS Info;
SELECT 
    VendaKey,
    DataKey,
    ProdutoKey,
    ClienteKey,
    VendedorKey,
    SalesOrderID,
    OrderQty,
    UnitPrice,
    LineTotal,
    TotalDue,
    OrderDate
FROM FactVendas 
ORDER BY VendaKey;

SELECT '=== VERIFICAÇÃO DE INTEGRIDADE REFERENCIAL ===' AS Info;

SELECT 
    'FactVendas com DataKey inválido' AS Verificacao,
    COUNT(*) AS Total
FROM FactVendas fv
LEFT JOIN DimTempo dt ON fv.DataKey = dt.DataKey
WHERE dt.DataKey IS NULL

UNION ALL

SELECT 
    'FactVendas com ProdutoKey inválido',
    COUNT(*)
FROM FactVendas fv
LEFT JOIN DimProduto dp ON fv.ProdutoKey = dp.ProdutoKey
WHERE dp.ProdutoKey IS NULL

UNION ALL

SELECT 
    'FactVendas com ClienteKey inválido',
    COUNT(*)
FROM FactVendas fv
LEFT JOIN DimCliente dc ON fv.ClienteKey = dc.ClienteKey
WHERE dc.ClienteKey IS NULL

UNION ALL

SELECT 
    'FactVendas com VendedorKey inválido',
    COUNT(*)
FROM FactVendas fv
LEFT JOIN DimVendedor dv ON fv.VendedorKey = dv.VendedorKey
WHERE dv.VendedorKey IS NULL

UNION ALL

SELECT 
    'FactVendas com TerritorioKey inválido',
    COUNT(*)
FROM FactVendas fv
LEFT JOIN DimTerritorio dt ON fv.TerritorioKey = dt.TerritorioKey
WHERE dt.TerritorioKey IS NULL;

SELECT '=== ESTATÍSTICAS DE VENDAS ===' AS Info;
SELECT 
    COUNT(*) AS Total_Vendas,
    SUM(OrderQty) AS Total_Quantidade_Vendida,
    SUM(LineTotal) AS Total_Vendas_Bruto,
    SUM(TotalDue) AS Total_Vendas_Liquido,
    AVG(UnitPrice) AS Preco_Medio,
    MIN(OrderDate) AS Primeira_Venda,
    MAX(OrderDate) AS Ultima_Venda
FROM FactVendas;

