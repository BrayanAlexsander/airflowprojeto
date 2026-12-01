[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Airflow](https://img.shields.io/badge/Apache%20Airflow-2.7.0-blue)](https://airflow.apache.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-13-blue)](https://www.postgresql.org/)

## Descrição do Projeto

Este projeto implementa um **Data Warehouse multidimensional** baseado no conjunto de dados AdventureWorks, utilizando **Apache Airflow** para processos ETL e **PostgreSQL** como banco de dados.

## Objetivos

- Construção de processos ETL (Extract, Transform, Load)
- Modelagem de dados multidimensional (Star Schema)
- Reconhecimento de padrões em dados
- Produção de escrita técnica no formato acadêmico
- Implementação de 10 indicadores estratégicos (KPIs)
- Automação de processos com Apache Airflow

## Estrutura do Projeto

```
airflowprojeto/
├── dags/                    # DAGs do Apache Airflow
├── scripts/                 # Scripts SQL e utilitários
│   ├── ddl/                # Scripts de criação do Data Warehouse
│   └── queries/            # Queries para cálculo de indicadores
├── config/                  # Arquivos de configuração
├── docs/                    # Documentação do projeto
└── docker-compose.yml       # Configuração do Airflow com Docker
```

## Modelo Multidimensional

O Data Warehouse implementa um modelo estrela (star schema) com as seguintes dimensões e fatos:

### Dimensões:
- **DimTempo**: Dimensão temporal
- **DimProduto**: Dimensão de produtos
- **DimCliente**: Dimensão de clientes
- **DimVendedor**: Dimensão de vendedores
- **DimTerritorio**: Dimensão de territórios/regiões

### Fato:
- **FactVendas**: Tabela de fatos de vendas

## Indicadores (KPIs)

1. Total de Vendas por Período
2. Margem Bruta Estimada
3. Ticket Médio por Cliente
4. Vendas por Região/Território
5. Concentração de Receita (Pareto)
6. Crescimento de Vendas (Mês a Mês)
7. Vendas por Categoria de Produto
8. Performance de Vendedores
9. Frete e Desconto por Canal
10. Análise de Sazonalidade

## Pré-requisitos

- **Docker Desktop** (versão 4.0 ou superior)
- **Docker Compose** (geralmente vem com Docker Desktop)
- **Git** (opcional, para clonar o repositório)

## Instalação

### 1. Clonar o Repositório

```bash
git clone https://github.com/BrayanAlexsander/airflowprojeto.git
cd airflowprojeto
```

### 2. Configurar Variáveis de Ambiente (Windows)

```powershell
$env:AIRFLOW_UID = "50000"
```

### 3. Inicializar o Airflow

```bash
docker-compose up airflow-init
```

### 4. Iniciar os Serviços

```bash
docker-compose up -d
```

## 💻 Uso

### Acessar o Airflow

Abra seu navegador em: **http://localhost:8080**

- **Usuário**: `airflow`
- **Senha**: `airflow`

### Executar as DAGs

1. Ative as DAGs no Airflow UI
2. Execute manualmente ou aguarde o agendamento diário
3. Monitore a execução na interface

### Consultar o Data Warehouse

```bash
docker exec -it airflowprojeto-postgres_dw-1 psql -U dw_user -d adventureworks_dw
```
## Estrutura do Projeto

```
airflowprojeto/
├── dags/                          # DAGs do Apache Airflow
│   ├── etl_adventureworks_dw_v2.py # DAG principal ETL
│   └── kpi_calculations_dag.py     # DAG de cálculo de KPIs
├── scripts/                        # Scripts SQL
│   ├── ddl/                       # Data Definition Language
│   ├── etl/                       # Carga da amostra e qualidade
│   └── queries/                   # Queries de KPIs
├── docs/                          # Documentação
├── config/                        # Configurações
├── docker-compose.yml             # Configuração Docker
├── requirements.txt               # Dependências Python
├── README.md                      # Este arquivo
└── artigo_academico.md            # Artigo acadêmico
```

## Links Importantes

- **Repositório GitHub**: https://github.com/BrayanAlexsander/airflowprojeto.git
- **Documentação Airflow**: https://airflow.apache.org/docs/
- **Documentação PostgreSQL**: https://www.postgresql.org/docs/


## Autor (Brayan Alexsander Caldeira de Oliveira)

Desenvolvido como trabalho prático acadêmico

