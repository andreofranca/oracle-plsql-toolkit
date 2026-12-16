-- =====================================================================
-- 02_commit_em_lote.sql
-- O COMMIT dentro do loop
-- Oracle na Prática EP. 23
--
-- COMMIT a cada linha: lento (log sync por registro) e, pior, deixa a
-- base num estado intermediário sem critério de retomada.
-- COMMIT nunca: transação gigante, UNDO estourando e rollback caríssimo.
-- Meio-termo de produção: COMMIT por bloco, com marcador de progresso.
-- =====================================================================

CREATE OR REPLACE PROCEDURE migrar_pedidos (
  p_tamanho_bloco IN PLS_INTEGER DEFAULT 5000
) AS
  v_processados PLS_INTEGER := 0;
BEGIN
  LOOP
    -- Atualiza só um bloco de pendentes por vez.
    -- O filtro por status é o marcador: se o job cair, rodar de novo
    -- continua de onde parou, sem duplicar o que já foi migrado.
    UPDATE pedidos
       SET status = 'MIGRADO'
     WHERE status = 'PENDENTE'
       AND ROWNUM <= p_tamanho_bloco;

    EXIT WHEN SQL%ROWCOUNT = 0;
    v_processados := v_processados + SQL%ROWCOUNT;

    COMMIT;  -- um COMMIT por bloco, não por linha
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('Total migrado: ' || v_processados);
END migrar_pedidos;
/

-- Checklist antes de colocar COMMIT em loop em produção ----------------
-- 1. Se cair no meio, consigo rodar de novo sem duplicar? (marcador)
-- 2. O bloco é grande o bastante para não pagar log sync à toa?
-- 3. O bloco é pequeno o bastante para o UNDO respirar?
-- 4. Quem lê a tabela durante a carga enxerga estado consistente?
