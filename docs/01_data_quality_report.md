# Relatório de Qualidade dos Dados — MaputoTech Comercial

**Responsável:** Francisco Salomão Muiambo Júnior  
**Função simulada:** Junior Data Analyst  
**Data:** 07/12/2026  
**Estado:** Aprovado nos testes realizados

## 1. Objectivo

Avaliar a qualidade, integridade e consistência financeira dos dados da MaputoTech Comercial antes da sua integração numa base de dados PostgreSQL.

## 2. Âmbito da análise

Foram analisados cinco ficheiros CSV contendo dados sintéticos referentes ao período de 1 de Janeiro a 31 de Dezembro de 2025.

| Ficheiro | Registos |
|---|---:|
| lojas.csv | 2 |
| produtos.csv | 62 |
| vendas.csv | 15.000 |
| itens_venda.csv | 28.820 |
| pagamentos.csv | 17.227 |
| **Total** | **61.111** |

## 3. Metodologia

A avaliação foi realizada utilizando Python e Pandas, através dos seguintes scripts:

- `01_data_profiling.py`
- `02_data_quality.py`
- `03_financial_reconciliation.py`

Foram efectuadas verificações de completude, unicidade, integridade referencial, validade temporal, conformidade com as regras de negócio e consistência financeira.

## 4. Resultados da qualidade dos dados

| Verificação | Anomalias detectadas |
|---|---:|
| Valores nulos | 0 |
| Textos vazios | 0 |
| Registos duplicados | 0 |
| Chaves primárias duplicadas | 0 |
| Referências inválidas | 0 |
| Datas inválidas | 0 |
| Valores monetários negativos | 0 |
| Quantidades inválidas | 0 |
| Estados inválidos | 0 |

## 5. Reconciliação financeira

| Indicador | Resultado |
|---|---:|
| Total de vendas | 15.000 |
| Vendas concluídas | 14.588 |
| Vendas canceladas | 412 |
| Vendas concluídas reconciliadas | 14.588 |
| Pagamentos insuficientes | 0 |
| Pagamentos excessivos | 0 |
| Vendas concluídas sem pagamentos | 0 |
| Vendas canceladas com pagamentos | 0 |
| Vendas sem itens | 0 |
| Divergência financeira absoluta | 0,00 MT |
| Taxa de reconciliação das vendas concluídas | 100% |
| Taxa de cancelamento | 2,75% |

## 6. Decisões de negócio

- As vendas canceladas serão preservadas para efeitos de auditoria e análise de cancelamentos.
- As vendas canceladas serão excluídas do cálculo das receitas e dos lucros.
- Os valores históricos dos itens serão utilizados nos cálculos financeiros.
- Os itens e pagamentos serão agregados separadamente antes dos cruzamentos, evitando a duplicação de valores.
- Os ficheiros originais serão preservados sem alterações.

## 7. Limitações

Os dados utilizados são sintéticos e não representam transacções de uma empresa real.

Não existem informações explícitas sobre descontos, impostos, devoluções ou reembolsos. A reconciliação financeira baseia-se exclusivamente nos valores dos itens e pagamentos disponíveis.

Os testes realizados não garantem a exactidão dos dados perante fontes externas, nem abrangem todas as possíveis anomalias de dados.

## 8. Conclusão

Não foram identificadas anomalias nos testes estruturais e financeiros realizados.

Todas as vendas concluídas encontram-se reconciliadas e todas as vendas canceladas não possuem pagamentos associados.

Recomenda-se o avanço para a importação dos dados no PostgreSQL, seguido da verificação das contagens e da consistência dos registos importados.