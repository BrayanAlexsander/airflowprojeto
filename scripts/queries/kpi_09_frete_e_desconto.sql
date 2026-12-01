SELECT
    dt.Ano,
    dt.Mes,
    dt.NomeMes,
    CASE WHEN fv.OnlineOrderFlag THEN 'Online' ELSE 'Loja' END AS Canal,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.LineTotal) AS Receita,
    SUM(fv.DiscountAmount) AS TotalDescontos,
    SUM(fv.Freight) AS TotalFrete,
    ROUND(SUM(fv.DiscountAmount) / NULLIF(SUM(fv.LineTotal), 0) * 100, 2) AS DescontoSobreReceita,
    ROUND(SUM(fv.Freight) / NULLIF(SUM(fv.LineTotal), 0) * 100, 2) AS FreteSobreReceita
FROM FactVendas fv
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
GROUP BY dt.Ano, dt.Mes, dt.NomeMes, fv.OnlineOrderFlag
ORDER BY dt.Ano, dt.Mes, Canal;
