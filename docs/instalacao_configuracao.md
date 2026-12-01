# Guia de Instalação e Configuração

## Pré-requisitos

- Docker Desktop instalado e rodando
- Docker Compose instalado
- Git (opcional, para clonar o repositório)
- 8GB de RAM mínimo recomendado
- 10GB de espaço em disco

## Instalação

### 1. Clonar o Repositório

```bash
git clone https://github.com/BrayanAlexsander/airflowprojeto.git
cd airflowprojeto
```

### 2. Configurar Variáveis de Ambiente

Crie um arquivo `.env` na raiz do projeto (opcional, valores padrão já estão no docker-compose.yml):

```env
AIRFLOW_UID=50000
POSTGRES_USER=airflow
POSTGRES_PASSWORD=airflow
POSTGRES_DB=airflow
DW_POSTGRES_USER=dw_user
DW_POSTGRES_PASSWORD=dw_password
DW_POSTGRES_DB=adventureworks_dw
```

### 3. Inicializar o Ambiente Airflow

No Windows PowerShell:

```powershell
$env:AIRFLOW_UID = "50000"
docker-compose up airflow-init
```

No Linux/Mac:

```bash
export AIRFLOW_UID=$(id -u)
docker-compose up airflow-init
```

### 4. Iniciar os Serviços

```bash
docker-compose up -d
```

Isso iniciará:
- PostgreSQL (banco do Airflow) na porta padrão
- PostgreSQL Data Warehouse na porta 5433
- Airflow Webserver na porta 8080
- Airflow Scheduler

### 5. Acessar o Airflow

Abra o navegador em: http://localhost:8080

- **Usuário**: airflow
- **Senha**: airflow

## Configuração de Conexões

### 1. Conexão com Data Warehouse

No Airflow UI:
1. Vá em Admin → Connections
2. Clique em "Add a new record"
3. Configure:
   - **Connection Id**: `postgres_dw`
   - **Connection Type**: `Postgres`
   - **Host**: `postgres_dw`
   - **Schema**: `adventureworks_dw`
   - **Login**: `dw_user`
   - **Password**: `dw_password`
   - **Port**: `5432`

### 2. Conexão com Banco Origem (AdventureWorks)

Se você tiver o banco AdventureWorks disponível:

1. Vá em Admin → Connections
2. Clique em "Add a new record"
3. Configure:
   - **Connection Id**: `postgres_source`
   - **Connection Type**: `Postgres` (ou `MSSQL` se for SQL Server)
   - **Host**: `[seu-host]`
   - **Schema**: `AdventureWorks`
   - **Login**: `[seu-usuario]`
   - **Password**: `[sua-senha]`
   - **Port**: `[sua-porta]`

## Executando as DAGs

### 1. Ativar as DAGs

1. No Airflow UI, vá em DAGs
2. Encontre as DAGs:
   - `etl_adventureworks_dw_v2`
   - `kpi_calculations`
3. Ative cada DAG usando o toggle switch

### 2. Executar Manualmente

1. Clique na DAG desejada
2. Clique no botão "Trigger DAG"
3. Acompanhe a execução na interface

### 3. Verificar Logs

1. Clique em uma tarefa específica
2. Clique em "Log" para ver os logs de execução

## Verificando o Data Warehouse

### Conectar ao PostgreSQL Data Warehouse

```bash
docker exec -it airflowprojeto-postgres_dw-1 psql -U dw_user -d adventureworks_dw
```

### Consultas de Verificação

```sql
-- Verificar dimensões
SELECT COUNT(*) FROM DimTempo;
SELECT COUNT(*) FROM DimProduto;
SELECT COUNT(*) FROM DimCliente;
SELECT COUNT(*) FROM DimVendedor;
SELECT COUNT(*) FROM DimTerritorio;

-- Verificar fatos
SELECT COUNT(*) FROM FactVendas;

-- Executar um KPI
\i scripts/queries/kpi_01_total_vendas_periodo.sql
```

## Solução de Problemas

### Erro: "Connection refused"

Verifique se os containers estão rodando:
```bash
docker-compose ps
```

### Erro: "Permission denied"

No Linux/Mac, ajuste as permissões:
```bash
sudo chown -R $AIRFLOW_UID:$AIRFLOW_UID ./dags ./logs ./plugins
```

### Erro: "DAG not found"

Verifique se os arquivos estão no diretório `dags/`:
```bash
ls -la dags/
```

### Limpar e Reiniciar

```bash
docker-compose down -v
docker-compose up -d
```

## Próximos Passos

1. Carregar dados do AdventureWorks (se disponível)
2. Executar as DAGs de ETL
3. Verificar os dados no Data Warehouse
4. Executar as queries de KPIs
5. Analisar os resultados

## Suporte

Para questões e problemas, consulte:
- Documentação do Apache Airflow: https://airflow.apache.org/docs/
- Documentação do PostgreSQL: https://www.postgresql.org/docs/
- Issues no GitHub do projeto

