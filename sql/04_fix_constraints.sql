ALTER TABLE venda
DROP CONSTRAINT venda_estado_check;

ALTER TABLE venda
ADD CONSTRAINT venda_estado_check
CHECK (estado IN ('concluida', 'cancelada'));

ALTER TABLE venda
ALTER COLUMN estado TYPE VARCHAR(20);

ALTER TABLE produto
DROP CONSTRAINT produto_preco_referencia_mt_check;

ALTER TABLE produto
ADD CONSTRAINT produto_preco_referencia_mt_check
CHECK (preco_referencia_mt >= 0);

ALTER TABLE produto
DROP CONSTRAINT produto_custo_referencia_mt_check;

ALTER TABLE produto
ADD CONSTRAINT produto_custo_referencia_mt_check
CHECK (custo_referencia_mt >= 0);

ALTER TABLE item_venda
DROP CONSTRAINT item_venda_preco_unitario_check;

ALTER TABLE item_venda
ADD CONSTRAINT item_venda_preco_unitario_check
CHECK (preco_unitario >= 0);

ALTER TABLE item_venda
DROP CONSTRAINT item_venda_custo_unitario_check;

ALTER TABLE item_venda
ADD CONSTRAINT item_venda_custo_unitario_check
CHECK (custo_unitario >= 0);

ALTER TABLE item_venda
ALTER COLUMN id_produto TYPE VARCHAR(10);

ALTER TABLE pagamento
RENAME COLUMN metodo_pagamento TO metodo;

ALTER TABLE pagamento
ADD CONSTRAINT pagamento_id_venda_fkey
FOREIGN KEY (id_venda) REFERENCES venda(id_venda);

ALTER TABLE pagamento
DROP CONSTRAINT pagamento_valor_check;

ALTER TABLE pagamento
ADD CONSTRAINT pagamento_valor_check
CHECK (valor >= 0);