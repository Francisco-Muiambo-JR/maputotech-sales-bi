\copy loja (id_loja, nome_loja, cidade) FROM 'data/raw/lojas.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy produto (id_produto, nome_produto, categoria, preco_referencia_mt, custo_referencia_mt) FROM 'data/raw/produtos.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy venda (id_venda, data_venda, id_loja, estado) FROM 'data/raw/vendas.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy item_venda (id_item, id_venda, id_produto, quantidade, preco_unitario, custo_unitario) FROM 'data/raw/itens_venda.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy pagamento (id_pagamento, id_venda, metodo, valor) FROM 'data/raw/pagamentos.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

