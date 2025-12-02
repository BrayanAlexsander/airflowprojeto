CREATE OR REPLACE VIEW vw_vendas_periodo AS
SELECT 
    dt.Ano,
    dt.Mes,
    dt.NomeMes,
    dt.Trimestre,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.OrderQty) AS TotalQuantidade,
    SUM(fv.LineTotal) AS TotalVendas,
    SUM(fv.DiscountAmount) AS TotalDesconto,
    SUM(fv.NetAmount) AS TotalLiquido,
    AVG(fv.LineTotal) AS TicketMedio,
    COUNT(DISTINCT fv.ClienteKey) AS TotalClientes
FROM FactVendas fv
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
GROUP BY dt.Ano, dt.Mes, dt.NomeMes, dt.Trimestre
ORDER BY dt.Ano DESC, dt.Mes DESC;

CREATE OR REPLACE VIEW vw_vendas_produto AS
SELECT 
    dp.ProductID,
    dp.ProductName,
    dp.CategoryName,
    dp.SubcategoryName,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.OrderQty) AS TotalQuantidade,
    SUM(fv.LineTotal) AS TotalVendas,
    AVG(fv.UnitPrice) AS PrecoMedio,
    SUM(fv.DiscountAmount) AS TotalDesconto
FROM FactVendas fv
INNER JOIN DimProduto dp ON fv.ProdutoKey = dp.ProdutoKey
GROUP BY dp.ProductID, dp.ProductName, dp.CategoryName, dp.SubcategoryName
ORDER BY TotalVendas DESC;

CREATE OR REPLACE VIEW vw_vendas_cliente AS
SELECT 
    dc.CustomerID,
    dc.FullName,
    dc.City,
    dc.CountryRegionName,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.LineTotal) AS TotalVendas,
    AVG(fv.LineTotal) AS TicketMedio,
    MIN(fv.OrderDate) AS PrimeiraCompra,
    MAX(fv.OrderDate) AS UltimaCompra
FROM FactVendas fv
INNER JOIN DimCliente dc ON fv.ClienteKey = dc.ClienteKey
GROUP BY dc.CustomerID, dc.FullName, dc.City, dc.CountryRegionName
ORDER BY TotalVendas DESC;

CREATE OR REPLACE VIEW vw_vendas_territorio AS
SELECT 
    dt.TerritoryID,
    dt.TerritoryName,
    dt.CountryRegionName,
    dt.GroupName,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.OrderQty) AS TotalQuantidade,
    SUM(fv.LineTotal) AS TotalVendas,
    COUNT(DISTINCT fv.ClienteKey) AS TotalClientes,
    COUNT(DISTINCT fv.VendedorKey) AS TotalVendedores
FROM FactVendas fv
INNER JOIN DimTerritorio dt ON fv.TerritorioKey = dt.TerritorioKey
GROUP BY dt.TerritoryID, dt.TerritoryName, dt.CountryRegionName, dt.GroupName
ORDER BY TotalVendas DESC;

CREATE OR REPLACE VIEW vw_performance_vendedores AS
SELECT 
    dv.SalesPersonID,
    dv.FullName,
    dv.TerritoryName,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.LineTotal) AS TotalVendas,
    AVG(fv.LineTotal) AS TicketMedio,
    COUNT(DISTINCT fv.ClienteKey) AS TotalClientes,
    SUM(fv.LineTotal) / NULLIF(COUNT(DISTINCT fv.ClienteKey), 0) AS VendasPorCliente
FROM FactVendas fv
INNER JOIN DimVendedor dv ON fv.VendedorKey = dv.VendedorKey
GROUP BY dv.SalesPersonID, dv.FullName, dv.TerritoryName
ORDER BY TotalVendas DESC;

