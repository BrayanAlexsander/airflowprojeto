Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Verificação dos Dados do Data Warehouse" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$containerName = "airflowprojeto-postgres_dw-1"
$containerStatus = docker ps --filter "name=$containerName" --format "{{.Status}}"

if (-not $containerStatus) {
    Write-Host "ERRO: Container $containerName não está rodando!" -ForegroundColor Red
    Write-Host "Execute: docker-compose up -d" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Container está rodando: $containerStatus" -ForegroundColor Green
Write-Host ""

Write-Host "Executando verificação dos dados..." -ForegroundColor Yellow
Write-Host ""

docker exec -i $containerName psql -U dw_user -d adventureworks_dw -f /dev/stdin < scripts/verificar_dados_dw.sql

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Verificação concluída!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Se todas as tabelas mostram registros > 0, os dados foram carregados com sucesso!" -ForegroundColor Green
Write-Host ""

