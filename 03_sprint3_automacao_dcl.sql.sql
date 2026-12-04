/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Yohane Crepaldi Moreno]
   TURMA: [2 EM] | DATA: [09/12/2026]
   ARQUIVO: [03_sprint3_automacao_dcl.sql]
   ===================================================================== */
   
    USE db_techmart;
    
    -- 1 --
    
 DELIMITER //

CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5, 2)
)
BEGIN
    DECLARE v_quantidade_afetada INT DEFAULT 0;

    IF p_percentual_desconto <= 0 OR p_percentual_desconto > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    END IF;

    UPDATE produtos
    SET preco = preco - (preco * (p_percentual_desconto / 100))
    WHERE id_categoria = p_id_categoria;

    SET v_quantidade_afetada = ROW_COUNT();

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
    VALUES (
        'DESCONTO CATEGORIA',
        CONCAT('Desconto de ', p_percentual_desconto, '% aplicado na categoria ', p_id_categoria, '. Produtos remarcados: ', v_quantidade_afetada),
        USER()
    );

    SELECT CONCAT('Sucesso! Desconto de ', p_percentual_desconto, '% aplicado em ', v_quantidade_afetada, ' produto(s).') AS Mensagem;

END //

DELIMITER ;

-- 2 ok --

 DELIMITER //
    
    CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
    RETURNS VARCHAR(50)
    READS SQL DATA 
    BEGIN 
		DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
        DECLARE v_categoria VARCHAR(50);
        
        SELECT COALESCE(SUM(valor_total), 0.00) INTO v_total_gasto
        FROM pedidos 
        WHERE id_cliente = p_id_cliente;
        
        IF v_total_gasto > 10000.00 	THEN
        SET v_categoria = 'DIAMANTE';
        ELSEIF v_total_gasto >= 2000.00  THEN 
        SET v_categoria = 'OURO';
        ELSEIF v_valor_gasto >= 1.0 THEN
        SET v_categoria = 'PRATA';
         ELSE
          SET v_categoria = 'PROSPECT (SEM COMPRAS)';
        END IF;
        
        RETURN v_categoria;
        END //
        DELIMITER ;

	-- 3.2 - 1 ok --
    
     DELIMITER //

CREATE TRIGGER trg_bi_validar_estoque_e_preco
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_oficial DECIMAL(10,2);

    SELECT estoque, preco INTO v_estoque_atual, v_preco_oficial
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    IF NEW.qntd_comprada > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: Quantidade solicitada excede o estoque disponível do produto.';
    END IF;

    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_oficial;
    END IF;
END //

DELIMITER ;
    
    -- 3.2 - 2 ok --
    
   DELIMITER //

CREATE TRIGGER trg_ai_baixa_estoque_venda
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    
    UPDATE produtos
    SET estoque = estoque - NEW.qntd_comprada
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = COALESCE(valor_total, 0) + (NEW.qntd_comprada * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
    VALUES (
        'BAIXA ESTOQUE',
        CONCAT('Baixa de estoque - Pedido ID: ', NEW.id_pedido, ', Produto ID: ', NEW.id_produto, ', Qntd: ', NEW.qntd_comprada),
        USER()
    );
END //

DELIMITER ;

    SELECT * FROM log_auditoria_operacoes;
    
    -- 3.3 - 3 ok --
    
    DELIMITER //

DROP TRIGGER IF EXISTS trg_ad_estornar_estoque_item;
CREATE TRIGGER trg_ad_estornar_estoque_item
AFTER DELETE ON itens_pedido            
FOR EACH ROW
BEGIN
   
    UPDATE produtos
    SET estoque = estoque + OLD.qntd_comprada
    WHERE id_produto = OLD.id_produto;
    
     UPDATE pedidos
    SET valor_total = valor_total - (OLD.qntd_comprada * OLD.preco_unitario)
    WHERE id_pedido = OLD.id_pedido;

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
    VALUES (
        'ESTORNO',
        CONCAT('Item estornado - Pedido ID: ', OLD.id_pedido, ', Produto ID: ', OLD.id_produto, ', Qntd: ', OLD.qntd_comprada),
        USER()
    );
END //
 
DELIMITER ;

	-- 3.3 - 1 --
    
	CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
	GRANT ALL PRIVILEGES ON *.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;
	FLUSH PRIVILEGES;
    
    -- 3.3 - 2 --
    
    CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
	GRANT ALL PRIVILEGES ON *.* TO 'gerente_comercial'@'localhost' WITH GRANT OPTION;
	FLUSH PRIVILEGES;
    
    -- 3.3 - 3 --
    
     CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
	GRANT ALL PRIVILEGES ON *.* TO 'operador_pdv'@'localhost' WITH GRANT OPTION;
    REVOKE UPDATE ON db_techmart.* FROM 'gerente_comercial'@'localhost';
	GRANT UPDATE ON db_techmart.pedidos TO 'gerente_comercial'@'localhost';
	FLUSH PRIVILEGES;
