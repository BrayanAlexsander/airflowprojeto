SELECT 
    dp.CategoryName AS Categoria,
    dp.SubcategoryName AS Subcategoria,
    dt.Ano,
    dt.Trimestre,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    COUNT(DISTINCT fv.ProdutoKey) AS TotalProdutosDiferentes,
    SUM(fv.OrderQty) AS QuantidadeTotalVendida,
    SUM(fv.LineTotal) AS ValorTotalVendas,
    AVG(fv.LineTotal) AS TicketMedio,
    SUM(fv.DiscountAmount) AS TotalDescontos,
    (SUM(fv.DiscountAmount) / NULLIF(SUM(fv.LineTotal), 0)) * 100 AS PercentualDescontoMedio
FROM FactVendas fv
INNER JOIN DimProduto dp ON fv.ProdutoKey = dp.ProdutoKey
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
WHERE dp.CategoryName IS NOT NULL
GROUP BY 
    dp.CategoryName, dp.SubcategoryName, dt.Ano, dt.Trimestre
ORDER BY 
    ValorTotalVendas DESC, dt.Ano DESC, dt.Trimestre DESC;

