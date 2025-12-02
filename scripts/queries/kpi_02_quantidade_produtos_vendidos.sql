SELECT 
    dp.ProductID,
    dp.ProductName,
    dp.CategoryName,
    dp.SubcategoryName,
    dt.Ano,
    dt.Mes,
    dt.NomeMes,
    SUM(fv.OrderQty) AS QuantidadeTotalVendida,
    COUNT(DISTINCT fv.SalesOrderID) AS NumeroPedidos,
    SUM(fv.LineTotal) AS ValorTotalVendas,
    AVG(fv.UnitPrice) AS PrecoMedio
FROM FactVendas fv
INNER JOIN DimProduto dp ON fv.ProdutoKey = dp.ProdutoKey
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
GROUP BY 
    dp.ProductID, dp.ProductName, dp.CategoryName, dp.SubcategoryName,
    dt.Ano, dt.Mes, dt.NomeMes
ORDER BY 
    QuantidadeTotalVendida DESC, dt.Ano DESC, dt.Mes DESC;

