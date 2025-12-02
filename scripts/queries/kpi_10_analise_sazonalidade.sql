SELECT 
    dt.Ano,
    dt.Mes,
    dt.NomeMes,
    dt.Trimestre,
    dt.NomeDiaSemana,
    dt.IsFimDeSemana,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    COUNT(DISTINCT fv.ClienteKey) AS TotalClientes,
    SUM(fv.OrderQty) AS QuantidadeTotalVendida,
    SUM(fv.LineTotal) AS ValorTotalVendas,
    AVG(fv.LineTotal) AS TicketMedio,
    -- Média de vendas por dia útil vs fim de semana
    CASE 
        WHEN dt.IsFimDeSemana THEN 'Fim de Semana'
        ELSE 'Dia Útil'
    END AS TipoDia
FROM FactVendas fv
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
GROUP BY 
    dt.Ano, dt.Mes, dt.NomeMes, dt.Trimestre, dt.NomeDiaSemana, dt.IsFimDeSemana
ORDER BY 
    dt.Ano DESC, dt.Mes DESC, dt.NomeDiaSemana;

-- Análise adicional: Comparação de vendas por trimestre
SELECT 
    dt.Ano,
    dt.Trimestre,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    SUM(fv.LineTotal) AS ValorTotalVendas,
    AVG(fv.LineTotal) AS TicketMedio,
    -- Comparação com média anual
    SUM(fv.LineTotal) / NULLIF(
        (SELECT SUM(fv2.LineTotal) 
         FROM FactVendas fv2 
         INNER JOIN DimTempo dt2 ON fv2.DataKey = dt2.DataKey 
         WHERE dt2.Ano = dt.Ano), 0
    ) * 100 AS PercentualDoAno
FROM FactVendas fv
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
GROUP BY 
    dt.Ano, dt.Trimestre
ORDER BY 
    dt.Ano DESC, dt.Trimestre DESC;

