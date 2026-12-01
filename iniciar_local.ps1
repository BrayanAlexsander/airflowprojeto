$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$env:AIRFLOW_HOME = Join-Path $root ".airflow"
$env:PYTHONPATH = Join-Path $root ".airflow\pywin"
$env:AIRFLOW__CORE__LOAD_EXAMPLES = "False"
$env:AIRFLOW__CORE__EXECUTOR = "SequentialExecutor"
$env:AIRFLOW__CORE__DAGS_FOLDER = Join-Path $root "dags"
$env:AIRFLOW__DATABASE__SQL_ALCHEMY_CONN = "postgresql+psycopg2://airflow:airflow@localhost:5432/airflow"

$airflow = Join-Path $root ".venv\Scripts\airflow.exe"
if (-not (Test-Path $airflow)) {
    Write-Host "Ambiente Python não encontrado em .venv." -ForegroundColor Red
    exit 1
}

& $airflow dags unpause etl_adventureworks_dw_v2 | Out-Null
& $airflow dags unpause kpi_calculations | Out-Null

Write-Host "Interface: http://127.0.0.1:8080  (usuário airflow / senha airflow)" -ForegroundColor Green
Write-Host "No Windows o scheduler do Airflow não permanece no ar. Para executar as DAGs:" -ForegroundColor Yellow
Write-Host "  .\.venv\Scripts\airflow dags test etl_adventureworks_dw_v2 2026-11-27" -ForegroundColor White
Write-Host "  .\.venv\Scripts\airflow dags test kpi_calculations 2026-11-27" -ForegroundColor White

$python = Join-Path $root ".venv\Scripts\python.exe"
& $python -c "from airflow.www.app import create_app; create_app().run(host='127.0.0.1', port=8080, debug=False, use_reloader=False)"
