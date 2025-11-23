/*
Aluno: Weverton Polessa Martins
Matrícula: 202413822
Eng de Software 4°P_A
Professor: Fabrício Dias
*/


CREATE DATABASE IF NOT EXISTS techmarica_producao;
USE techmarica_producao;

CREATE TABLE IF NOT EXISTS funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    area_atuacao VARCHAR(50) NOT NULL,
    ativo TINYINT(1) NOT NULL DEFAULT 1,
    data_admissao DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS maquinas (
    id_maquina INT AUTO_INCREMENT PRIMARY KEY,
    codigo_maquina VARCHAR(20) NOT NULL UNIQUE,
    descricao VARCHAR(100) NOT NULL,
    setor VARCHAR(50) NOT NULL,
    ativa TINYINT(1) NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    codigo_interno VARCHAR(20) NOT NULL UNIQUE,
    nome VARCHAR(100) NOT NULL,
    id_responsavel_tecnico INT NOT NULL,
    custo_producao DECIMAL(10,2) NOT NULL,
    data_criacao_catalogo DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (id_responsavel_tecnico) REFERENCES funcionarios(id_funcionario)
);

CREATE TABLE IF NOT EXISTS ordens_producao (
    id_ordem INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    id_maquina INT NOT NULL,
    id_funcionario_autorizou INT NOT NULL,
    data_inicio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_conclusao DATETIME NULL,
    quantidade INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'EM PRODUCAO',
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto),
    FOREIGN KEY (id_maquina) REFERENCES maquinas(id_maquina),
    FOREIGN KEY (id_funcionario_autorizou) REFERENCES funcionarios(id_funcionario),
    CONSTRAINT chk_status_ordem CHECK (status IN ('EM PRODUCAO', 'FINALIZADA', 'CANCELADA'))
);

INSERT INTO funcionarios (nome, cpf, area_atuacao, ativo, data_admissao) VALUES
('Ana Paula Ribeiro', '111.222.333-44', 'Engenharia', 1, '2022-03-10'),
('Carlos Eduardo Silva', '222.333.444-55', 'Produção', 1, '2021-08-01'),
('Mariana Souza', '333.444.555-66', 'Qualidade', 1, '2023-01-15'),
('João Pedro Alves', '444.555.666-77', 'Manutenção', 0, '2020-05-20'),
('Luciana Ferreira', '555.666.777-88', 'Engenharia', 1, '2019-11-30');

INSERT INTO maquinas (codigo_maquina, descricao, setor, ativa) VALUES
('MCH-SMT-01', 'Linha de solda SMD 1', 'Montagem', 1),
('MCH-SMT-02', 'Linha de solda SMD 2', 'Montagem', 1),
('MCH-TESTE-01', 'Bancada de testes funcionais', 'Teste', 1);

INSERT INTO produtos (codigo_interno, nome, id_responsavel_tecnico, custo_producao, data_criacao_catalogo) VALUES
('P-SEN-001', 'Sensor de Temperatura TM-100', 1, 45.90, '2022-01-10'),
('P-PLQ-002', 'Placa Controladora MK-200', 5, 120.50, '2021-11-05'),
('P-MOD-003', 'Módulo Wi-Fi SmartConnect', 1, 80.00, '2023-03-20'),
('P-MOD-004', 'Módulo de Iluminação Inteligente', 5, 95.75, '2020-07-15'),
('P-SEN-005', 'Sensor de Umidade TM-200', 3, 50.00, '2024-02-01');

INSERT INTO ordens_producao
(id_produto, id_maquina, id_funcionario_autorizou, data_inicio, data_conclusao, quantidade, status)
VALUES
(1, 1, 2, '2024-10-01 08:00:00', '2024-10-01 16:00:00', 500, 'FINALIZADA'),
(2, 1, 1, '2024-10-05 09:30:00', NULL, 300, 'EM PRODUCAO'),
(3, 2, 2, '2024-10-10 07:45:00', '2024-10-10 18:10:00', 200, 'FINALIZADA'),
(4, 3, 3, '2024-10-12 10:00:00', NULL, 150, 'EM PRODUCAO'),
(5, 2, 5, '2024-10-15 13:20:00', NULL, 400, 'EM PRODUCAO');

CREATE OR REPLACE VIEW vw_resumo_producao AS
SELECT
    o.id_ordem,
    p.nome AS produto,
    p.codigo_interno,
    m.codigo_maquina,
    m.setor AS setor_maquina,
    f.nome AS funcionario_autorizou,
    o.data_inicio,
    o.data_conclusao,
    o.quantidade,
    o.status,
    p.custo_producao,
    (p.custo_producao * o.quantidade) AS custo_total_estimado
FROM ordens_producao o
INNER JOIN produtos p ON o.id_produto = p.id_produto
INNER JOIN maquinas m ON o.id_maquina = m.id_maquina
INNER JOIN funcionarios f ON o.id_funcionario_autorizou = f.id_funcionario;

DELIMITER //

CREATE PROCEDURE sp_registrar_ordem_producao (
    IN p_id_produto INT,
    IN p_id_funcionario_autorizou INT,
    IN p_id_maquina INT,
    IN p_quantidade INT
)
BEGIN
    INSERT INTO ordens_producao
    (id_produto, id_maquina, id_funcionario_autorizou, data_inicio, quantidade, status)
    VALUES
    (p_id_produto, p_id_maquina, p_id_funcionario_autorizou, NOW(), p_quantidade, 'EM PRODUCAO');

    SELECT CONCAT('Ordem de produção criada. ID: ', LAST_INSERT_ID()) AS mensagem;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_ordem_finalizada
BEFORE UPDATE ON ordens_producao
FOR EACH ROW
BEGIN
    IF NEW.data_conclusao IS NOT NULL AND OLD.data_conclusao IS NULL THEN
        SET NEW.status = 'FINALIZADA';
    END IF;
END //

DELIMITER ;

SELECT 
    o.id_ordem,
    p.nome AS produto,
    p.codigo_interno,
    m.codigo_maquina,
    m.setor AS setor_maquina,
    f.nome AS funcionario_autorizou,
    o.data_inicio,
    o.data_conclusao,
    o.quantidade,
    o.status
FROM ordens_producao o
INNER JOIN produtos p ON o.id_produto = p.id_produto
INNER JOIN maquinas m ON o.id_maquina = m.id_maquina
INNER JOIN funcionarios f ON o.id_funcionario_autorizou = f.id_funcionario
ORDER BY o.data_inicio DESC;

SELECT id_funcionario, nome, area_atuacao, data_admissao
FROM funcionarios
WHERE ativo = 0;

SELECT 
    f.id_funcionario,
    f.nome,
    COUNT(p.id_produto) AS total_produtos
FROM funcionarios f
LEFT JOIN produtos p ON p.id_responsavel_tecnico = f.id_funcionario
GROUP BY f.id_funcionario, f.nome
ORDER BY total_produtos DESC;

SELECT 
    id_produto,
    nome,
    codigo_interno,
    custo_producao
FROM produtos
WHERE nome LIKE 'M%';

SELECT
    id_produto,
    nome,
    data_criacao_catalogo,
    TIMESTAMPDIFF(YEAR, data_criacao_catalogo, CURDATE()) AS idade_anos
FROM produtos;

SELECT
    m.id_maquina,
    m.codigo_maquina,
    m.setor,
    SUM(o.quantidade) AS total_produzido
FROM maquinas m
LEFT JOIN ordens_producao o ON m.id_maquina = o.id_maquina
GROUP BY m.id_maquina, m.codigo_maquina, m.setor;
