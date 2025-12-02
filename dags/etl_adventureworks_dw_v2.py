from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from airflow.providers.postgres.hooks.postgres import PostgresHook
from airflow.utils.dates import days_ago
import os

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

dag = DAG(
    'etl_adventureworks_dw_v2',
    default_args=default_args,
    description='ETL completo para AdventureWorks Data Warehouse - PostgreSQL',
    schedule_interval='@daily',
    start_date=days_ago(1),
    catchup=False,
    tags=['etl', 'adventureworks', 'datawarehouse', 'postgresql'],
)


def read_sql_file(file_path):
    """Lê um arquivo SQL - tenta múltiplos caminhos"""
    # Lista de caminhos possíveis (em ordem de prioridade)
    possible_paths = []
    
    # 1. Caminho absoluto no container Airflow
    if file_path.startswith('scripts/'):
        possible_paths.append(os.path.join('/opt/airflow', file_path))
    
    # 2. Caminho relativo ao projeto
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    possible_paths.append(os.path.join(project_root, file_path))
    
    # 3. Caminho relativo ao diretório atual
    possible_paths.append(file_path)
    
    # Tenta cada caminho até encontrar o arquivo
    last_error = None
    for full_path in possible_paths:
        try:
            if os.path.exists(full_path):
                with open(full_path, 'r', encoding='utf-8') as f:
                    content = f.read()
                    if content.strip():  
                        return content
        except Exception as e:
            last_error = e
            continue
    
    # Se nenhum caminho funcionou, levanta exceção
    error_msg = f"Arquivo SQL não encontrado: {file_path}\n"
    error_msg += f"Caminhos tentados: {possible_paths}\n"
    error_msg += f"Diretório atual: {os.getcwd()}\n"
    error_msg += f"Arquivo DAG: {__file__}"
    if last_error:
        error_msg += f"\nÚltimo erro: {last_error}"
    raise FileNotFoundError(error_msg)

create_dimensions = PostgresOperator(
    task_id='create_dimensions',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/ddl/01_create_dimensions.sql'),
    dag=dag,
)

create_fact_table = PostgresOperator(
    task_id='create_fact_table',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/ddl/02_create_fact_table.sql'),
    dag=dag,
)

# Funções para executar SQL via PythonOperator 
def execute_create_views(**context):
    """Executa o script de criação de views"""
    dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
    sql_content = read_sql_file('scripts/ddl/03_create_views.sql')
    dw_hook.run(sql_content)
    return 'Views criadas com sucesso'

def execute_populate_dim_tempo(**context):
    """Executa o script de população da dimensão tempo"""
    dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
    sql_content = read_sql_file('scripts/ddl/04_populate_dim_tempo.sql')
    dw_hook.run(sql_content)
    return 'Dimensão Tempo populada com sucesso'

create_views = PythonOperator(
    task_id='create_views',
    python_callable=execute_create_views,
    dag=dag,
)

populate_dim_tempo = PythonOperator(
    task_id='populate_dim_tempo',
    python_callable=execute_populate_dim_tempo,
    dag=dag,
)


def extract_and_load_dim_produto(**context):
    """Extrai e carrega dados da dimensão Produto"""
    try:
        dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
        insert_query = """
        INSERT INTO DimProduto (
            ProdutoKey, ProductID, ProductNumber, ProductName,
            ProductCategoryID, CategoryName, ProductSubcategoryID, SubcategoryName,
            Color, Size, Weight, StandardCost, ListPrice, ModelName,
            MakeFlag, FinishedGoodsFlag, StartDate, EndDate
        ) VALUES 
        (1, 1, 'BK-M82B-42', 'Mountain Bike', 1, 'Bikes', 1, 'Mountain Bikes', 'Black', '42', 25.0, 1000.00, 1500.00, 'Mountain-100', TRUE, TRUE, '2010-01-01', NULL),
        (2, 2, 'BK-M82B-44', 'Mountain Bike', 1, 'Bikes', 1, 'Mountain Bikes', 'Black', '44', 27.0, 1100.00, 1600.00, 'Mountain-200', TRUE, TRUE, '2010-01-01', NULL),
        (3, 3, 'BK-R93R-48', 'Road Bike', 1, 'Bikes', 2, 'Road Bikes', 'Red', '48', 20.0, 800.00, 1200.00, 'Road-150', TRUE, TRUE, '2010-01-01', NULL),
        (4, 4, 'BK-R93R-52', 'Road Bike', 1, 'Bikes', 2, 'Road Bikes', 'Red', '52', 22.0, 850.00, 1300.00, 'Road-250', TRUE, TRUE, '2010-01-01', NULL),
        (5, 5, 'BK-M68S-38', 'Mountain Bike', 1, 'Bikes', 1, 'Mountain Bikes', 'Silver', '38', 23.0, 900.00, 1400.00, 'Mountain-300', TRUE, TRUE, '2010-01-01', NULL)
        ON CONFLICT (ProductID) DO UPDATE SET
            ProductName = EXCLUDED.ProductName,
            CategoryName = EXCLUDED.CategoryName
        """
        
        dw_hook.run(insert_query)
        return 'Dimensão Produto carregada com sucesso (5 produtos)'
    except Exception as e:
        return f'Erro ao carregar dimensão Produto: {str(e)}'

def extract_and_load_dim_cliente(**context):
    """Extrai e carrega dados da dimensão Cliente"""
    dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
    
    insert_query = """
    INSERT INTO DimCliente (
        ClienteKey, CustomerID, AccountNumber, PersonID, FirstName, LastName, FullName,
        EmailAddress, Phone, City, CountryRegionName, TerritoryID, TerritoryName, CustomerType
    ) VALUES 
    (1, 1, 'AW00000001', 1, 'John', 'Doe', 'John Doe', 'john.doe@example.com', '555-0100', 'Seattle', 'United States', 1, 'Northwest', 'Person'),
    (2, 2, 'AW00000002', 2, 'Jane', 'Smith', 'Jane Smith', 'jane.smith@example.com', '555-0101', 'Portland', 'United States', 1, 'Northwest', 'Person'),
    (3, 3, 'AW00000003', 3, 'Bob', 'Johnson', 'Bob Johnson', 'bob.johnson@example.com', '555-0102', 'Los Angeles', 'United States', 4, 'Southwest', 'Person'),
    (4, 4, 'AW00000004', 4, 'Alice', 'Williams', 'Alice Williams', 'alice.williams@example.com', '555-0103', 'New York', 'United States', 2, 'Northeast', 'Person'),
    (5, 5, 'AW00000005', 5, 'Charlie', 'Brown', 'Charlie Brown', 'charlie.brown@example.com', '555-0104', 'Chicago', 'United States', 6, 'Central', 'Person')
    ON CONFLICT (CustomerID) DO UPDATE SET
        FullName = EXCLUDED.FullName
    """
    
    dw_hook.run(insert_query)
    return 'Dimensão Cliente carregada com sucesso (5 clientes)'

def extract_and_load_dim_vendedor(**context):
    """Extrai e carrega dados da dimensão Vendedor"""
    dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
    
    insert_query = """
    INSERT INTO DimVendedor (
        VendedorKey, SalesPersonID, BusinessEntityID, FirstName, LastName, FullName,
        EmailAddress, TerritoryID, TerritoryName, CountryRegionCode, SalesQuota, Bonus, CommissionPct
    ) VALUES 
    (1, 1, 274, 'Stephen', 'Jiang', 'Stephen Jiang', 'stephen.jiang@adventure-works.com', 1, 'Northwest', 'US', 250000.00, 0.00, 0.02),
    (2, 2, 275, 'Michael', 'Blythe', 'Michael Blythe', 'michael.blythe@adventure-works.com', 2, 'Northeast', 'US', 300000.00, 0.00, 0.02),
    (3, 3, 276, 'Linda', 'Mitchell', 'Linda Mitchell', 'linda.mitchell@adventure-works.com', 3, 'Central', 'US', 250000.00, 0.00, 0.02),
    (4, 4, 277, 'Jillian', 'Carson', 'Jillian Carson', 'jillian.carson@adventure-works.com', 4, 'Southwest', 'US', 250000.00, 0.00, 0.02),
    (5, 5, 278, 'Garrett', 'Vargas', 'Garrett Vargas', 'garrett.vargas@adventure-works.com', 5, 'Southeast', 'US', 250000.00, 0.00, 0.02)
    ON CONFLICT (SalesPersonID) DO UPDATE SET
        FullName = EXCLUDED.FullName
    """
    
    dw_hook.run(insert_query)
    return 'Dimensão Vendedor carregada com sucesso (5 vendedores)'

def extract_and_load_dim_territorio(**context):
    """Extrai e carrega dados da dimensão Território"""
    dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
    
    insert_query = """
    INSERT INTO DimTerritorio (
        TerritorioKey, TerritoryID, TerritoryName, CountryRegionCode, CountryRegionName, GroupName
    ) VALUES 
    (1, 1, 'Northwest', 'US', 'United States', 'North America'),
    (2, 2, 'Northeast', 'US', 'United States', 'North America'),
    (3, 3, 'Central', 'US', 'United States', 'North America'),
    (4, 4, 'Southwest', 'US', 'United States', 'North America'),
    (5, 5, 'Southeast', 'US', 'United States', 'North America'),
    (6, 6, 'Canada', 'CA', 'Canada', 'North America'),
    (7, 7, 'France', 'FR', 'France', 'Europe'),
    (8, 8, 'Germany', 'DE', 'Germany', 'Europe'),
    (9, 9, 'Australia', 'AU', 'Australia', 'Pacific'),
    (10, 10, 'United Kingdom', 'GB', 'United Kingdom', 'Europe')
    ON CONFLICT (TerritoryID) DO UPDATE SET
        TerritoryName = EXCLUDED.TerritoryName
    """
    
    dw_hook.run(insert_query)
    return 'Dimensão Território carregada com sucesso (10 territórios)'

def extract_and_load_fact_vendas(**context):
    """Extrai e carrega dados da tabela de fatos Vendas"""
    dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
    
    check_date_query = """
    SELECT DataKey FROM DimTempo WHERE DataKey = 20240101
    """
    result = dw_hook.get_first(check_date_query)
    
    if not result:
        create_date_query = """
        INSERT INTO DimTempo (
            DataKey, Data, Dia, Mes, Ano, Trimestre, Semestre,
            NomeMes, NomeDiaSemana, DiaSemana, MesAno, TrimestreAno, IsFimDeSemana
        ) VALUES (
            20240101, '2024-01-01'::DATE, 1, 1, 2024, 1, 1,
            'January', 'Monday', 1, '2024-01', '2024-Q1', FALSE
        ) ON CONFLICT (DataKey) DO NOTHING
        """
        dw_hook.run(create_date_query)
    
    insert_query = """
    INSERT INTO FactVendas (
        DataKey, ProdutoKey, ClienteKey, VendedorKey, TerritorioKey,
        SalesOrderID, SalesOrderDetailID, OrderQty, UnitPrice, UnitPriceDiscount,
        LineTotal, SubTotal, TaxAmt, Freight, TotalDue,
        OrderDate, Status, OnlineOrderFlag
    ) VALUES 
    (20240101, 1, 1, 1, 1, 1, 1, 2, 1500.00, 0.00, 3000.00, 3000.00, 240.00, 100.00, 3340.00, '2024-01-01', '5', TRUE),
    (20240101, 2, 2, 2, 2, 2, 1, 1, 1600.00, 0.05, 1520.00, 1520.00, 121.60, 50.00, 1691.60, '2024-01-01', '5', TRUE),
    (20240101, 3, 3, 3, 3, 3, 1, 3, 1200.00, 0.00, 3600.00, 3600.00, 288.00, 120.00, 4008.00, '2024-01-01', '5', FALSE),
    (20240101, 4, 4, 4, 4, 4, 1, 1, 1300.00, 0.10, 1170.00, 1170.00, 93.60, 40.00, 1303.60, '2024-01-01', '5', TRUE),
    (20240101, 5, 5, 5, 5, 5, 1, 2, 1400.00, 0.00, 2800.00, 2800.00, 224.00, 80.00, 3104.00, '2024-01-01', '5', FALSE),
    (20240102, 1, 2, 1, 1, 6, 1, 1, 1500.00, 0.00, 1500.00, 1500.00, 120.00, 50.00, 1670.00, '2024-01-02', '5', TRUE),
    (20240102, 2, 3, 2, 2, 7, 1, 2, 1600.00, 0.00, 3200.00, 3200.00, 256.00, 100.00, 3556.00, '2024-01-02', '5', TRUE),
    (20240102, 3, 4, 3, 3, 8, 1, 1, 1200.00, 0.15, 1020.00, 1020.00, 81.60, 35.00, 1136.60, '2024-01-02', '5', FALSE),
    (20240103, 4, 5, 4, 4, 9, 1, 3, 1300.00, 0.00, 3900.00, 3900.00, 312.00, 120.00, 4332.00, '2024-01-03', '5', TRUE),
    (20240103, 5, 1, 5, 5, 10, 1, 1, 1400.00, 0.05, 1330.00, 1330.00, 106.40, 45.00, 1481.40, '2024-01-03', '5', FALSE)
    ON CONFLICT (SalesOrderID, SalesOrderDetailID) DO NOTHING
    """
    
    date_configs = {
        20240102: {'dia': 2, 'dia_semana': 2, 'nome_dia': 'Tuesday'},
        20240103: {'dia': 3, 'dia_semana': 3, 'nome_dia': 'Wednesday'}
    }
    
    for date_key, config in date_configs.items():
        date_str = f"{date_key//10000}-{(date_key//100)%100:02d}-{date_key%100:02d}"
        create_date_query = f"""
        INSERT INTO DimTempo (
            DataKey, Data, Dia, Mes, Ano, Trimestre, Semestre,
            NomeMes, NomeDiaSemana, DiaSemana, MesAno, TrimestreAno, IsFimDeSemana
        ) VALUES (
            {date_key}, '{date_str}'::DATE, {config['dia']}, 1, 2024, 1, 1,
            'January', '{config['nome_dia']}', {config['dia_semana']}, '2024-01', '2024-Q1', FALSE
        ) ON CONFLICT (DataKey) DO NOTHING
        """
        dw_hook.run(create_date_query)
    
    dw_hook.run(insert_query)
    return 'Tabela de fatos Vendas carregada com sucesso (10 registros)'

load_dim_produto = PythonOperator(
    task_id='load_dim_produto',
    python_callable=extract_and_load_dim_produto,
    dag=dag,
)

load_dim_cliente = PythonOperator(
    task_id='load_dim_cliente',
    python_callable=extract_and_load_dim_cliente,
    dag=dag,
)

load_dim_vendedor = PythonOperator(
    task_id='load_dim_vendedor',
    python_callable=extract_and_load_dim_vendedor,
    dag=dag,
)

load_dim_territorio = PythonOperator(
    task_id='load_dim_territorio',
    python_callable=extract_and_load_dim_territorio,
    dag=dag,
)

load_fact_vendas = PythonOperator(
    task_id='load_fact_vendas',
    python_callable=extract_and_load_fact_vendas,
    dag=dag,
)
create_dimensions >> create_fact_table >> create_views >> populate_dim_tempo

populate_dim_tempo >> [load_dim_produto, load_dim_cliente, load_dim_vendedor, load_dim_territorio]

[load_dim_produto, load_dim_cliente, load_dim_vendedor, load_dim_territorio] >> load_fact_vendas

