INSERT INTO DimVendedor (
    VendedorKey, SalesPersonID, BusinessEntityID, FirstName, LastName, FullName,
    EmailAddress, TerritoryID, TerritoryName, CountryRegionCode, SalesQuota, Bonus, CommissionPct
) VALUES
    (1, 275, 275, 'Michael', 'Blythe', 'Michael Blythe', 'michael.blythe@adventure-works.com', 2, 'Northeast', 'US', 80000.00, 4100.00, 0.02),
    (2, 276, 276, 'Linda', 'Mitchell', 'Linda Mitchell', 'linda.mitchell@adventure-works.com', 3, 'Central', 'US', 70000.00, 2000.00, 0.02),
    (3, 277, 277, 'Jillian', 'Carson', 'Jillian Carson', 'jillian.carson@adventure-works.com', 4, 'Southwest', 'US', 90000.00, 2500.00, 0.02),
    (4, 278, 278, 'Garrett', 'Vargas', 'Garrett Vargas', 'garrett.vargas@adventure-works.com', 6, 'Canada', 'CA', 50000.00, 500.00, 0.02),
    (5, 282, 282, 'José', 'Saraiva', 'José Saraiva', 'jose.saraiva@adventure-works.com', 7, 'France', 'FR', 45000.00, 3500.00, 0.03)
ON CONFLICT (VendedorKey) DO UPDATE SET
    SalesPersonID = EXCLUDED.SalesPersonID,
    FullName = EXCLUDED.FullName,
    TerritoryID = EXCLUDED.TerritoryID,
    TerritoryName = EXCLUDED.TerritoryName,
    CountryRegionCode = EXCLUDED.CountryRegionCode,
    SalesQuota = EXCLUDED.SalesQuota,
    Bonus = EXCLUDED.Bonus,
    CommissionPct = EXCLUDED.CommissionPct;
