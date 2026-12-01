DELETE FROM FactVendas;

WITH calendario AS (
    SELECT
        dia::date AS dia,
        EXTRACT(MONTH FROM dia)::int AS mes,
        EXTRACT(WEEK FROM dia)::int AS semana,
        EXTRACT(DOY FROM dia)::int AS dia_ano
    FROM generate_series('2023-01-02'::date, '2024-06-24'::date, '7 days'::interval) AS dia
),
linhas AS (
    SELECT
        TO_CHAR(c.dia, 'YYYYMMDD')::int AS DataKey,
        ((c.semana % 6) + 1) AS ProdutoKey,
        ((c.dia_ano % 8) + 1) AS ClienteKey,
        ((c.mes % 5) + 1) AS VendedorKey,
        c.dia AS OrderDate,
        CASE
            WHEN c.mes IN (11, 12) THEN 4
            WHEN c.mes IN (6, 7) THEN 2
            ELSE 1
        END AS OrderQty,
        CASE
            WHEN c.mes = 11 THEN 0.15
            WHEN ((c.semana % 6) + 1) >= 4 THEN 0.05
            ELSE 0.00
        END AS UnitPriceDiscount,
        ((c.dia_ano % 3) <> 0) AS OnlineOrderFlag,
        ROW_NUMBER() OVER (ORDER BY c.dia, c.semana) AS n
    FROM calendario c
)
INSERT INTO FactVendas (
    DataKey, ProdutoKey, ClienteKey, VendedorKey, TerritorioKey,
    SalesOrderID, SalesOrderDetailID, OrderQty, UnitPrice, UnitPriceDiscount,
    LineTotal, SubTotal, TaxAmt, Freight, TotalDue,
    OrderDate, Status, OnlineOrderFlag, SourceSystem
)
SELECT
    l.DataKey,
    p.ProdutoKey,
    cli.ClienteKey,
    v.VendedorKey,
    t.TerritorioKey,
    70000 + l.n,
    1,
    l.OrderQty,
    p.ListPrice,
    l.UnitPriceDiscount,
    ROUND(l.OrderQty * p.ListPrice * (1 - l.UnitPriceDiscount), 4),
    ROUND(l.OrderQty * p.ListPrice * (1 - l.UnitPriceDiscount), 4),
    ROUND(l.OrderQty * p.ListPrice * (1 - l.UnitPriceDiscount) * 0.08, 4),
    CASE WHEN l.OnlineOrderFlag THEN ROUND(18 + (l.OrderQty * 6), 4) ELSE 0 END,
    ROUND(
        (l.OrderQty * p.ListPrice * (1 - l.UnitPriceDiscount))
        + (l.OrderQty * p.ListPrice * (1 - l.UnitPriceDiscount) * 0.08)
        + CASE WHEN l.OnlineOrderFlag THEN 18 + (l.OrderQty * 6) ELSE 0 END,
        4
    ),
    l.OrderDate,
    '5',
    l.OnlineOrderFlag,
    'AmostraControlada'
FROM linhas l
INNER JOIN DimProduto p ON p.ProdutoKey = l.ProdutoKey
INNER JOIN DimCliente cli ON cli.ClienteKey = l.ClienteKey
INNER JOIN DimVendedor v ON v.VendedorKey = l.VendedorKey
INNER JOIN DimTerritorio t ON t.TerritoryID = cli.TerritoryID
INNER JOIN DimTempo dt ON dt.DataKey = l.DataKey;
