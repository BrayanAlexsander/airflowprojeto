INSERT INTO DimProduto (
    ProdutoKey, ProductID, ProductNumber, ProductName,
    ProductCategoryID, CategoryName, ProductSubcategoryID, SubcategoryName,
    Color, Size, Weight, StandardCost, ListPrice, ModelName,
    MakeFlag, FinishedGoodsFlag, StartDate, EndDate
) VALUES
    (1, 771, 'BK-M82B-42', 'Mountain-100 Black, 42', 1, 'Bikes', 1, 'Mountain Bikes', 'Black', '42', 25.77, 1912.15, 3374.99, 'Mountain-100', TRUE, TRUE, '2011-05-01', NULL),
    (2, 749, 'BK-R93R-48', 'Road-150 Red, 48', 1, 'Bikes', 2, 'Road Bikes', 'Red', '48', 20.42, 2171.29, 3578.27, 'Road-150', TRUE, TRUE, '2011-05-01', NULL),
    (3, 966, 'BK-T79Y-46', 'Touring-1000 Yellow, 46', 1, 'Bikes', 3, 'Touring Bikes', 'Yellow', '46', 25.13, 1481.94, 2384.07, 'Touring-1000', TRUE, TRUE, '2013-05-01', NULL),
    (4, 707, 'HL-U509-R', 'Sport-100 Helmet, Red', 4, 'Accessories', 31, 'Helmets', 'Red', NULL, NULL, 13.09, 34.99, 'Sport-100', FALSE, TRUE, '2011-05-01', NULL),
    (5, 870, 'WB-H098', 'Water Bottle - 30 oz.', 4, 'Accessories', 28, 'Bottles and Cages', NULL, NULL, NULL, 1.87, 4.99, 'Water Bottle', FALSE, TRUE, '2011-05-01', NULL),
    (6, 860, 'SH-M897-M', 'Classic Vest, M', 3, 'Clothing', 25, 'Vests', 'Blue', 'M', NULL, 23.75, 63.50, 'Classic Vest', FALSE, TRUE, '2011-07-01', NULL)
ON CONFLICT (ProdutoKey) DO UPDATE SET
    ProductID = EXCLUDED.ProductID,
    ProductNumber = EXCLUDED.ProductNumber,
    ProductName = EXCLUDED.ProductName,
    CategoryName = EXCLUDED.CategoryName,
    SubcategoryName = EXCLUDED.SubcategoryName,
    StandardCost = EXCLUDED.StandardCost,
    ListPrice = EXCLUDED.ListPrice;
