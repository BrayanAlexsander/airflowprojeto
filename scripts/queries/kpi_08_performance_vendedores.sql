SELECT 
    dv.SalesPersonID,
    dv.FullName AS NomeVendedor,
    dv.TerritoryName AS Territorio,
    dv.CountryRegionCode AS Pais,
    dv.SalesQuota AS MetaVendas,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    COUNT(DISTINCT fv.ClienteKey) AS TotalClientesAtendidos,
    SUM(fv.LineTotal) AS TotalVendasRealizadas,
    AVG(fv.LineTotal) AS TicketMedio,
    SUM(fv.LineTotal) / NULLIF(COUNT(DISTINCT fv.ClienteKey), 0) AS VendasPorCliente,
    CASE 
        WHEN dv.SalesQuota > 0 THEN 
            (SUM(fv.LineTotal) / dv.SalesQuota) * 100
        ELSE NULL
    END AS PercentualMetaAtingida,
    dv.Bonus AS BonusRecebido,
    dv.CommissionPct AS PercentualComissao
FROM FactVendas fv
INNER JOIN DimVendedor dv ON fv.VendedorKey = dv.VendedorKey
GROUP BY 
    dv.SalesPersonID, dv.FullName, dv.TerritoryName, dv.CountryRegionCode,
    dv.SalesQuota, dv.Bonus, dv.CommissionPct
ORDER BY 
    TotalVendasRealizadas DESC;

