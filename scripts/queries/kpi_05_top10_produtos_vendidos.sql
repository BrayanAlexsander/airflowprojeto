SELECT 
    dp.ProductID,
    dp.ProductName AS NomeProduto,
    dp.CategoryName AS Categoria,
    dp.SubcategoryName AS Subcategoria,
    dp.Color AS Cor,
    SUM(fv.OrderQty) AS QuantidadeTotalVendida,
    COUNT(DISTINCT fv.SalesOrderID) AS NumeroPedidos,
    SUM(fv.LineTotal) AS ValorTotalVendas,
    AVG(fv.UnitPrice) AS PrecoMedio,
    SUM(fv.DiscountAmount) AS TotalDescontos,
    (SUM(fv.DiscountAmount) / NULLIF(SUM(fv.LineTotal), 0)) * 100 AS PercentualDesconto
FROM FactVendas fv
INNER JOIN DimProduto dp ON fv.ProdutoKey = dp.ProdutoKey
GROUP BY 
    dp.ProductID, dp.ProductName, dp.CategoryName, dp.SubcategoryName, dp.Color
ORDER BY 
    QuantidadeTotalVendida DESC
LIMIT 10;

