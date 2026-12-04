/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Yohane Crepaldi Moreno]
   TURMA: [2 EM] | DATA: [09/12/2026]
   ARQUIVO: [ 01_sprint1_ddl.sql]
   ===================================================================== */
   
DROP DATABASE IF EXISTS db_techmart;

CREATE DATABASE IF NOT EXISTS db_techmart;
USE db_techmart;

CREATE TABLE regioes (
    id_regiao INT AUTO_INCREMENT PRIMARY KEY,
    nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

 CREATE TABLE filiais (
    id_filial INT AUTO_INCREMENT PRIMARY KEY,
    nome_filial VARCHAR(100) NOT NULL UNIQUE,
    cidade VARCHAR(50),
    id_regiao INT,
    CONSTRAINT fk_filiais_regioes FOREIGN KEY (id_regiao) REFERENCES regioes(id_regiao)
);

CREATE TABLE departamentos (
	id_departamento INT AUTO_INCREMENT PRIMARY KEY, 
   nome_departamento VARCHAR(50) NOT NULL UNIQUE 
   );
   

CREATE TABLE colaboradores (
	 id_colaborador INT PRIMARY KEY,
    nome_completo VARCHAR(100) NOT NULL,
    email_corporativo VARCHAR(50) UNIQUE,
    cargo VARCHAR(50),
    salario_mensal DECIMAL(10, 2),
    id_filial INT NOT NULL,
    id_departamento INT NULL,
    id_supervisor INT NULL,
    CONSTRAINT fk_colaboradores_filiais FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    CONSTRAINT fk_colaboradores_departamento FOREIGN KEY (id_departamento) REFERENCES colaboradores(id_colaborador),
	CONSTRAINT fk_colaboradores_supervisor FOREIGN KEY (id_supervisor) REFERENCES colaboradores(id_colaborador) ON DELETE SET NULL ON UPDATE CASCADE 
);

CREATE TABLE clientes (
id_cliente INT PRIMARY KEY AUTO_INCREMENT,
nome_completo VARCHAR(100) NOT NULL,
documento VARCHAR(100) NOT NULL UNIQUE, 
tipo_pessoa ENUM('PF', 'PJ') NOT NULL,
cidade VARCHAR(50) 
);

CREATE TABLE categorias (
id_categoria INT PRIMARY KEY AUTO_INCREMENT,
nome_categoria VARCHAR(50) UNIQUE
);

CREATE TABLE produtos (
id_produto INT PRIMARY KEY,
 id_categoria INT,
nome_comercial VARCHAR(50) NOT NULL, 
preco_venda DECIMAL(10,2) NOT NULL,
qntd_atual_estoque INT NOT NULL,
 FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
 );
 
 CREATE TABLE pedidos (
 id_pedido INT PRIMARY KEY AUTO_INCREMENT, 
 data_pedido DATE,
 id_filial INT NOT NULL,
 id_colaborador INT NOT NULL,
 id_cliente INT NULL,
 valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
 CONSTRAINT fk_pedidos_filiais FOREIGN KEY (id_filial)
 REFERENCES filiais(id_filial) ON DELETE RESTRICT ON UPDATE CASCADE,
 CONSTRAINT fk_pedidos_colaboradores FOREIGN KEY (id_colaborador)
 REFERENCES colaboradores(id_colaborador) ON DELETE RESTRICT ON UPDATE CASCADE,
 CONSTRAINT fk_pedidos_clietes FOREIGN KEY (id_cliente)
 REFERENCES clientes(id_cliente) ON DELETE RESTRICT ON UPDATE CASCADE
 );
 
 CREATE TABLE itens_pedido (
    id_pedido INT,
    id_produto INT,
    qntd_comprada INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id_pedido, id_produto),
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);

 CREATE TABLE log_auditoria_operacoes (
 id_log INT PRIMARY KEY AUTO_INCREMENT,
 data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 tipo_operacao VARCHAR(20) NOT NULL,
 descricao TEXT NOT NULL,
 usuario_bd VARCHAR(100) NOT NULL
 );
 