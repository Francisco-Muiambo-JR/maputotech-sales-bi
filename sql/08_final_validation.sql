-- MAPUTOTECH | MISSAO 009 - REVISAO TECNICA FINAL
-- Validacao de controlo de 2025. Somente leitura.
-- Esperado: todas as linhas PASSOU; 7 testes controlados PASSOU.
WITH vendas_2025 AS (
    SELECT id_venda, estado FROM venda
    WHERE data_venda >= DATE '2025-01-01' AND data_venda < DATE '2026-01-01'
), itens AS (
    SELECT id_venda, COUNT(*) AS total_itens, SUM(quantidade) AS quantidade,
           SUM(quantidade * preco_unitario) AS receita,
           SUM(quantidade * custo_unitario) AS custo
    FROM item_venda GROUP BY id_venda
), pagamentos AS (
    SELECT id_venda, COUNT(*) AS total_pagamentos, SUM(valor) AS pago
    FROM pagamento GROUP BY id_venda
), base AS (
    SELECT v.id_venda, v.estado,
           COALESCE(i.total_itens, 0) AS total_itens,
           COALESCE(i.quantidade, 0) AS quantidade,
           COALESCE(i.receita, 0) AS receita,
           COALESCE(i.custo, 0) AS custo,
           COALESCE(p.total_pagamentos, 0) AS total_pagamentos,
           COALESCE(p.pago, 0) AS pago
    FROM vendas_2025 v
    LEFT JOIN itens i ON v.id_venda = i.id_venda
    LEFT JOIN pagamentos p ON v.id_venda = p.id_venda
), totais AS (
    SELECT COUNT(*) AS vendas,
           COUNT(*) FILTER (WHERE estado = 'concluida') AS concluidas,
           COUNT(*) FILTER (WHERE estado = 'cancelada') AS canceladas,
           SUM(total_itens) FILTER (WHERE estado = 'concluida') AS itens_concluidos,
           SUM(quantidade) FILTER (WHERE estado = 'concluida') AS unidades,
           SUM(receita) FILTER (WHERE estado = 'concluida') AS receita,
           SUM(custo) FILTER (WHERE estado = 'concluida') AS custo,
           SUM(receita-custo) FILTER (WHERE estado = 'concluida') AS lucro,
           SUM(total_pagamentos) FILTER (WHERE estado = 'concluida') AS pagamentos,
           SUM(pago) FILTER (WHERE estado = 'concluida') AS pago,
           SUM(receita) FILTER (WHERE estado = 'cancelada') AS receita_cancelada,
           SUM(custo) FILTER (WHERE estado = 'cancelada') AS custo_cancelado,
           COUNT(*) FILTER (WHERE estado = 'concluida' AND
               (total_itens = 0 OR total_pagamentos = 0 OR pago <> receita)) AS irregularidades,
           SUM(ABS(pago-receita)) FILTER (WHERE estado = 'concluida') AS divergencia_absoluta,
           COUNT(*) FILTER (WHERE estado = 'cancelada' AND total_pagamentos > 0) AS canceladas_com_pagamento
    FROM base
)
SELECT c.indicador, c.esperado, c.obtido,
       CASE WHEN c.obtido = c.esperado THEN 'PASSOU' ELSE 'FALHOU' END AS resultado
FROM totais t
CROSS JOIN LATERAL (VALUES
    (1, 'Vendas registadas', 15000::numeric, t.vendas::numeric),
    (2, 'Vendas concluidas', 14588, t.concluidas),
    (3, 'Vendas canceladas', 412, t.canceladas),
    (4, 'Itens concluidos', 28042, t.itens_concluidos),
    (5, 'Unidades vendidas', 41987, t.unidades),
    (6, 'Receita', 159695300, t.receita),
    (7, 'Custo', 122854650, t.custo),
    (8, 'Lucro bruto', 36840650, t.lucro),
    (9, 'Registos de pagamento', 17227, t.pagamentos),
    (10, 'Montante pago', 159695300, t.pago),
    (11, 'Receita potencial cancelada', 4660800, t.receita_cancelada),
    (12, 'Custo potencial cancelado', 3589990, t.custo_cancelado),
    (13, 'Irregularidades', 0, t.irregularidades),
    (14, 'Divergencia absoluta', 0, t.divergencia_absoluta),
    (15, 'Canceladas com pagamento', 0, t.canceladas_com_pagamento)
) AS c(ordem, indicador, esperado, obtido)
ORDER BY c.ordem;

-- CHECKPOINT 127-D: TESTES CONTROLADOS DE CLASSIFICACAO
-- Casos ficticios: consulta somente de leitura.
WITH cenarios AS (
    SELECT *
    FROM (VALUES
        ('T001', 2, 1, 10000.00, 10000.00, 'RECONCILIADA'),
        ('T002', 2, 1, 10000.00,  8000.00, 'PAGAMENTO_INSUFICIENTE'),
        ('T003', 2, 2, 10000.00, 12000.00, 'PAGAMENTO_EXCESSIVO'),
        ('T004', 2, 0, 10000.00,     0.00, 'SEM_PAGAMENTO'),
        ('T005', 0, 0,     0.00,     0.00, 'SEM_ITENS'),
        ('T006', 0, 1,     0.00,  5000.00, 'SEM_ITENS'),
        ('T007', 2, 1, 10000.00,     0.00, 'PAGAMENTO_INSUFICIENTE')
    ) AS t (id_teste, total_itens, total_pagamentos,
            receita_calculada, valor_total_pago, estado_esperado)
),
reconciliacao AS (
    SELECT *, valor_total_pago - receita_calculada AS diferenca_financeira
    FROM cenarios
),
classificacao AS (
    SELECT *,
        CASE
            WHEN total_itens = 0 THEN 'SEM_ITENS'
            WHEN total_pagamentos = 0 THEN 'SEM_PAGAMENTO'
            WHEN diferenca_financeira = 0 THEN 'RECONCILIADA'
            WHEN diferenca_financeira < 0 THEN 'PAGAMENTO_INSUFICIENTE'
            ELSE 'PAGAMENTO_EXCESSIVO'
        END AS estado_obtido
    FROM reconciliacao
)
SELECT
    id_teste,
    receita_calculada,
    valor_total_pago,
    diferenca_financeira,
    estado_esperado,
    estado_obtido,
    CASE WHEN estado_esperado = estado_obtido THEN 'PASSOU'
         ELSE 'FALHOU' END AS resultado_teste
FROM classificacao
ORDER BY id_teste;
