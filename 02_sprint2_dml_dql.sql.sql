/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Yohane Crepaldi Moreno]
   TURMA: [2 EM] | DATA: [09/12/2026]
   ARQUIVO: [02_sprint2_dml_dql.sql]
   ===================================================================== */
   
   USE db_techmart;

INSERT INTO regioes (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, ' TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', ' Recife', 3);

INSERT INTO departamentos (id_departamento, nome_departamento) VALUES
(1, ' TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, ' Logística & Suprimentos');

INSERT INTO colaboradores (id_colaborador, nome_completo, email_corporativo, cargo, salario_mensal, id_filial, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com', ' Diretor Geral', 12000.00, 10, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 1),
(6, ' Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 4),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 40, 4),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, 3);

INSERT INTO clientes (id_cliente, nome_completo, documento, tipo_pessoa, cidade) VALUES 
(101, 'Alpha Tech Solutions SA', 'CNPJ 11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', 'CPF 123.456.789-00', 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', 'CPF 234.567.890-11', 'PF', 'SRio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', 'CNPJ 44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', 'CPF 345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', 'CNPJ 77.888.999/0001-55', 'PJ', 'Recife');


INSERT INTO categorias (id_categoria, nome_categoria) VALUES 
(1, 'Computadores e Armazenamento'),
(2, 'Periféricos'),
(3, 'Redes e Conectividade'),
(4, 'Categoria Sem Produtos'); 

INSERT INTO produtos (id_produto, id_categoria, nome_comercial, preco_venda, qntd_atual_estoque) VALUES 
(1001, 1, 'Notebook Pro Workstation', 6000.00, 20),
(1002, 1, 'SSD NVMe 1TB Ultra', 500.00, 40),
(1003, 2, 'Mouse Vertical Ergonômico', 200.00, 60),
(1004, 2, 'Teclado Mecânico RGB', 400.00, 35),
(1005, 3, 'Switch Gigabit 24 Portas', 1500.00, 12),
(1006, 3, 'Roteador Wi-Fi 6 Mesh', 800.00, 25);

INSERT INTO pedidos (id_pedido, data_pedido, id_cliente, id_filial, id_colaborador, valor_total) VALUES
(5001, '2026-10-01', 101, 10, 4, 13000.00),
(5002, '2026-10-03', 102, 10, 4, 600.00),
(5003, '2026-10-05', 103, 20, 6, 3000.00),
(5004, '2026-10-10', 104, 30, 7, 1600.00),
(5005, '2026-10-12', 101, 10, 4, 1500.00),
(5006, '2026-10-15', NULL, 20, 6, 400.00);

INSERT INTO itens_pedido (id_pedido, id_produto, qntd_comprada, preco_unitario) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);

-- 1- Desempenho das Lojas --
SELECT 
    f.nome_filial AS filial,
    COUNT(p.id_pedido) AS total_pedidos,
    SUM(p.valor_total) AS faturamento_total,
    ROUND(AVG(p.valor_total), 2) AS ticket_medio
FROM filiais f
INNER JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_filial
ORDER BY faturamento_total DESC;

-- 2- Captital Parado em Estoque --

SELECT 
    c.nome_categoria AS categoria,
    COUNT(p.id_produto) AS total_produtos_diferentes,
    SUM(p.preco_venda * p.qntd_atual_estoque) AS valor_total_estoque
FROM 
    categorias c
INNER JOIN 
    produtos p ON c.id_categoria = p.id_categoria
GROUP BY 
    c.id_categoria, c.nome_categoria
HAVING 
    SUM(p.preco_venda * p.qntd_atual_estoque) > 25000.00;

-- 3- Auditoria de Vnedas Identificadas --

SELECT 
    p.id_pedido AS numero_pedido,
    p.data_pedido,
    c.nome_completo AS nome_cliente,
    c.tipo_pessoa AS pf_ou_pj,
    f.nome_filial AS filial,
    col.nome_completo AS vendedor,
    p.valor_total
FROM pedidos p
INNER JOIN clientes c ON p.id_cliente = c.id_cliente
INNER JOIN filiais f ON p.id_filial = f.id_filial
INNER JOIN colaboradores col ON p.id_colaborador = col.id_colaborador
ORDER BY p.id_pedido;

-- 4- Custo de Pessoal por Área --

SELECT 
    d.nome_departamento AS setor,
    COUNT(c.id_colaborador) AS total_funcionarios,
    COALESCE(SUM(c.salario_mensal), 0.00) AS custo_folha_salarial
FROM departamentos d
LEFT JOIN colaboradores c ON d.id_departamento = c.id_departamento
GROUP BY d.id_departamento, d.nome_departamento
ORDER BY custo_folha_salarial DESC;

-- 5- Revisão do Cátalogo de Categorias --

SELECT 
    c.nome_categoria AS categoria,
    p.nome_comercial AS produto,
    p.preco_venda
FROM produtos p
RIGHT JOIN categorias c ON p.id_categoria = c.id_categoria
ORDER BY c.nome_categoria, p.nome_comercial;

-- 6- Mapa de Liderança --

SELECT 
    c.nome_completo AS colaborador,
    c.cargo AS cargo_colaborador,
    c.salario_mensal,
    s.nome_completo AS supervisor,
    s.cargo AS cargo_supervisor
FROM colaboradores c
LEFT JOIN colaboradores s ON c.id_supervisor = s.id_colaborador
ORDER BY c.id_colaborador;

-- 7- Salários Acima do Padrão da Empresa --

SELECT 
    c.nome_completo AS colaborador,
    c.cargo,
    c.salario_mensal,
    f.nome_filial AS filial
FROM colaboradores c
INNER JOIN filiais f ON c.id_filial = f.id_filial
WHERE c.salario_mensal > (
    SELECT AVG(salario_mensal) 
    FROM colaboradores
)
ORDER BY c.salario_mensal DESC;

-- 8- Campanha de Marketing --

-- Relatório 8a --

SELECT 
    c.id_cliente AS codigo,
    c.nome_completo AS nome,
    c.cidade
FROM clientes c
WHERE EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente
)
ORDER BY c.id_cliente;

-- Relatório 8b --

SELECT 
    c.id_cliente AS codigo,
    c.nome_completo AS nome,
    c.cidade
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente
)
ORDER BY c.id_cliente;

-- 9- Mapeamento Geográfico Unificado --

SELECT 
    nome_completo AS nome,
    cidade,
    'Cliente' AS tipo
FROM clientes

UNION ALL

SELECT 
    nome_filial AS nome,
    cidade,
    'Filial' AS tipo
FROM filiais
ORDER BY cidade, tipo, nome;

-- 10- Premiação de Vendedores Destaque --

WITH VendasPorVendedor AS (
    SELECT 
        c.id_colaborador,
        c.nome_completo AS vendedor,
        SUM(p.valor_total) AS total_vendido
    FROM colaboradores c
    INNER JOIN pedidos p ON c.id_colaborador = p.id_colaborador
    GROUP BY c.id_colaborador, c.nome_completo
)
SELECT 
    id_colaborador,
    vendedor,
    total_vendido
FROM VendasPorVendedor
WHERE total_vendido > (
    SELECT AVG(total_vendido) 
    FROM VendasPorVendedor
)
ORDER BY total_vendido DESC;