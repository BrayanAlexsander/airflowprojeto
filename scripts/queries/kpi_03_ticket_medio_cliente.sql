SELECT 
    dc.CustomerID,
    dc.FullName AS NomeCliente,
    dc.City AS Cidade,
    dc.CountryRegionName AS Pais,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.LineTotal) AS ValorTotalGasto,
    AVG(fv.LineTotal) AS TicketMedio,
    MIN(fv.OrderDate) AS PrimeiraCompra,
    MAX(fv.OrderDate) AS UltimaCompra,
    (MAX(fv.OrderDate) - MIN(fv.OrderDate)) AS DiasEntrePrimeiraEUltimaCompra
FROM FactVendas fv
INNER JOIN DimCliente dc ON fv.ClienteKey = dc.ClienteKey
GROUP BY 
    dc.CustomerID, dc.FullName, dc.City, dc.CountryRegionName
HAVING 
    COUNT(DISTINCT fv.SalesOrderID) > 0
ORDER BY 
    TicketMedio DESC;

