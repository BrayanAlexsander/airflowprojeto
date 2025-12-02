SELECT 
    dt.Ano,
    dt.Mes,
    dt.NomeMes,
    fv.OnlineOrderFlag AS PedidoOnline,
    fv.Status AS StatusPedido,
    COUNT(DISTINCT fv.SalesOrderID) AS TotalPedidos,
    COUNT(DISTINCT fv.ClienteKey) AS TotalClientes,
    SUM(fv.LineTotal) AS ValorTotalVendas,
    AVG(fv.LineTotal) AS TicketMedio,
    COUNT(DISTINCT fv.SalesOrderID)::DECIMAL / NULLIF(COUNT(DISTINCT fv.ClienteKey), 0) AS PedidosPorCliente,
    -- Taxa de conversão: pedidos completos / total de pedidos
    SUM(CASE WHEN fv.Status = '5' THEN 1 ELSE 0 END)::DECIMAL / 
    NULLIF(COUNT(DISTINCT fv.SalesOrderID), 0) * 100 AS TaxaConversaoCompleta
FROM FactVendas fv
INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey
GROUP BY 
    dt.Ano, dt.Mes, dt.NomeMes, fv.OnlineOrderFlag, fv.Status
ORDER BY 
    dt.Ano DESC, dt.Mes DESC, fv.OnlineOrderFlag, fv.Status;

