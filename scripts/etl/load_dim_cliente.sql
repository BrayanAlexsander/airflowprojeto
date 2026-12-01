INSERT INTO DimCliente (
    ClienteKey, CustomerID, AccountNumber, PersonID, FirstName, LastName, FullName,
    EmailAddress, Phone, City, CountryRegionName, TerritoryID, TerritoryName, CustomerType
) VALUES
    (1, 11000, 'AW00011000', 1001, 'Jon', 'Yang', 'Jon Yang', 'jon.yang@adventure-works.com', '245-555-0173', 'Redmond', 'United States', 1, 'Northwest', 'Person'),
    (2, 11012, 'AW00011012', 1012, 'Lauren', 'Walker', 'Lauren Walker', 'lauren.walker@adventure-works.com', '717-555-0164', 'York', 'United States', 2, 'Northeast', 'Person'),
    (3, 11024, 'AW00011024', 1024, 'Adam', 'Nelson', 'Adam Nelson', 'adam.nelson@adventure-works.com', '312-555-0188', 'Chicago', 'United States', 3, 'Central', 'Person'),
    (4, 11036, 'AW00011036', 1036, 'Abigail', 'Henderson', 'Abigail Henderson', 'abigail.henderson@adventure-works.com', '602-555-0133', 'Phoenix', 'United States', 4, 'Southwest', 'Person'),
    (5, 11048, 'AW00011048', 1048, 'Chloe', 'Young', 'Chloe Young', 'chloe.young@adventure-works.com', '404-555-0190', 'Atlanta', 'United States', 5, 'Southeast', 'Person'),
    (6, 11060, 'AW00011060', 1060, 'Claire', 'Wilson', 'Claire Wilson', 'claire.wilson@adventure-works.com', '514-555-0112', 'Montreal', 'Canada', 6, 'Canada', 'Person'),
    (7, 11200, 'AW00011200', 1200, 'Marc', 'Dubois', 'Marc Dubois', 'marc.dubois@adventure-works.com', '1-11-555-0134', 'Paris', 'France', 7, 'France', 'Person'),
    (8, 11310, 'AW00011310', 1310, 'Anna', 'Schmidt', 'Anna Schmidt', 'anna.schmidt@adventure-works.com', '30-555-0177', 'Berlin', 'Germany', 8, 'Germany', 'Store')
ON CONFLICT (ClienteKey) DO UPDATE SET
    CustomerID = EXCLUDED.CustomerID,
    FullName = EXCLUDED.FullName,
    City = EXCLUDED.City,
    CountryRegionName = EXCLUDED.CountryRegionName,
    TerritoryID = EXCLUDED.TerritoryID,
    TerritoryName = EXCLUDED.TerritoryName,
    CustomerType = EXCLUDED.CustomerType;
