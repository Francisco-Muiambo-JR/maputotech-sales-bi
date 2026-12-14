CREATE TABLE item_venda (
    id_item VARCHAR(15) PRIMARY KEY,
    id_venda VARCHAR(15) NOT NULL,
    id_produto VARCHAR(10) NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario NUMERIC(12, 2) NOT NULL CHECK (preco_unitario > 0),
    custo_unitario NUMERIC(12, 2) NOT NULL CHECK (custo_unitario > 0),
    FOREIGN KEY (id_venda) REFERENCES venda(id_venda),
    FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);


CREATE TABLE pagamento (
    id_pagamento VARCHAR(15) PRIMARY KEY,
    id_venda VARCHAR(15) NOT NULL,
    metodo_pagamento VARCHAR(50) NOT NULL,
    valor NUMERIC(12, 2) NOT NULL CHECK (valor > 0)
);

