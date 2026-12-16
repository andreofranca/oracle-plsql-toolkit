-- =====================================================================
-- 05_idempotencia.sql
-- Reprocessar sem duplicar: chave de idempotência
-- Oracle na Prática EP. 19
--
-- Integração cai, job roda duas vezes, usuário clica de novo.
-- Se a operação não for idempotente, cada retry vira duplicidade.
-- Padrão: chave única por operação + MERGE (ou INSERT com tratamento
-- de DUP_VAL_ON_INDEX) para "já feito" ser um caminho normal.
-- =====================================================================

-- CREATE TABLE pagamentos (
--   id               NUMBER GENERATED ALWAYS AS IDENTITY,
--   chave_idempotencia VARCHAR2(64) NOT NULL UNIQUE,
--   pedido_id        NUMBER NOT NULL,
--   valor            NUMBER(12,2) NOT NULL,
--   criado_em        TIMESTAMP DEFAULT SYSTIMESTAMP
-- );

CREATE OR REPLACE PROCEDURE registrar_pagamento (
  p_chave     IN VARCHAR2,   -- gerada por quem chama, estável no retry
  p_pedido_id IN NUMBER,
  p_valor     IN NUMBER,
  p_ja_existia OUT BOOLEAN
) AS
BEGIN
  INSERT INTO pagamentos (chave_idempotencia, pedido_id, valor)
  VALUES (p_chave, p_pedido_id, p_valor);

  p_ja_existia := FALSE;
  COMMIT;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    -- Retry da mesma operação: não é erro, é o desenho funcionando.
    p_ja_existia := TRUE;
    ROLLBACK;
END registrar_pagamento;
/

-- Onde isso aparece na vida real ---------------------------------------
-- * API REST que recebe o mesmo POST duas vezes (timeout + retry)
-- * Job de carga que reprocessa o arquivo do dia
-- * Webhook de pagamento entregue em duplicidade
-- A chave precisa nascer na origem e sobreviver ao retry; UUID gerado
-- a cada tentativa não é chave de idempotência, é só um número novo.
