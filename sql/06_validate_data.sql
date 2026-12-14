SELECT 'loja' AS tabela, COUNT(*) AS total FROM loja
UNION ALL
SELECT 'produto', COUNT(*) FROM produto
UNION ALL
SELECT 'venda', COUNT(*) FROM venda
UNION ALL
SELECT 'item_venda', COUNT(*) FROM item_venda
UNION ALL
SELECT 'pagamento', COUNT(*) FROM pagamento;


SELECT estado, COUNT(*) AS total 
FROM venda 
GROUP BY estado;


SELECT 'venda' AS tabela, MIN(data_venda) AS data_minima, MAX(data_venda) AS data_maxima
FROM venda;


SELECT 
    'item_venda' AS tabela, 
    COUNT(*) AS total, 
    SUM(quantidade) AS total_quantidade, 
    SUM(preco_unitario * quantidade) AS total_valor_venda, 
    SUM(custo_unitario * quantidade) AS total_custo
FROM item_venda;


