-- =====================================================================
-- ARMAZÉM DE ANIMATRONICS - Banco de treino (tema FNAF)
-- Design e Desenvolvimento de Banco de Dados I
-- SGBD: PostgreSQL
-- Pode ser executado quantas vezes quiser: ele apaga e recria tudo.
-- Tudo fica dentro do schema "fazbear", sem afetar outras tabelas suas.
-- =====================================================================

DROP SCHEMA IF EXISTS fazbear CASCADE;
CREATE SCHEMA fazbear;
SET search_path TO fazbear;

-- ---------------------------------------------------------------------
-- DDL
-- ---------------------------------------------------------------------

CREATE TABLE categoria (
    cod_categoria  SERIAL,
    nome_categoria VARCHAR(30) NOT NULL,
    CONSTRAINT pk_categoria PRIMARY KEY (cod_categoria),
    CONSTRAINT un_categoria_nome UNIQUE (nome_categoria)
);

CREATE TABLE animatronic (
    cod_animatronic SERIAL,
    nome_animatronic VARCHAR(50)  NOT NULL,
    cod_categoria    INT          NULL,
    valor_venda      NUMERIC(9,2) NOT NULL,
    data_cadastro    DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_animatronic PRIMARY KEY (cod_animatronic),
    CONSTRAINT fk_animatronic_categoria FOREIGN KEY (cod_categoria)
        REFERENCES categoria (cod_categoria),
    CONSTRAINT ck_animatronic_valor_positivo CHECK (valor_venda > 0)
);

CREATE TABLE cliente (
    cod_cliente  SERIAL,
    nome_cliente VARCHAR(60) NOT NULL,
    cidade       VARCHAR(40) NOT NULL,
    email        VARCHAR(60) NULL,
    CONSTRAINT pk_cliente PRIMARY KEY (cod_cliente),
    CONSTRAINT un_cliente_email UNIQUE (email)
);

CREATE TABLE venda (
    cod_venda       SERIAL,
    cod_cliente     INT  NOT NULL,
    cod_animatronic INT  NOT NULL,
    quantidade      INT  NOT NULL,
    data_venda      DATE NOT NULL,
    CONSTRAINT pk_venda PRIMARY KEY (cod_venda),
    CONSTRAINT fk_venda_cliente FOREIGN KEY (cod_cliente)
        REFERENCES cliente (cod_cliente),
    CONSTRAINT fk_venda_animatronic FOREIGN KEY (cod_animatronic)
        REFERENCES animatronic (cod_animatronic),
    CONSTRAINT ck_venda_quantidade_positiva CHECK (quantidade > 0)
);

-- Tabelas extras para praticar JOINs: setores e funcionários
CREATE TABLE setor (
    id   SERIAL,
    nome VARCHAR(50),
    CONSTRAINT pk_setor PRIMARY KEY (id)
);

CREATE TABLE funcionario (
    id            SERIAL,
    nome          VARCHAR(50),
    id_setor      INT NULL,
    salario       NUMERIC(9,2),
    data_admissao DATE,
    CONSTRAINT pk_funcionario PRIMARY KEY (id),
    CONSTRAINT fk_funcionario_setor FOREIGN KEY (id_setor)
        REFERENCES setor (id)
);

-- Tabela VAZIA, reservada para os exercícios de INSERT / UPDATE / DELETE
CREATE TABLE manutencao (
    cod_manutencao   SERIAL,
    cod_animatronic  INT          NOT NULL,
    descricao        VARCHAR(100) NOT NULL,
    custo            NUMERIC(9,2) NULL,
    realizada        BOOLEAN      NOT NULL DEFAULT FALSE,
    data_manutencao  DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_manutencao PRIMARY KEY (cod_manutencao),
    CONSTRAINT fk_manutencao_animatronic FOREIGN KEY (cod_animatronic)
        REFERENCES animatronic (cod_animatronic),
    CONSTRAINT ck_manutencao_custo CHECK (custo >= 0)
);

-- ---------------------------------------------------------------------
-- CARGA DE DADOS
-- ---------------------------------------------------------------------

INSERT INTO categoria (nome_categoria) VALUES
    ('Clássico'),    -- 1
    ('Withered'),    -- 2
    ('Toy'),         -- 3
    ('Sombrio');     -- 4 (nenhum animatronic cadastrado)

INSERT INTO animatronic (nome_animatronic, cod_categoria, valor_venda, data_cadastro) VALUES
    ('Freddy Fazbear',    1,  4500.00, '2025-11-03'),
    ('Bonnie',            1,  3200.00, '2025-11-03'),
    ('Chica',             1,  3000.00, '2025-12-10'),
    ('Foxy',              1,  3800.50, '2025-12-10'),
    ('Withered Freddy',   2,  1800.00, '2026-01-15'),
    ('Withered Bonnie',   2,  1500.00, '2026-01-15'),
    ('Withered Chica',    2,  1400.00, '2026-02-01'),
    ('Toy Freddy',        3,  5200.00, '2026-02-01'),
    ('Toy Bonnie',        3,  4900.00, '2026-02-20'),
    ('Toy Chica',         3,  4700.00, '2026-02-20'),
    ('Golden Freddy',  NULL, 25000.00, '2026-03-05');   -- sem categoria definida

INSERT INTO cliente (nome_cliente, cidade, email) VALUES
    ('Freddy Fazbear''s Pizza',           'Hurricane',      'contato@fazbearpizza.com'),
    ('Fredbear''s Family Diner',          'Hurricane',      'diner@fredbear.com'),
    ('Freddy Fazbear''s Mega Pizzaplex',  'Salt Lake City', 'pizzaplex@fazbear.com'),
    ('Circus Baby''s Pizza World',        'Salt Lake City', NULL),
    ('Fazbear''s Fright',                 'Phoenix',        'fright@fazbear.com'),
    ('Parque Sunset Kids',                'Phoenix',        'sunset@kids.com');   -- nunca comprou

INSERT INTO venda (cod_cliente, cod_animatronic, quantidade, data_venda) VALUES
    (1,  1,  2, '2026-01-10'),
    (1,  8,  1, '2026-02-14'),
    (2,  5,  5, '2026-02-20'),
    (2,  2,  3, '2026-03-05'),
    (3,  8,  2, '2026-03-18'),
    (3,  9,  4, '2026-04-02'),
    (4,  1,  1, '2026-04-15'),
    (4,  6, 10, '2026-05-01'),
    (5,  4,  1, '2026-05-20'),
    (1,  2,  2, '2026-06-11'),
    (2,  8,  1, '2026-07-07'),
    (3,  1,  3, '2026-08-19');
-- Nunca vendidos: Chica, Withered Chica, Toy Chica e Golden Freddy

INSERT INTO setor (nome) VALUES
    ('Segurança Noturna'), ('Manutenção'), ('Palco'), ('Oficina de Peças');
-- ids 1 a 4 (Segurança Noturna é o único setor sem funcionários)

INSERT INTO funcionario (nome, id_setor, salario, data_admissao) VALUES
    ('Mike Schmidt',      4, 3500.00, '2023-03-15'),
    ('Jeremy Fitzgerald', 3, 4200.00, '2022-08-01'),
    ('Fritz Smith',       2, 3800.00, '2024-01-10'),
    ('Phone Guy',      NULL, 3000.00, '2025-05-20'),   -- sem setor
    ('Vincent',           4, 4500.00, '2021-11-30');

-- ---------------------------------------------------------------------
-- CONFERÊNCIA (deve mostrar: 4, 11, 6, 12, 4, 5, 0)
-- ---------------------------------------------------------------------
SELECT (SELECT COUNT(*) FROM categoria)    AS categorias,
       (SELECT COUNT(*) FROM animatronic)  AS animatronics,
       (SELECT COUNT(*) FROM cliente)      AS clientes,
       (SELECT COUNT(*) FROM venda)        AS vendas,
       (SELECT COUNT(*) FROM setor)        AS setores,
       (SELECT COUNT(*) FROM funcionario)  AS funcionarios,
       (SELECT COUNT(*) FROM manutencao)   AS manutencoes;
