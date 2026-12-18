# MaputoTech Comercial — Análise de Vendas e BI

Projecto de aprendizagem de análise de vendas, com dados sintéticos de 2025 de uma empresa fictícia com lojas em Maputo e Matola.

## Objectivos e estado do projecto

O projecto analisa vendas, rentabilidade, desempenho de lojas e produtos, cancelamentos e pagamentos. O trabalho inclui diagnóstico dos dados, modelação e carga em PostgreSQL, validação em SQL e um relatório Power BI com três páginas principais.

## Relatório Power BI

As pré-visualizações mostram o ano de 2025 com os filtros **Loja** e **Mês** em «Tudo».

### Dashboard Executivo

![Dashboard Executivo da MaputoTech Comercial em 2025, com os filtros Loja e Mês em Tudo](docs/images/dashboard_executivo.png)

Visão geral de vendas, receita por loja, métodos de pagamento, cancelamentos e reconciliação.

### Desempenho Comercial

![Desempenho Comercial, com os filtros Loja e Mês em Tudo](docs/images/desempenho_comercial.png)

Evolução mensal da receita e do lucro bruto, receita por categoria, cinco produtos com maior receita e rentabilidade por produto.

### Análise Financeira

![Análise Financeira, com os filtros Loja e Mês em Tudo](docs/images/analise_financeira.png)

Evolução da rentabilidade, passagem da receita ao lucro bruto, reconciliação por loja e montantes recebidos por método.

## Resultados de 2025

Os totais financeiros referem-se às vendas concluídas e foram cruzados com os CSV e os valores de controlo da validação SQL.

| Indicador | Valor |
| --- | ---: |
| Receita | 159 695 300 MT |
| Custo | 122 854 650 MT |
| Lucro bruto | 36 840 650 MT |
| Margem bruta | 23,07% |
| Ticket médio | 10 947,03 MT |
| Vendas concluídas | 14 588 |
| Unidades vendidas | 41 987 |
| Vendas canceladas | 412 de 15 000 (2,75%) |
| Montante recebido | 159 695 300 MT |
| Taxa de reconciliação | 100% |
| Divergência absoluta | 0,00 MT |

## Tecnologias e arquitectura

- `data/raw/` — ficheiros CSV sintéticos de origem.
- `python/` — Python e pandas para diagnóstico e reconciliação, com Psycopg para o teste interactivo de ligação.
- `sql/` — esquema relacional, carga, análise e validação em PostgreSQL.
- `powerbi/` — modelo Power BI e medidas DAX. Loja e calendário filtram vendas, que filtram itens e pagamentos. Produto filtra os itens de venda.
- `docs/` — documentação do projecto e relatório de qualidade.

## Execução

1. Abre o [ficheiro PBIX](powerbi/MaputoTech_Sales_BI.pbix) no Power BI Desktop, selecciona a página pretendida e repõe Loja e Mês em «Tudo» para ver os totais de 2025.
2. Para repetir o diagnóstico, instala as dependências com `python -m pip install -r requirements.txt` num ambiente virtual e executa os scripts `01` a `03` em `python/`. O diagnóstico foi executado com Python 3.14.
3. Para recriar a base, executa os scripts SQL pela ordem numérica numa base PostgreSQL de trabalho. Usa o cliente `psql` a partir da raiz do projecto para executar `sql/05_load_data.sql`, que usa `\copy` com caminhos relativos.
4. Para actualizar o modelo Power BI a partir da tua base, ajusta a ligação PostgreSQL nas definições da origem de dados e fornece as credenciais no Power BI Desktop.

## Documentação

- [Contexto do negócio](docs/contexto_negocio.md)
- [Requisitos](docs/requisitos.md)
- [Indicadores e definições](docs/indicadores_kpi.md)
- [Modelo de dados inicial](docs/modelo_dados.md)
- [Relatório de qualidade dos dados](docs/01_data_quality_report.md)
- [Conclusões e recomendações de negócio](docs/conclusoes_recomendacoes.md)
- [Medidas DAX e validações do Power BI](docs/validacao_powerbi.md)
