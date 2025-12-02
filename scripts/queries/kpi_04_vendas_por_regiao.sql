SELECT 
    dt.TerritoryID,
    dt.TerritoryName AS NomeTerritorio,
    dt.CountryRegionName AS Pais,
    dt.GroupName AS GrupoRegional,
    dtempo.Ano,
    dtempo.Mes,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    COUNT(DISTINCT fv.ClienteKey) AS TotalClientes,
    COUNT(DISTINCT fv.VendedorKey) AS TotalVendedores,
    SUM(fv.OrderQty) AS QuantidadeTotalVendida,
    SUM(fv.LineTotal) AS ValorTotalVendas,
    AVG(fv.LineTotal) AS TicketMedio,
    SUM(fv.LineTotal) / NULLIF(COUNT(DISTINCT fv.ClienteKey), 0) AS VendasPorCliente
FROM FactVendas fv
INNER JOIN DimTerritorio dt ON fv.TerritorioKey = dt.TerritorioKey
INNER JOIN DimTempo dtempo ON fv.DataKey = dtempo.DataKey
GROUP BY 
    dt.TerritoryID, dt.TerritoryName, dt.CountryRegionName, dt.GroupName,
    dtempo.Ano, dtempo.Mes
ORDER BY 
    ValorTotalVendas DESC, dtempo.Ano DESC, dtempo.Mes DESC;

