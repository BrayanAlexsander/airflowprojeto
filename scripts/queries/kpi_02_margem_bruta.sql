SELECT
    dp.CategoryName AS Categoria,
    dp.SubcategoryName AS Subcategoria,
    dp.ProductName AS Produto,
    SUM(fv.OrderQty) AS QuantidadeVendida,
    SUM(fv.LineTotal) AS Receita,
    SUM(fv.OrderQty * dp.StandardCost) AS CustoEstimado,
    SUM(fv.LineTotal - (fv.OrderQty * dp.StandardCost)) AS MargemBruta,
    ROUND(
        SUM(fv.LineTotal - (fv.OrderQty * dp.StandardCost))
        / NULLIF(SUM(fv.LineTotal), 0) * 100,
        2
    ) AS MargemPercentual
FROM FactVendas fv
INNER JOIN DimProduto dp ON fv.ProdutoKey = dp.ProdutoKey
GROUP BY dp.CategoryName, dp.SubcategoryName, dp.ProductName
ORDER BY MargemBruta DESC;
