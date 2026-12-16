-- =====================================================================
-- 01_bulk_collect_forall.sql
-- Processar linha a linha tem custo: BULK COLLECT + FORALL
-- Oracle na Prática EP. 25
--
-- Problema: cursor FOR LOOP com UPDATE linha a linha faz uma troca de
-- contexto SQL<->PL/SQL por registro. Em volume, isso domina o tempo.
-- Solução: ler em blocos (BULK COLLECT ... LIMIT) e gravar em lote
-- (FORALL), mantendo o consumo de memória sob controle.
-- =====================================================================

-- Tabelas de exemplo ---------------------------------------------------
-- CREATE TABLE pedidos (
--   id         NUMBER PRIMARY KEY,
--   cliente_id NUMBER,
--   valor      NUMBER(12,2),
--   status     VARCHAR2(20) DEFAULT 'PENDENTE'
-- );

CREATE OR REPLACE PROCEDURE processar_pedidos_em_lote (
  p_tamanho_bloco IN PLS_INTEGER DEFAULT 1000
) AS
  TYPE t_ids IS TABLE OF pedidos.id%TYPE;
  v_ids t_ids;

  CURSOR c_pendentes IS
    SELECT id
      FROM pedidos
     WHERE status = 'PENDENTE'
     ORDER BY id;
BEGIN
  OPEN c_pendentes;
  LOOP
    -- Lê um bloco por vez: memória limitada, sem carregar a tabela toda
    FETCH c_pendentes BULK COLLECT INTO v_ids LIMIT p_tamanho_bloco;
    EXIT WHEN v_ids.COUNT = 0;

    -- Uma única ida ao SQL para o bloco inteiro
    FORALL i IN 1 .. v_ids.COUNT
      UPDATE pedidos
         SET status = 'PROCESSADO'
       WHERE id = v_ids(i);

    -- COMMIT por bloco: transação curta, retomada simples se cair
    COMMIT;
  END LOOP;
  CLOSE c_pendentes;
END processar_pedidos_em_lote;
/

-- Observações de produção ----------------------------------------------
-- * LIMIT é obrigatório em volume: BULK COLLECT sem limite pode estourar
--   a PGA. 500-5000 costuma ser um bom ponto de partida; meça.
-- * FORALL com SAVE EXCEPTIONS permite registrar as linhas que falharam
--   sem abortar o lote inteiro (ver script 03).
-- * Se a regra por linha for complexa demais para um UPDATE só, calcule
--   em coleções em memória e grave com FORALL no final.
