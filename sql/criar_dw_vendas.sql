CREATE TABLE IF NOT EXISTS dw_vendas (
    id_venda INT PRIMARY KEY,
    data_venda DATE NOT NULL,
    id_vendedor VARCHAR(10) NOT NULL,
    vendedor_nome VARCHAR(100) NOT NULL,
    equipe VARCHAR(50),
    regiao VARCHAR(50),
    meta_mensal NUMERIC(10, 2),
    id_produto VARCHAR(10) NOT NULL,
    produto_nome VARCHAR(100) NOT NULL,
    categoria VARCHAR(50),
    quantidade INT NOT NULL,
    preco_unitario NUMERIC(10, 2) NOT NULL,
    valor_total NUMERIC(12, 2) NOT NULL
);
