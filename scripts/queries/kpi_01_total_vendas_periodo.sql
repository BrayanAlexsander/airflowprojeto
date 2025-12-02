SELECT 
    dt.Ano,
    dt.Mes,
    dt.NomeMes,
    dt.Trimestre,
    dt.Data,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.OrderQty) AS TotalQuantidadeVendida,
    SUM(fv.LineTotal) AS TotalVendasBrutas,
    SUM(fv.NetAmount) AS TotalVendasLiquidas,
    SUM(fv.DiscountAmount) AS TotalDescontos,
    AVG(fv.LineTotal) AS TicketMedio
FROM FactVendas fv
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
GROUP BY 
    dt.Ano, dt.Mes, dt.NomeMes, dt.Trimestre, dt.Data
ORDER BY 
    dt.Ano DESC, dt.Mes DESC, dt.Data DESC;

