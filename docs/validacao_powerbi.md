# Medidas DAX e validações do Power BI

## Medidas das páginas comercial e financeira

As definições abaixo foram lidas no modelo Power BI aberto.

| Medida | Definição |
| --- | --- |
| `Vendas Concluídas por Produto` | Conta os identificadores distintos de venda em `item_venda` no contexto do produto e com estado `concluida`. Uma venda com vários produtos pode contar em várias linhas, pelo que o total é recalculado no seu próprio contexto. |
| `Ticket Médio Comercial` | Divide `Receita Total` por `Vendas Concluídas por Produto`, com zero como resultado alternativo. |
| `Resultado Financeiro` | Usa a etapa de `Estrutura Financeira` para apresentar receita positiva e custo negativo no gráfico em cascata. Para outras etapas devolve vazio. |
| `Receita Total` e `Custo Total` | Somam quantidade vezes preço ou custo unitário dos itens das vendas concluídas. |
| `Lucro Bruto` e `Margem Bruta KPI` | O lucro é a receita menos o custo. A margem divide o lucro pela receita. |
| `Total Recebido` | Soma os pagamentos associados às vendas concluídas. |
| `Divergência Financeira` e `Divergência absoluta` | A primeira mede recebido menos receita. A segunda soma o valor absoluto da diferença por venda concluída, evitando a compensação entre desvios positivos e negativos. |
| `Total Vendas Reconciliadas` e `Taxa Reconciliacao` | A contagem exige venda concluída com itens, pagamentos e divergência zero. A taxa divide essa contagem pelo número de vendas concluídas. |

## Testes de filtragem e reconciliação

As três páginas foram inspeccionadas no Power BI Desktop com Loja e Mês em «Tudo». Na página Análise Financeira, a vista Matola/agosto mostrava o total recebido de 6 997 950 MT e reconciliação de 100%. Ao limpar os filtros, o relatório voltou a mostrar os totais anuais.

Foram executadas quatro consultas DAX de leitura com `TREATAS` para aplicar os filtros de loja e mês no modelo. Todos os montantes da tabela estão em MT.

| Loja | Mês | Receita e recebido | Custo | Lucro bruto | Vendas concluídas | Divergência absoluta | Reconciliação |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Tudo | Tudo | 159 695 300 | 122 854 650 | 36 840 650 | 14 588 | 0 | 100% |
| Matola | Tudo | 70 522 300 | 54 163 710 | 16 358 590 | 6 540 | 0 | 100% |
| Tudo | Agosto | 16 344 440 | 12 565 780 | 3 778 660 | 1 422 | 0 | 100% |
| Matola | Agosto | 6 997 950 | 5 387 530 | 1 610 420 | 605 | 0 | 100% |

A recomputação independente a partir dos CSV confirmou os totais anuais e os montantes de receita e custo de Matola em agosto. A soma das diferenças absolutas entre os pagamentos e a receita por venda foi zero. Os totais anuais coincidem com os controlos esperados do script SQL, que serviu como referência nesta revisão.

As capturas registam o estado dos filtros na sessão de validação. Ao abrir o PBIX, verifica as selecções guardadas e repõe os filtros em «Tudo» para reproduzir as pré-visualizações.
