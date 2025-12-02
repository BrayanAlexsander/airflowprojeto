from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.postgres.operators.postgres import PostgresOperator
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
    'kpi_calculations',
    default_args=default_args,
    description='Cálculo dos 10 Indicadores (KPIs) do Data Warehouse',
    schedule_interval='@daily',
    start_date=days_ago(1),
    catchup=False,
    tags=['kpi', 'indicators', 'analytics'],
)

def read_sql_file(file_path):
    """Lê um arquivo SQL"""
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    full_path = os.path.join(project_root, file_path)
    
    with open(full_path, 'r', encoding='utf-8') as f:
        return f.read()

kpi_01_total_vendas = PostgresOperator(
    task_id='kpi_01_total_vendas_periodo',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_01_total_vendas_periodo.sql'),
    dag=dag,
)

kpi_02_quantidade_produtos = PostgresOperator(
    task_id='kpi_02_quantidade_produtos_vendidos',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_02_quantidade_produtos_vendidos.sql'),
    dag=dag,
)

kpi_03_ticket_medio = PostgresOperator(
    task_id='kpi_03_ticket_medio_cliente',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_03_ticket_medio_cliente.sql'),
    dag=dag,
)

kpi_04_vendas_regiao = PostgresOperator(
    task_id='kpi_04_vendas_por_regiao',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_04_vendas_por_regiao.sql'),
    dag=dag,
)

kpi_05_top10_produtos = PostgresOperator(
    task_id='kpi_05_top10_produtos_vendidos',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_05_top10_produtos_vendidos.sql'),
    dag=dag,
)

kpi_06_crescimento = PostgresOperator(
    task_id='kpi_06_crescimento_vendas',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_06_crescimento_vendas.sql'),
    dag=dag,
)

kpi_07_vendas_categoria = PostgresOperator(
    task_id='kpi_07_vendas_por_categoria',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_07_vendas_por_categoria.sql'),
    dag=dag,
)

kpi_08_performance_vendedores = PostgresOperator(
    task_id='kpi_08_performance_vendedores',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_08_performance_vendedores.sql'),
    dag=dag,
)

kpi_09_taxa_conversao = PostgresOperator(
    task_id='kpi_09_taxa_conversao_pedidos',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_09_taxa_conversao_pedidos.sql'),
    dag=dag,
)

kpi_10_sazonalidade = PostgresOperator(
    task_id='kpi_10_analise_sazonalidade',
    postgres_conn_id='postgres_dw',
    sql=read_sql_file('scripts/queries/kpi_10_analise_sazonalidade.sql'),
    dag=dag,
)

[kpi_01_total_vendas, kpi_02_quantidade_produtos, kpi_03_ticket_medio,
 kpi_04_vendas_regiao, kpi_05_top10_produtos, kpi_06_crescimento,
 kpi_07_vendas_categoria, kpi_08_performance_vendedores, kpi_09_taxa_conversao,
 kpi_10_sazonalidade]

