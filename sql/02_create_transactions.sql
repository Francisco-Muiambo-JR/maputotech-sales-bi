CREATE TABLE venda (
    id_venda VARCHAR(15) PRIMARY KEY,
    id_loja VARCHAR(10) NOT NULL,
    data_venda DATE NOT NULL,
    estado VARCHAR(20) NOT NULL CHECK (estado IN ('concluida', 'cancelada')),
    FOREIGN KEY (id_loja) REFERENCES loja(id_loja)
);
