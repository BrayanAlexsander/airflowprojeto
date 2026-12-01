INSERT INTO DimTerritorio (
    TerritorioKey, TerritoryID, TerritoryName, CountryRegionCode, CountryRegionName, GroupName
) VALUES
    (1, 1, 'Northwest', 'US', 'United States', 'North America'),
    (2, 2, 'Northeast', 'US', 'United States', 'North America'),
    (3, 3, 'Central', 'US', 'United States', 'North America'),
    (4, 4, 'Southwest', 'US', 'United States', 'North America'),
    (5, 5, 'Southeast', 'US', 'United States', 'North America'),
    (6, 6, 'Canada', 'CA', 'Canada', 'North America'),
    (7, 7, 'France', 'FR', 'France', 'Europe'),
    (8, 8, 'Germany', 'DE', 'Germany', 'Europe'),
    (9, 9, 'Australia', 'AU', 'Australia', 'Pacific'),
    (10, 10, 'United Kingdom', 'GB', 'United Kingdom', 'Europe')
ON CONFLICT (TerritoryID) DO UPDATE SET
    TerritoryName = EXCLUDED.TerritoryName,
    GroupName = EXCLUDED.GroupName,
    CountryRegionName = EXCLUDED.CountryRegionName;
