# MaputoTech Comercial — Análise de Vendas e BI

Projecto de aprendizagem de análise de vendas, com dados sintéticos de 2025 de uma empresa fictícia com lojas em Maputo e Matola.

## Estado do projecto

Foram concluídos o diagnóstico dos dados em Python, a modelação da base de dados, a carga e validação em PostgreSQL e as consultas de análise em SQL. As consultas cobrem receitas, rentabilidade, desempenho das lojas e dos produtos, métodos de pagamento, cancelamentos e reconciliação financeira. A etapa de Power BI está prevista.

## Ficheiros

- `data/raw/` — ficheiros CSV sintéticos de origem.
- `python/` — diagnóstico de qualidade, reconciliação financeira e teste interactivo de ligação ao PostgreSQL.
- `sql/` — criação das tabelas, carga dos CSV, consultas de análise e validação.
- `docs/` — documentação do projecto e relatório de qualidade.

## Execução

Instala as dependências com `python -m pip install -r requirements.txt`, de preferência num ambiente virtual. Os scripts de diagnóstico foram executados com Python 3.14.

Para a carga em PostgreSQL, executa os scripts SQL pela ordem numérica numa base de dados de trabalho. Executa `sql/05_load_data.sql` com o cliente `psql` a partir da raiz do projecto, pois o script usa `\copy` com caminhos relativos.

## Documentação

- [Contexto do negócio](docs/contexto_negocio.md)
- [Requisitos](docs/requisitos.md)
- [Indicadores e definições](docs/indicadores_kpi.md)
- [Modelo de dados inicial](docs/modelo_dados.md)
- [Relatório de qualidade dos dados](docs/01_data_quality_report.md)
