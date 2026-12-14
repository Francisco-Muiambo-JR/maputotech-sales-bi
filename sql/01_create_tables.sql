CREATE TABLE loja (
    id_loja VARCHAR(10) PRIMARY KEY,
    nome_loja VARCHAR(100) NOT NULL,
    cidade VARCHAR(100) NOT NULL
);


CREATE TABLE produto (
    id_produto VARCHAR(10) PRIMARY KEY,
    nome_produto VARCHAR(150) NOT NULL,
    categoria VARCHAR(100) NOT NULL,
    preco_referencia_mt NUMERIC(12, 2) NOT NULL CHECK (preco_referencia_mt > 0),
    custo_referencia_mt NUMERIC(12, 2) NOT NULL CHECK (custo_referencia_mt > 0)
);






