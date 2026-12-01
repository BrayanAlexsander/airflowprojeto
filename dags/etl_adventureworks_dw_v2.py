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


def run_sql_file(file_path, mensagem):
    """Executa um script SQL de carga no Data Warehouse."""
    dw_hook = PostgresHook(postgres_conn_id='postgres_dw')
    dw_hook.run(read_sql_file(file_path))
    return mensagem

def extract_and_load_dim_produto(**context):
    """Carrega a dimensão Produto a partir do script de ETL."""
    return run_sql_file(
        'scripts/etl/load_dim_produto.sql',
        'Dimensão Produto carregada (bicicletas, acessórios e vestuário)'
    )

def extract_and_load_dim_cliente(**context):
    """Carrega a dimensão Cliente a partir do script de ETL."""
    return run_sql_file(
        'scripts/etl/load_dim_cliente.sql',
        'Dimensão Cliente carregada (América do Norte e Europa)'
    )

def extract_and_load_dim_vendedor(**context):
    """Carrega a dimensão Vendedor a partir do script de ETL."""
    return run_sql_file(
        'scripts/etl/load_dim_vendedor.sql',
        'Dimensão Vendedor carregada com metas de venda'
    )

def extract_and_load_dim_territorio(**context):
    """Carrega a dimensão Território a partir do script de ETL."""
    return run_sql_file(
        'scripts/etl/load_dim_territorio.sql',
        'Dimensão Território carregada'
    )

def extract_and_load_fact_vendas(**context):
    """Gera a amostra analítica de vendas com sazonalidade, canal e desconto."""
    return run_sql_file(
        'scripts/etl/load_fact_vendas.sql',
        'Fatos de vendas carregados (amostra semanal de jan/2023 a jun/2024)'
    )

def executar_qualidade(**context):
    """Valida volume, valores e cobertura temporal antes de liberar os KPIs."""
    return run_sql_file(
        'scripts/etl/data_quality.sql',
        'Qualidade da carga aprovada e registrada em AuditCarga'
    )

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

data_quality = PythonOperator(
    task_id='data_quality',
    python_callable=executar_qualidade,
    dag=dag,
)

create_dimensions >> create_fact_table >> create_views >> populate_dim_tempo

populate_dim_tempo >> [load_dim_produto, load_dim_cliente, load_dim_vendedor, load_dim_territorio]

[load_dim_produto, load_dim_cliente, load_dim_vendedor, load_dim_territorio] >> load_fact_vendas >> data_quality

