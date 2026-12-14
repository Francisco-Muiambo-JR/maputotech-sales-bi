SELECT
    COUNT(DISTINCT v.id_venda) AS total_vendas,

    SUM(iv.quantidade) AS total_quantidade,

    SUM(iv.preco_unitario * iv.quantidade) AS receita_total,

    SUM(iv.custo_unitario * iv.quantidade) AS custo_total,

    ROUND(
    SUM(iv.quantidade * (iv.preco_unitario - iv.custo_unitario))
    /
    NULLIF(SUM(iv.preco_unitario * iv.quantidade), 0)
    * 100,
    2
    ) AS margem_bruta_percentual,

    ROUND(
    SUM(iv.preco_unitario * iv.quantidade)
    /
    NULLIF(COUNT(DISTINCT v.id_venda), 0),
    2
    ) AS ticket_medio

FROM venda v
INNER JOIN item_venda iv
    ON v.id_venda = iv.id_venda

WHERE v.estado = 'concluida'
AND v.data_venda >= '2025-01-01'
AND v.data_venda < '2026-01-01';


-- MISSAO 001: INDICADORES FINANCEIROS GLOBAIS

WITH indicadores AS (
    SELECT
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(iv.quantidade) AS total_quantidade,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_total

    FROM venda v
    INNER JOIN item_venda iv
        ON v.id_venda = iv.id_venda

    WHERE v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
)

SELECT
    total_vendas,
    total_quantidade,
    receita_total,
    custo_total,

    receita_total - custo_total AS lucro_bruto,

    ROUND(
        (receita_total - custo_total)
        / NULLIF(receita_total, 0) * 100,
        2
    ) AS margem_bruta_percentual,

    ROUND(
        receita_total / NULLIF(total_vendas, 0),
        2
    ) AS ticket_medio,

    ROUND(
        total_quantidade::numeric
        / NULLIF(total_vendas, 0),
        2
    ) AS quantidade_media_por_venda

FROM indicadores;

-- MISSAO 002: DESEMPENHO POR LOJA

WITH indicadores_loja AS (
    SELECT
        l.id_loja,
        l.nome_loja,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(iv.quantidade) AS total_quantidade,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_total

    FROM loja l
    INNER JOIN venda v
        ON l.id_loja = v.id_loja
    INNER JOIN item_venda iv
        ON v.id_venda = iv.id_venda

    WHERE v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'

    GROUP BY l.id_loja, l.nome_loja
)

SELECT
    id_loja,
    nome_loja,
    total_vendas,
    total_quantidade,
    receita_total,
    custo_total,

    receita_total - custo_total AS lucro_bruto,

    ROUND(
        (receita_total - custo_total)
        / NULLIF(receita_total, 0) * 100,
        2
    ) AS margem_bruta_percentual,

    ROUND(
        receita_total / NULLIF(total_vendas, 0),
        2
    ) AS ticket_medio,

    ROUND(
        total_quantidade::numeric
        / NULLIF(total_vendas, 0),
        2
    ) AS quantidade_media_por_venda,

    ROUND(
        receita_total
        / NULLIF(SUM(receita_total) OVER (), 0) * 100,
        2
    ) AS contribuicao_receita_percentual

FROM indicadores_loja
ORDER BY receita_total DESC;


-- MISSAO 003: EVOLUCAO MENSAL DAS RECEITAS

WITH receita_mensal AS (
    SELECT
        DATE_TRUNC('month', v.data_venda)::date AS mes,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(iv.quantidade) AS total_quantidade,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_total

    FROM venda v
    INNER JOIN item_venda iv
        ON v.id_venda = iv.id_venda

    WHERE v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'

    GROUP BY DATE_TRUNC('month', v.data_venda)
),
evolucao_mensal AS (
    SELECT
        mes,
        total_vendas,
        total_quantidade,
        receita_total,
        custo_total,

        LAG(receita_total) OVER (
            ORDER BY mes
        ) AS receita_anterior,

        SUM(receita_total) OVER (
            ORDER BY mes
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS receita_acumulada

    FROM receita_mensal
)

SELECT
    mes,
    total_vendas,
    total_quantidade,
    receita_total,
    custo_total,

    receita_total - custo_total AS lucro_bruto,

    receita_anterior,

    ROUND(
        (receita_total - receita_anterior)
        / NULLIF(receita_anterior, 0) * 100,
        2
    ) AS crescimento_percentual,

    receita_acumulada

FROM evolucao_mensal
ORDER BY mes ASC;

-- MISSAO 004: TOP 10 PRODUTOS MAIS RENTAVEIS

SELECT 
    p.id_produto,
    p.nome_produto,
    p.categoria,
    v.id_venda,
    iv.quantidade,
    iv.preco_unitario,
    iv.custo_unitario
FROM
    produto p
    INNER JOIN item_venda iv ON p.id_produto = iv.id_produto
    INNER JOIN venda v ON iv.id_venda = v.id_venda
WHERE
    v.estado = 'concluida'
    AND v.data_venda >= '2025-01-01'
    AND v.data_venda < '2026-01-01'
LIMIT 10;


-- CHECKPOINT 100-B: VALIDACAO DOS RELACIONAMENTOS
SELECT 
    COUNT(*) AS total_registros,
    COUNT(DISTINCT V.id_venda) AS total_vendas_distintas,
    COUNT(DISTINCT P.id_produto) AS total_produtos_distintos,
    SUM(iv.quantidade) AS total_quantidade_vendida,
    SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
    SUM(iv.custo_unitario * iv.quantidade) AS custo_total,
    SUM(iv.quantidade * (iv.preco_unitario - iv.custo_unitario)) AS lucro_bruto
FROM
    produto p
    INNER JOIN item_venda iv ON p.id_produto = iv.id_produto
    INNER JOIN venda v ON iv.id_venda = v.id_venda
WHERE
    v.estado = 'concluida'
    AND v.data_venda >= '2025-01-01'
    AND v.data_venda < '2026-01-01';

-- CHECKPOINT 100-C: AGREGACAO DOS INDICADORES POR PRODUTO
WITH indicadores_produto AS (
    SELECT 
        p.id_produto,
        p.nome_produto,
        p.categoria,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(iv.quantidade) AS total_quantidade,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_total
    FROM
        produto p
        INNER JOIN item_venda iv ON p.id_produto = iv.id_produto
        INNER JOIN venda v ON iv.id_venda = v.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        p.id_produto, p.nome_produto, p.categoria
)

SELECT 
    id_produto,
    nome_produto,
    categoria,
    total_vendas,
    total_quantidade,
    receita_total,
    custo_total
    
FROM indicadores_produto
ORDER BY receita_total DESC;

-- CHECKPOINT 100-D: RENTABILIDADE E RANKING DOS PRODUTOS
WITH indicadores_produto AS (
    SELECT 
        p.id_produto,
        p.nome_produto,
        p.categoria,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(iv.quantidade) AS total_quantidade,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_total
    FROM
        produto p
        INNER JOIN item_venda iv ON p.id_produto = iv.id_produto
        INNER JOIN venda v ON iv.id_venda = v.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        p.id_produto, p.nome_produto, p.categoria
),
rentabilidade_produto AS (
    SELECT 
        id_produto,
        nome_produto,
        categoria,
        total_vendas,
        total_quantidade,
        receita_total,
        custo_total,
        receita_total - custo_total AS lucro_bruto,
        ROUND(
            (receita_total - custo_total)
            / NULLIF(receita_total, 0) * 100,
            2
        ) AS margem_bruta_percentual
    FROM indicadores_produto
)
SELECT 
    id_produto,
    nome_produto,
    categoria,
    total_vendas,
    total_quantidade,
    receita_total,
    custo_total,
    lucro_bruto,
    margem_bruta_percentual,
    RANK() OVER (
        ORDER BY lucro_bruto  DESC
    ) AS ranking_rentabilidade
FROM rentabilidade_produto
ORDER BY lucro_bruto  DESC;

-- CHECKPOINT 100-E: CONTRIBUICAO PARA O LUCRO GLOBAL
WITH indicadores_produto AS (
    SELECT 
        p.id_produto,
        p.nome_produto,
        p.categoria,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(iv.quantidade) AS total_quantidade,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_total
    FROM
        produto p
        INNER JOIN item_venda iv ON p.id_produto = iv.id_produto
        INNER JOIN venda v ON iv.id_venda = v.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        p.id_produto, p.nome_produto, p.categoria
),
rentabilidade_produto AS (
    SELECT 
        id_produto,
        nome_produto,
        categoria,
        total_vendas,
        total_quantidade,
        receita_total,
        custo_total,
        receita_total - custo_total AS lucro_bruto,
        ROUND(
            (receita_total - custo_total)
            / NULLIF(receita_total, 0) * 100,
            2
        ) AS margem_bruta_percentual
    FROM indicadores_produto
)
SELECT 
    id_produto,
    nome_produto,
    categoria,
    total_vendas,
    total_quantidade,
    receita_total,
    custo_total,
    lucro_bruto,
    margem_bruta_percentual,
    RANK() OVER (
        ORDER BY lucro_bruto  DESC
    ) AS ranking_rentabilidade,
    ROUND(
        lucro_bruto
        / NULLIF(SUM(lucro_bruto) OVER (), 0) * 100,
        2
    ) AS contribuicao_lucro_percentual
FROM rentabilidade_produto
ORDER BY lucro_bruto  DESC
LIMIT 10;


-- MISSAO 005: DESEMPENHO POR CATEGORIA DE PRODUTOS
-- CHECKPOINT 113-A: AGREGACAO POR CATEGORIA
WITH indicadores_categoria AS (
    SELECT 
        p.categoria,
        COUNT(DISTINCT p.id_produto) AS total_produtos,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(iv.quantidade) AS total_quantidade,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_total,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_total
    FROM
        produto p
        INNER JOIN item_venda iv ON p.id_produto = iv.id_produto
        INNER JOIN venda v ON iv.id_venda = v.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        p.categoria
),
rentabilidade_categoria AS (
    SELECT 
        categoria,
        total_produtos,
        total_vendas,
        total_quantidade,
        receita_total,
        custo_total,
        receita_total - custo_total AS lucro_bruto
    FROM indicadores_categoria
)
SELECT 
    categoria,
    total_produtos,
    total_vendas,
    total_quantidade,
    receita_total,
    custo_total,
    lucro_bruto,
    ROUND(
        (receita_total - custo_total)
        / NULLIF(receita_total, 0) * 100,
        2
    ) AS margem_bruta_percentual,
    ROUND(
        receita_total / NULLIF(SUM(receita_total) OVER (), 0) * 100,
        2
    ) AS contribuicao_receita_percentual,
    ROUND(
        lucro_bruto
        / NULLIF(SUM(lucro_bruto) OVER (), 0) * 100,
        2
    ) AS contribuicao_lucro_percentual,
    RANK() OVER (
        ORDER BY lucro_bruto DESC
    ) AS ranking_categoria
FROM rentabilidade_categoria
ORDER BY receita_total DESC;


-- MISSAO 006: ANALISE DOS METODOS DE PAGAMENTO
-- CHECKPOINT 116-A: AGREGACAO POR METODO
WITH indicadores_pagamento AS (
    SELECT 
        p.metodo AS metodo,
        COUNT(p.id_pagamento) AS total_pagamentos,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(p.valor) AS valor_total_pago
    FROM
        venda v
        INNER JOIN pagamento p ON v.id_venda = p.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        p.metodo
)
SELECT 
    metodo,
    total_pagamentos,
    total_vendas,
    valor_total_pago
FROM indicadores_pagamento
ORDER BY valor_total_pago DESC;

-- CHECKPOINT 116-B: INDICADORES FINANCEIROS E RANKING
WITH indicadores_pagamento AS (
    SELECT 
        p.metodo AS metodo,
        COUNT(p.id_pagamento) AS total_pagamentos,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        SUM(p.valor) AS valor_total_pago
    FROM
        venda v
        INNER JOIN pagamento p ON v.id_venda = p.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        p.metodo
)
SELECT 
    metodo,
    total_pagamentos,
    total_vendas,
    valor_total_pago,
    ROUND(
        valor_total_pago / NULLIF(total_pagamentos, 0), 2
    ) AS valor_medio_pagamento,
    ROUND(
        total_pagamentos / NULLIF(SUM(total_pagamentos) OVER (), 0) * 100, 2
    ) AS contribuicao_pagamentos_percentual,
    ROUND(
        valor_total_pago / NULLIF(SUM(valor_total_pago) OVER (), 0) * 100, 2
    ) AS contribuicao_valor_percentual,
    RANK() OVER (
        ORDER BY valor_total_pago DESC
    ) AS ranking_metodo

FROM indicadores_pagamento
ORDER BY valor_total_pago DESC;

-- CHECKPOINT 116-C: DEMONSTRACAO DO PROBLEMA FAN-OUT
-- CONSULTA DE DIAGNOSTICO - NAO UTILIZAR EM RELATORIOS
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT v.id_venda) AS total_vendas,
    COUNT(DISTINCT iv.id_item) AS total_itens,
    COUNT(DISTINCT p.id_pagamento) AS total_pagamentos,
    SUM(iv.preco_unitario * iv.quantidade) AS receita_calculada,
    SUM(p.valor) AS montante_calculado
FROM
    venda v
    INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    INNER JOIN pagamento p ON v.id_venda = p.id_venda
WHERE 
    v.estado = 'concluida'
    AND v.data_venda >= '2025-01-01'
    AND v.data_venda < '2026-01-01';


-- CHECKPOINT 116-C: RESOLUCAO DO PROBLEMA FAN-OUT
-- AGREGACAO INDEPENDENTE ANTES DOS RELACIONAMENTOS
WITH receita_por_venda AS (
    SELECT
        v.id_venda,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_calculada
    FROM
        venda v
        INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
),
pagamentos_por_venda AS (
    SELECT
        v.id_venda,
        COUNT(p.id_pagamento) AS total_pagamentos,
        SUM(p.valor) AS valor_total_pago
    FROM
        venda v
        INNER JOIN pagamento p ON v.id_venda = p.id_venda
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
),
reconciliacao AS (
    SELECT
        v.id_venda,
        COALESCE(rv.receita_calculada, 0) AS receita_calculada,
        COALESCE(ppv.total_pagamentos, 0) AS total_pagamentos,
        COALESCE(ppv.valor_total_pago, 0) AS valor_total_pago
    FROM
        venda v
        LEFT JOIN receita_por_venda rv ON v.id_venda = rv.id_venda
        LEFT JOIN pagamentos_por_venda ppv ON v.id_venda = ppv.id_venda
        
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
)

SELECT 
    COUNT(DISTINCT id_venda) AS total_vendas,
    SUM(receita_calculada) AS receita_total,
    SUM(valor_total_pago) AS montante_total_pago,
    SUM(valor_total_pago) - SUM(receita_calculada) AS diferenca_financeira
FROM reconciliacao;


-- MISSAO 007: ANALISE DE CANCELAMENTOS
-- CHECKPOINT 122-A: INDICADORES GLOBAIS
WITH indicadores_cancelamento AS (
    SELECT 
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        COUNT(*) FILTER (
            WHERE v.estado = 'concluida'
        ) AS total_vendas_concluidas,
        COUNT(*) FILTER (
            WHERE v.estado = 'cancelada'
        ) AS total_cancelamentos,
        ROUND(
            COUNT(*) FILTER (
                WHERE v.estado = 'concluida'
            )::numeric
            / NULLIF(COUNT(DISTINCT v.id_venda), 0) * 100,
            2
        ) AS percentual_concluidas,
        ROUND(
            COUNT(*) FILTER (
                WHERE v.estado = 'cancelada'
            )::numeric
            / NULLIF(COUNT(DISTINCT v.id_venda), 0) * 100,
            2
        ) AS percentual_canceladas

    FROM
        venda v
    WHERE 
        v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
)
SELECT 
    total_vendas,
    total_vendas_concluidas,
    total_cancelamentos,
    percentual_concluidas,
    percentual_canceladas
FROM indicadores_cancelamento;

-- CHECKPOINT 122-B: IMPACTO FINANCEIRO DOS CANCELAMENTOS
WITH indicadores_cancelamento AS (
    SELECT 
        COUNT(DISTINCT v.id_venda) AS total_cancelamentos,
        COUNT(DISTINCT iv.id_item) AS total_itens_cancelados,
        SUM(iv.quantidade) AS total_quantidade_cancelada,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_potencial,
        SUM(iv.preco_unitario * iv.quantidade) - SUM(iv.custo_unitario * iv.quantidade) AS lucro_bruto_potencial,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_potencial
        
    FROM
        venda v
        INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    WHERE 
        v.estado = 'cancelada'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
)
SELECT 
    total_cancelamentos,
    total_itens_cancelados,
    total_quantidade_cancelada,
    receita_potencial,
    custo_potencial,
    lucro_bruto_potencial,
    ROUND(
        receita_potencial / NULLIF(total_cancelamentos, 0), 
        2
    ) AS ticket_medio_cancelado
FROM indicadores_cancelamento;

-- CHECKPOINT 122-C: ANALISE DE CANCELAMENTOS POR LOJA
WITH indicadores_por_loja AS (
    SELECT 
        l.id_loja,
        l.nome_loja,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        COUNT(DISTINCT v.id_venda) FILTER 
            (WHERE v.estado = 'concluida') AS total_concluidas,
        COUNT(DISTINCT v.id_venda) FILTER 
            (WHERE v.estado = 'cancelada') AS total_cancelamentos
        
    FROM
        loja l
        INNER JOIN venda v ON l.id_loja = v.id_loja
    WHERE 
        v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        l.id_loja, l.nome_loja
),
impacto_por_loja AS (
    SELECT 
        l.id_loja,
        l.nome_loja,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_potencial,
        SUM(iv.preco_unitario * iv.quantidade) - SUM(iv.custo_unitario * iv.quantidade) AS lucro_bruto_potencial,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_potencial
        
    FROM
        loja l
        INNER JOIN venda v ON l.id_loja = v.id_loja
        INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    WHERE 
        v.estado = 'cancelada'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        l.id_loja, l.nome_loja
)
SELECT 
    ip.id_loja,
    ip.nome_loja,
    ip.total_vendas,
    ip.total_concluidas,
    ip.total_cancelamentos,
    COALESCE(il.receita_potencial, 0) AS receita_potencial,
    COALESCE(il.custo_potencial, 0) AS custo_potencial,
    COALESCE(il.lucro_bruto_potencial, 0) AS lucro_bruto_potencial,
    ROUND(
        COALESCE(il.receita_potencial, 0) / NULLIF(ip.total_cancelamentos, 0), 
        2
    ) AS ticket_medio_cancelado,
    ROUND(
        ip.total_cancelamentos::numeric 
        / NULLIF(ip.total_vendas, 0) * 100,
        2
    ) AS percentual_cancelamentos
FROM indicadores_por_loja ip
    LEFT JOIN impacto_por_loja il ON ip.id_loja = il.id_loja
ORDER BY percentual_cancelamentos DESC;

-- CHECKPOINT 122-D: EVOLUCAO MENSAL DOS CANCELAMENTOS
WITH cancelamentos_mensais AS (
    SELECT 
        DATE_TRUNC('month', v.data_venda)::date AS mes,
        COUNT(DISTINCT v.id_venda) AS total_vendas,
        COUNT(DISTINCT v.id_venda) FILTER 
            (WHERE v.estado = 'concluida') AS total_concluidas,
        COUNT(DISTINCT v.id_venda) FILTER 
        (WHERE v.estado = 'cancelada') AS total_cancelamentos
        
    FROM
        venda v
    WHERE 
        v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        DATE_TRUNC('month', v.data_venda)
),
impacto_por_mes AS (
    SELECT 
        DATE_TRUNC('month', v.data_venda)::date AS mes,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_potencial,
        SUM(iv.preco_unitario * iv.quantidade) - SUM(iv.custo_unitario * iv.quantidade) AS lucro_bruto_potencial,
        SUM(iv.custo_unitario * iv.quantidade) AS custo_potencial
        
    FROM
        venda v
        INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    WHERE 
        v.estado = 'cancelada'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY 
        DATE_TRUNC('month', v.data_venda)
)
SELECT 
    cm.mes,
    cm.total_vendas,
    cm.total_concluidas,
    cm.total_cancelamentos,
    COALESCE(im.receita_potencial, 0) AS receita_potencial,
    COALESCE(im.custo_potencial, 0) AS custo_potencial,
    COALESCE(im.lucro_bruto_potencial, 0) AS lucro_bruto_potencial,
    ROUND(
        COALESCE(im.receita_potencial, 0) / NULLIF(cm.total_cancelamentos, 0), 
        2
    ) AS ticket_medio_cancelado,
    ROUND(
        cm.total_cancelamentos::numeric 
        / NULLIF(cm.total_vendas, 0) * 100,
        2
    ) AS percentual_cancelamentos
    FROM cancelamentos_mensais cm
    LEFT JOIN impacto_por_mes im ON cm.mes = im.mes
ORDER BY cm.mes ASC;


-- MISSAO 008: RECONCILIACAO FINANCEIRA INDIVIDUAL
-- CHECKPOINT 127-A: RECONCILIACAO POR VENDA
WITH receita_por_venda AS (
    SELECT
        v.id_venda,
        COUNT(iv.id_item) AS total_itens,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_calculada   
    FROM
        venda v
        INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
),
pagamentos_por_venda AS (
    SELECT
        v.id_venda,
        COUNT(p.id_pagamento) AS total_pagamentos,
        SUM(p.valor) AS valor_total_pago
    FROM
        venda v
        INNER JOIN pagamento p ON v.id_venda = p.id_venda
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
)
SELECT 
    v.id_venda,
    v.data_venda,
    COALESCE(rv.total_itens, 0) AS total_itens,
    COALESCE(rv.receita_calculada, 0) AS receita_calculada,
    COALESCE(ppv.total_pagamentos, 0) AS total_pagamentos,
    COALESCE(ppv.valor_total_pago, 0) AS valor_total_pago,
    COALESCE(ppv.valor_total_pago, 0) - COALESCE(rv.receita_calculada, 0) AS diferenca_financeira
FROM
    venda v
    LEFT JOIN receita_por_venda rv ON v.id_venda = rv.id_venda
    LEFT JOIN pagamentos_por_venda ppv ON v.id_venda = ppv.id_venda
WHERE 
    v.estado = 'concluida'
    AND v.data_venda >= '2025-01-01'
    AND v.data_venda < '2026-01-01'
ORDER BY v.id_venda DESC
LIMIT 10;

-- CHECKPOINT 127-B: CLASSIFICACAO FINANCEIRA DAS VENDAS
WITH receita_por_venda AS (
    SELECT
        v.id_venda,
        COUNT(iv.id_item) AS total_itens,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_calculada   
    FROM
        venda v
        INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
),
pagamentos_por_venda AS (
    SELECT
        v.id_venda,
        COUNT(p.id_pagamento) AS total_pagamentos,
        SUM(p.valor) AS valor_total_pago
    FROM
        venda v
        INNER JOIN pagamento p ON v.id_venda = p.id_venda
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
),
reconciliacao AS (
    SELECT 
    v.id_venda,
    v.data_venda,
    COALESCE(rv.total_itens, 0) AS total_itens,
    COALESCE(rv.receita_calculada, 0) AS receita_calculada,
    COALESCE(ppv.total_pagamentos, 0) AS total_pagamentos,
    COALESCE(ppv.valor_total_pago, 0) AS valor_total_pago,
    COALESCE(ppv.valor_total_pago, 0) -
        COALESCE(rv.receita_calculada, 0) AS diferenca_financeira
    FROM
        venda v
        LEFT JOIN receita_por_venda rv ON v.id_venda = rv.id_venda
        LEFT JOIN pagamentos_por_venda ppv ON v.id_venda = ppv.id_venda
    WHERE 
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
)
SELECT
    id_venda,
    data_venda,
    total_itens,
    receita_calculada,
    total_pagamentos,
    valor_total_pago,
    diferenca_financeira,
    CASE
        WHEN total_itens = 0 THEN 'SEM_ITENS'
        WHEN total_pagamentos = 0 THEN 'SEM_PAGAMENTO'
        WHEN diferenca_financeira = 0 THEN 'RECONCILIADA'
        WHEN diferenca_financeira < 0 THEN 'PAGAMENTO_INSUFICIENTE'
        ELSE 'PAGAMENTO_EXCESSIVO'
    END AS estado_fina
FROM reconciliacao
ORDER BY id_venda DESC
LIMIT 10;

-- CHECKPOINT 127-C: INDICADORES GLOBAIS DE RECONCILIACAO

WITH receita_por_venda AS (
    SELECT
        v.id_venda,
        COUNT(iv.id_item) AS total_itens,
        SUM(iv.preco_unitario * iv.quantidade) AS receita_calculada
    FROM venda v
    INNER JOIN item_venda iv ON v.id_venda = iv.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
),
pagamentos_por_venda AS (
    SELECT
        v.id_venda,
        COUNT(p.id_pagamento) AS total_pagamentos,
        SUM(p.valor) AS valor_total_pago
    FROM venda v
    INNER JOIN pagamento p ON v.id_venda = p.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
    GROUP BY v.id_venda
),
reconciliacao AS (
    SELECT
        v.id_venda,
        v.data_venda,
        COALESCE(rv.total_itens, 0) AS total_itens,
        COALESCE(rv.receita_calculada, 0) AS receita_calculada,
        COALESCE(ppv.total_pagamentos, 0) AS total_pagamentos,
        COALESCE(ppv.valor_total_pago, 0) AS valor_total_pago,
        COALESCE(ppv.valor_total_pago, 0) -
            COALESCE(rv.receita_calculada, 0) AS diferenca_financeira
    FROM venda v
    LEFT JOIN receita_por_venda rv ON v.id_venda = rv.id_venda
    LEFT JOIN pagamentos_por_venda ppv ON v.id_venda = ppv.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
),
classificacao_financeira AS (
    SELECT
        id_venda,
        data_venda,
        total_itens,
        receita_calculada,
        total_pagamentos,
        valor_total_pago,
        diferenca_financeira,
        CASE
            WHEN total_itens = 0 THEN 'SEM_ITENS'
            WHEN total_pagamentos = 0 THEN 'SEM_PAGAMENTO'
            WHEN diferenca_financeira = 0 THEN 'RECONCILIADA'
            WHEN diferenca_financeira < 0 THEN 'PAGAMENTO_INSUFICIENTE'
            ELSE 'PAGAMENTO_EXCESSIVO'
        END AS estado_financeiro
    FROM reconciliacao
),
indicadores_reconciliacao AS (
    SELECT
        COUNT(*) AS total_vendas,

        COUNT(*) FILTER (
            WHERE estado_financeiro = 'RECONCILIADA'
        ) AS total_reconciliadas,

        COUNT(*) FILTER (
            WHERE estado_financeiro = 'SEM_ITENS'
        ) AS total_sem_itens,

        COUNT(*) FILTER (
            WHERE estado_financeiro = 'SEM_PAGAMENTO'
        ) AS total_sem_pagamento,

        COUNT(*) FILTER (
            WHERE estado_financeiro = 'PAGAMENTO_INSUFICIENTE'
        ) AS total_pagamentos_insuficientes,

        COUNT(*) FILTER (
            WHERE estado_financeiro = 'PAGAMENTO_EXCESSIVO'
        ) AS total_pagamentos_excessivos,

        COALESCE(SUM(receita_calculada), 0) AS receita_total,

        COALESCE(SUM(valor_total_pago), 0) AS montante_total_pago,

        COALESCE(
            SUM(ABS(diferenca_financeira)) FILTER (
                WHERE diferenca_financeira < 0
            ), 0
        ) AS montante_insuficiente,

        COALESCE(
            SUM(diferenca_financeira) FILTER (
                WHERE diferenca_financeira > 0
            ), 0
        ) AS montante_excessivo,

        COALESCE(
            SUM(diferenca_financeira), 0
        ) AS diferenca_financeira_global,

        COALESCE(
            SUM(ABS(diferenca_financeira)), 0
        ) AS divergencia_absoluta_total

    FROM classificacao_financeira
)
SELECT
    total_vendas,
    total_reconciliadas,
    total_sem_itens,
    total_sem_pagamento,
    total_pagamentos_insuficientes,
    total_pagamentos_excessivos,

    total_vendas - total_reconciliadas AS total_irregularidades,

    ROUND(
        total_reconciliadas::numeric /
        NULLIF(total_vendas, 0) * 100,
        2
    ) AS taxa_reconciliacao_percentual,

    receita_total,
    montante_total_pago,
    montante_insuficiente,
    montante_excessivo,
    diferenca_financeira_global,
    divergencia_absoluta_total

FROM indicadores_reconciliacao;

-- CHECKPOINT 127-D: IDENTIFICACAO DE IRREGULARIDADES

WITH receita_por_venda AS (
    SELECT
        id_venda,
        COUNT(id_item) AS total_itens,
        SUM(preco_unitario * quantidade) AS receita_calculada
    FROM item_venda
    GROUP BY id_venda
),
pagamentos_por_venda AS (
    SELECT
        id_venda,
        COUNT(id_pagamento) AS total_pagamentos,
        SUM(valor) AS valor_total_pago
    FROM pagamento
    GROUP BY id_venda
),
reconciliacao AS (
    SELECT
        v.id_venda,
        v.data_venda,
        v.id_loja,
        COALESCE(rv.total_itens, 0) AS total_itens,
        COALESCE(rv.receita_calculada, 0) AS receita_calculada,
        COALESCE(ppv.total_pagamentos, 0) AS total_pagamentos,
        COALESCE(ppv.valor_total_pago, 0) AS valor_total_pago,
        COALESCE(ppv.valor_total_pago, 0) -
            COALESCE(rv.receita_calculada, 0) AS diferenca_financeira
    FROM venda v
    LEFT JOIN receita_por_venda rv ON v.id_venda = rv.id_venda
    LEFT JOIN pagamentos_por_venda ppv ON v.id_venda = ppv.id_venda
    WHERE
        v.estado = 'concluida'
        AND v.data_venda >= '2025-01-01'
        AND v.data_venda < '2026-01-01'
),
classificacao_financeira AS (
    SELECT
        r.*,
        CASE
            WHEN total_itens = 0 THEN 'SEM_ITENS'
            WHEN total_pagamentos = 0 THEN 'SEM_PAGAMENTO'
            WHEN diferenca_financeira = 0 THEN 'RECONCILIADA'
            WHEN diferenca_financeira < 0 THEN 'PAGAMENTO_INSUFICIENTE'
            ELSE 'PAGAMENTO_EXCESSIVO'
        END AS estado_financeiro
    FROM reconciliacao r
)
SELECT
    cf.id_venda,
    cf.data_venda,
    l.nome_loja,
    cf.total_itens,
    cf.total_pagamentos,
    cf.receita_calculada,
    cf.valor_total_pago,
    cf.diferenca_financeira,
    cf.estado_financeiro
FROM classificacao_financeira cf
INNER JOIN loja l ON cf.id_loja = l.id_loja
WHERE cf.estado_financeiro <> 'RECONCILIADA'
ORDER BY
    ABS(cf.diferenca_financeira) DESC,
    cf.id_venda;