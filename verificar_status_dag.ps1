Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Verificação do Status do Projeto" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "1. Verificando containers..." -ForegroundColor Yellow
docker-compose ps

Write-Host ""
Write-Host "2. Verificando dados no Data Warehouse..." -ForegroundColor Yellow
Write-Host ""

docker exec airflowprojeto-postgres_dw-1 psql -U dw_user -d adventureworks_dw -c "
SELECT 
    'DimTempo' AS Tabela, 
    COUNT(*) AS Total_Registros 
FROM DimTempo
UNION ALL
SELECT 'DimProduto', COUNT(*) FROM DimProduto
UNION ALL
SELECT 'DimCliente', COUNT(*) FROM DimCliente
UNION ALL
SELECT 'DimVendedor', COUNT(*) FROM DimVendedor
UNION ALL
SELECT 'DimTerritorio', COUNT(*) FROM DimTerritorio
UNION ALL
SELECT 'FactVendas', COUNT(*) FROM FactVendas
ORDER BY Tabela;
"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Próximos passos:" -ForegroundColor Yellow
Write-Host "1. Verifique no Airflow UI se todas as tasks estão verdes" -ForegroundColor White
Write-Host "2. Se FactVendas > 0, execute a DAG de KPIs" -ForegroundColor White
Write-Host "3. Execute: .\verificar_dados.ps1 para ver detalhes" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan

