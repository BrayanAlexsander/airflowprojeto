WITH VendasMensais AS (
    SELECT 
        dt.Ano,
        dt.Mes,
        dt.NomeMes,
        SUM(fv.LineTotal) AS TotalVendas,
        COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos
    FROM FactVendas fv
    INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
    GROUP BY dt.Ano, dt.Mes, dt.NomeMes
),
VendasComAnterior AS (
    SELECT 
        Ano,
        Mes,
        NomeMes,
        TotalVendas,
        TotalPedidos,
        LAG(TotalVendas) OVER (ORDER BY Ano, Mes) AS VendasMesAnterior,
        LAG(TotalPedidos) OVER (ORDER BY Ano, Mes) AS PedidosMesAnterior
    FROM VendasMensais
)
SELECT 
    Ano,
    Mes,
    NomeMes,
    TotalVendas,
    TotalPedidos,
    VendasMesAnterior,
    TotalVendas - COALESCE(VendasMesAnterior, 0) AS VariacaoAbsoluta,
    CASE 
        WHEN VendasMesAnterior > 0 THEN 
            ((TotalVendas - VendasMesAnterior) / VendasMesAnterior) * 100
        ELSE NULL
    END AS VariacaoPercentual,
    CASE 
        WHEN TotalVendas > COALESCE(VendasMesAnterior, 0) THEN 'Crescimento'
        WHEN TotalVendas < COALESCE(VendasMesAnterior, 0) THEN 'Queda'
        ELSE 'Estável'
    END AS Tendencia
FROM VendasComAnterior
ORDER BY Ano DESC, Mes DESC;

