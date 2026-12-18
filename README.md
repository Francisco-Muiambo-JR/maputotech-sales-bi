# MaputoTech Comercial — Análise de Vendas e BI

Projecto de aprendizagem de análise de vendas, com dados sintéticos de 2025 de uma empresa fictícia com lojas em Maputo e Matola.

## Estado do projecto

Foram concluídos o diagnóstico dos dados em Python, a modelação da base de dados, a carga e validação em PostgreSQL e as consultas de análise em SQL. As consultas cobrem receitas, rentabilidade, desempenho das lojas e dos produtos, métodos de pagamento, cancelamentos e reconciliação financeira. O Dashboard Executivo já está disponível no ficheiro Power BI do projecto.

## Dashboard Executivo

![Dashboard Executivo da MaputoTech Comercial em 2025, com os filtros Loja e Mês em Tudo](docs/images/dashboard_executivo.png)

O dashboard apresenta os resultados das vendas sintéticas de 2025. Os totais financeiros abaixo referem-se às vendas concluídas e seguem os valores de controlo da [validação SQL](sql/08_final_validation.sql).

| Indicador | Valor |
| --- | ---: |
| Receita | 159 695 300 MT |
| Custo | 122 854 650 MT |
| Lucro bruto | 36 840 650 MT |
| Margem bruta | 23,07% |
| Ticket médio | 10 947,03 MT |
| Vendas concluídas | 14 588 |

Para consultar o dashboard, abre [MaputoTech_Sales_BI.pbix](powerbi/MaputoTech_Sales_BI.pbix) no Power BI Desktop e selecciona o separador **Dashboard Executivo**.

## Ficheiros

- `data/raw/` — ficheiros CSV sintéticos de origem.
- `python/` — diagnóstico de qualidade, reconciliação financeira e teste interactivo de ligação ao PostgreSQL.
- `sql/` — criação das tabelas, carga dos CSV, consultas de análise e validação.
- `powerbi/` — ficheiro do Dashboard Executivo.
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
