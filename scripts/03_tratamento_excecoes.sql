-- =====================================================================
-- 03_tratamento_excecoes.sql
-- Exceção tratada não é erro resolvido
-- Oracle na Prática EP. 22
--
-- WHEN OTHERS THEN NULL é o jeito mais rápido de perder dinheiro em
-- silêncio. Padrão que uso: exceções nomeadas para o esperado, log
-- estruturado para o inesperado e RAISE quando quem chamou precisa saber.
-- =====================================================================

-- Tabela de log (transação autônoma para o log sobreviver ao rollback)
-- CREATE TABLE log_erros (
--   id         NUMBER GENERATED ALWAYS AS IDENTITY,
--   rotina     VARCHAR2(100),
--   codigo     NUMBER,
--   mensagem   VARCHAR2(4000),
--   criado_em  TIMESTAMP DEFAULT SYSTIMESTAMP
-- );

CREATE OR REPLACE PROCEDURE registrar_erro (
  p_rotina   IN VARCHAR2,
  p_codigo   IN NUMBER,
  p_mensagem IN VARCHAR2
) AS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO log_erros (rotina, codigo, mensagem)
  VALUES (p_rotina, p_codigo, SUBSTR(p_mensagem, 1, 4000));
  COMMIT;
END registrar_erro;
/

CREATE OR REPLACE PROCEDURE baixar_pedido (p_pedido_id IN NUMBER) AS
  e_pedido_inexistente EXCEPTION;
  v_status pedidos.status%TYPE;
BEGIN
  SELECT status INTO v_status
    FROM pedidos
   WHERE id = p_pedido_id
     FOR UPDATE;

  IF v_status <> 'PENDENTE' THEN
    RAISE e_pedido_inexistente;  -- regra de negócio, não erro técnico
  END IF;

  UPDATE pedidos SET status = 'BAIXADO' WHERE id = p_pedido_id;
  COMMIT;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    registrar_erro('baixar_pedido', SQLCODE,
                   'Pedido ' || p_pedido_id || ' não encontrado');
    RAISE_APPLICATION_ERROR(-20001, 'Pedido não encontrado.');
  WHEN e_pedido_inexistente THEN
    RAISE_APPLICATION_ERROR(-20002, 'Pedido não está pendente.');
  WHEN OTHERS THEN
    -- Registra E propaga: quem chamou decide; nada some em silêncio.
    registrar_erro('baixar_pedido', SQLCODE, SQLERRM);
    RAISE;
END baixar_pedido;
/
