CREATE TABLE IF NOT EXISTS FactVendas (
    VendaKey BIGSERIAL PRIMARY KEY,
    DataKey INTEGER NOT NULL,
    ProdutoKey INTEGER NOT NULL,
    ClienteKey INTEGER NOT NULL,
    VendedorKey INTEGER NOT NULL,
    TerritorioKey INTEGER NOT NULL,
    
    SalesOrderID INTEGER NOT NULL,
    SalesOrderDetailID INTEGER NOT NULL,
    
    OrderQty INTEGER NOT NULL,
    UnitPrice DECIMAL(19,4) NOT NULL,
    UnitPriceDiscount DECIMAL(19,4) DEFAULT 0,
    LineTotal DECIMAL(19,4) NOT NULL,
    SubTotal DECIMAL(19,4) NOT NULL,
    TaxAmt DECIMAL(19,4) NOT NULL,
    Freight DECIMAL(19,4) NOT NULL,
    TotalDue DECIMAL(19,4) NOT NULL,
    
    DiscountAmount DECIMAL(19,4) GENERATED ALWAYS AS (UnitPrice * UnitPriceDiscount * OrderQty) STORED,
    NetAmount DECIMAL(19,4) GENERATED ALWAYS AS (LineTotal - (UnitPrice * UnitPriceDiscount * OrderQty)) STORED,
    
    OrderDate DATE NOT NULL,
    DueDate DATE,
    ShipDate DATE,
    Status VARCHAR(20),
    OnlineOrderFlag BOOLEAN,
    
    LoadDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    SourceSystem VARCHAR(50) DEFAULT 'AdventureWorks',
    
    CONSTRAINT fk_factvendas_datakey FOREIGN KEY (DataKey) REFERENCES DimTempo(DataKey),
    CONSTRAINT fk_factvendas_produtokey FOREIGN KEY (ProdutoKey) REFERENCES DimProduto(ProdutoKey),
    CONSTRAINT fk_factvendas_clientekey FOREIGN KEY (ClienteKey) REFERENCES DimCliente(ClienteKey),
    CONSTRAINT fk_factvendas_vendedorkey FOREIGN KEY (VendedorKey) REFERENCES DimVendedor(VendedorKey),
    CONSTRAINT fk_factvendas_territoriokey FOREIGN KEY (TerritorioKey) REFERENCES DimTerritorio(TerritorioKey),
    
    CONSTRAINT uk_factvendas_orderdetail UNIQUE (SalesOrderID, SalesOrderDetailID)
);

CREATE INDEX IF NOT EXISTS idx_factvendas_datakey ON FactVendas(DataKey);
CREATE INDEX IF NOT EXISTS idx_factvendas_produtokey ON FactVendas(ProdutoKey);
CREATE INDEX IF NOT EXISTS idx_factvendas_clientekey ON FactVendas(ClienteKey);
CREATE INDEX IF NOT EXISTS idx_factvendas_vendedorkey ON FactVendas(VendedorKey);
CREATE INDEX IF NOT EXISTS idx_factvendas_territoriokey ON FactVendas(TerritorioKey);
CREATE INDEX IF NOT EXISTS idx_factvendas_orderdate ON FactVendas(OrderDate);
CREATE INDEX IF NOT EXISTS idx_factvendas_salesorderid ON FactVendas(SalesOrderID);

CREATE INDEX IF NOT EXISTS idx_factvendas_data_produto ON FactVendas(DataKey, ProdutoKey);
CREATE INDEX IF NOT EXISTS idx_factvendas_data_cliente ON FactVendas(DataKey, ClienteKey);
CREATE INDEX IF NOT EXISTS idx_factvendas_data_territorio ON FactVendas(DataKey, TerritorioKey);

CREATE TABLE IF NOT EXISTS AuditCarga (
    AuditKey BIGSERIAL PRIMARY KEY,
    NomeProcesso VARCHAR(100) NOT NULL,
    DataExecucao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    QtdFatos INTEGER,
    QtdProdutos INTEGER,
    QtdClientes INTEGER,
    Status VARCHAR(20) NOT NULL,
    Mensagem TEXT
);

