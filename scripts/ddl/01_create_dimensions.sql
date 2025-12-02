CREATE TABLE IF NOT EXISTS DimTempo (
    DataKey INTEGER PRIMARY KEY,
    Data DATE NOT NULL,
    Dia INTEGER NOT NULL,
    Mes INTEGER NOT NULL,
    Ano INTEGER NOT NULL,
    Trimestre INTEGER NOT NULL,
    Semestre INTEGER NOT NULL,
    NomeMes VARCHAR(20) NOT NULL,
    NomeDiaSemana VARCHAR(20) NOT NULL,
    DiaSemana INTEGER NOT NULL,
    MesAno VARCHAR(7) NOT NULL,
    TrimestreAno VARCHAR(7) NOT NULL,
    IsFimDeSemana BOOLEAN NOT NULL,
    IsFeriado BOOLEAN DEFAULT FALSE,
    CONSTRAINT uk_dimtempo_data UNIQUE (Data)
);

CREATE INDEX IF NOT EXISTS idx_dimtempo_data ON DimTempo(Data);
CREATE INDEX IF NOT EXISTS idx_dimtempo_ano_mes ON DimTempo(Ano, Mes);

CREATE TABLE IF NOT EXISTS DimProduto (
    ProdutoKey INTEGER PRIMARY KEY,
    ProductID INTEGER NOT NULL,
    ProductNumber VARCHAR(50),
    ProductName VARCHAR(255) NOT NULL,
    ProductCategoryID INTEGER,
    CategoryName VARCHAR(100),
    ProductSubcategoryID INTEGER,
    SubcategoryName VARCHAR(100),
    Color VARCHAR(20),
    Size VARCHAR(10),
    Weight DECIMAL(10,2),
    StandardCost DECIMAL(19,4),
    ListPrice DECIMAL(19,4),
    ModelName VARCHAR(100),
    MakeFlag BOOLEAN,
    FinishedGoodsFlag BOOLEAN,
    StartDate DATE,
    EndDate DATE,
    IsCurrent BOOLEAN DEFAULT TRUE,
    CONSTRAINT uk_dimproduto_productid UNIQUE (ProductID)
);

CREATE INDEX IF NOT EXISTS idx_dimproduto_category ON DimProduto(CategoryName);
CREATE INDEX IF NOT EXISTS idx_dimproduto_subcategory ON DimProduto(SubcategoryName);

CREATE TABLE IF NOT EXISTS DimCliente (
    ClienteKey INTEGER PRIMARY KEY,
    CustomerID INTEGER NOT NULL,
    AccountNumber VARCHAR(20),
    PersonID INTEGER,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    FullName VARCHAR(101),
    EmailAddress VARCHAR(100),
    Phone VARCHAR(25),
    AddressLine1 VARCHAR(100),
    AddressLine2 VARCHAR(100),
    City VARCHAR(50),
    StateProvinceCode VARCHAR(5),
    StateProvinceName VARCHAR(100),
    CountryRegionCode VARCHAR(5),
    CountryRegionName VARCHAR(100),
    PostalCode VARCHAR(15),
    TerritoryID INTEGER,
    TerritoryName VARCHAR(100),
    CustomerType VARCHAR(20),
    StartDate DATE,
    EndDate DATE,
    IsCurrent BOOLEAN DEFAULT TRUE,
    CONSTRAINT uk_dimcliente_customerid UNIQUE (CustomerID)
);

CREATE INDEX IF NOT EXISTS idx_dimcliente_territory ON DimCliente(TerritoryID);
CREATE INDEX IF NOT EXISTS idx_dimcliente_country ON DimCliente(CountryRegionName);

CREATE TABLE IF NOT EXISTS DimVendedor (
    VendedorKey INTEGER PRIMARY KEY,
    SalesPersonID INTEGER NOT NULL,
    BusinessEntityID INTEGER,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    FullName VARCHAR(101),
    EmailAddress VARCHAR(100),
    Phone VARCHAR(25),
    TerritoryID INTEGER,
    TerritoryName VARCHAR(100),
    CountryRegionCode VARCHAR(5),
    SalesQuota DECIMAL(19,4),
    Bonus DECIMAL(19,4),
    CommissionPct DECIMAL(5,2),
    StartDate DATE,
    EndDate DATE,
    IsCurrent BOOLEAN DEFAULT TRUE,
    CONSTRAINT uk_dimvendedor_salespersonid UNIQUE (SalesPersonID)
);

CREATE INDEX IF NOT EXISTS idx_dimvendedor_territory ON DimVendedor(TerritoryID);

CREATE TABLE IF NOT EXISTS DimTerritorio (
    TerritorioKey INTEGER PRIMARY KEY,
    TerritoryID INTEGER NOT NULL,
    TerritoryName VARCHAR(100) NOT NULL,
    CountryRegionCode VARCHAR(5) NOT NULL,
    CountryRegionName VARCHAR(100),
    GroupName VARCHAR(50),
    StartDate DATE,
    EndDate DATE,
    IsCurrent BOOLEAN DEFAULT TRUE,
    CONSTRAINT uk_dimterritorio_territoryid UNIQUE (TerritoryID)
);

CREATE INDEX IF NOT EXISTS idx_dimterritorio_country ON DimTerritorio(CountryRegionCode);
CREATE INDEX IF NOT EXISTS idx_dimterritorio_group ON DimTerritorio(GroupName);

