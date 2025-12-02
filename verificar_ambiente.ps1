Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Verificação do Ambiente Airflow" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "1. Verificando Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version
    Write-Host "   ✓ Docker instalado: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Docker não encontrado!" -ForegroundColor Red
    Write-Host "   Instale o Docker Desktop: https://www.docker.com/products/docker-desktop/" -ForegroundColor Yellow
    exit 1
}

Write-Host "2. Verificando Docker Compose..." -ForegroundColor Yellow
try {
    $composeVersion = docker-compose --version
    Write-Host "   ✓ Docker Compose instalado: $composeVersion" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Docker Compose não encontrado!" -ForegroundColor Red
    exit 1
}

Write-Host "3. Verificando se Docker está rodando..." -ForegroundColor Yellow
try {
    docker ps | Out-Null
    Write-Host "   ✓ Docker está rodando" -ForegroundColor Green
} catch {
    Write-Host "   ✗ Docker não está rodando!" -ForegroundColor Red
    Write-Host "   Inicie o Docker Desktop e tente novamente" -ForegroundColor Yellow
    exit 1
}

Write-Host "4. Verificando imagem do Airflow..." -ForegroundColor Yellow
$airflowImage = docker images apache/airflow:2.7.0 --format "{{.Repository}}:{{.Tag}}"
if ($airflowImage -eq "apache/airflow:2.7.0") {
    Write-Host "   ✓ Imagem apache/airflow:2.7.0 encontrada" -ForegroundColor Green
} else {
    Write-Host "   ⚠ Imagem apache/airflow:2.7.0 não encontrada" -ForegroundColor Yellow
    Write-Host "   Baixando imagem..." -ForegroundColor Yellow
    docker pull apache/airflow:2.7.0
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✓ Imagem baixada com sucesso" -ForegroundColor Green
    } else {
        Write-Host "   ✗ Erro ao baixar imagem" -ForegroundColor Red
        exit 1
    }
}

Write-Host "5. Verificando variável AIRFLOW_UID..." -ForegroundColor Yellow
if ($env:AIRFLOW_UID) {
    Write-Host "   ✓ AIRFLOW_UID definida: $env:AIRFLOW_UID" -ForegroundColor Green
} else {
    Write-Host "   ⚠ AIRFLOW_UID não definida" -ForegroundColor Yellow
    Write-Host "   Definindo AIRFLOW_UID=50000..." -ForegroundColor Yellow
    $env:AIRFLOW_UID = "50000"
    Write-Host "   ✓ AIRFLOW_UID definida: $env:AIRFLOW_UID" -ForegroundColor Green
}

Write-Host "6. Verificando arquivos do projeto..." -ForegroundColor Yellow
$requiredFiles = @("docker-compose.yml", "requirements.txt", "dags")
$allFilesExist = $true
foreach ($file in $requiredFiles) {
    if (Test-Path $file) {
        Write-Host "   ✓ $file encontrado" -ForegroundColor Green
    } else {
        Write-Host "   ✗ $file não encontrado" -ForegroundColor Red
        $allFilesExist = $false
    }
}

if (-not $allFilesExist) {
    Write-Host "   ⚠ Alguns arquivos estão faltando" -ForegroundColor Yellow
}

Write-Host "7. Verificando containers existentes..." -ForegroundColor Yellow
$containers = docker ps -a --filter "name=airflow" --format "{{.Names}}"
if ($containers) {
    Write-Host "   ⚠ Containers do Airflow encontrados:" -ForegroundColor Yellow
    $containers | ForEach-Object { Write-Host "     - $_" -ForegroundColor Yellow }
    Write-Host "   Considere executar: docker-compose down -v" -ForegroundColor Yellow
} else {
    Write-Host "   ✓ Nenhum container antigo encontrado" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Verificação concluída!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Próximos passos:" -ForegroundColor Yellow
Write-Host "1. Execute: docker-compose up airflow-init" -ForegroundColor White
Write-Host "2. Aguarde a inicialização completar" -ForegroundColor White
Write-Host "3. Execute: docker-compose up -d" -ForegroundColor White
Write-Host ""

