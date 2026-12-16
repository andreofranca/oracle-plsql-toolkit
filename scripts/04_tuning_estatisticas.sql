-- =====================================================================
-- 04_tuning_estatisticas.sql
-- Query lenta nem sempre é query errada: estatísticas e plano
-- Oracle na Prática EP. 14
--
-- Antes de reescrever SQL, confira: o otimizador está enxergando a
-- tabela como ela é hoje? Estatística velha gera plano errado com
-- SQL certo.
-- =====================================================================

-- 1. Quando as estatísticas foram coletadas pela última vez?
SELECT table_name,
       num_rows,
       last_analyzed,
       stale_stats
  FROM user_tab_statistics
 WHERE table_name IN ('PEDIDOS', 'CLIENTES');

-- 2. Plano de execução da consulta suspeita (sem executar)
EXPLAIN PLAN FOR
SELECT p.id, p.valor, c.nome
  FROM pedidos p
  JOIN clientes c ON c.id = p.cliente_id
 WHERE p.status = 'PENDENTE'
   AND p.valor > 1000;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Sinais de alerta no plano ---------------------------------------------
-- * TABLE ACCESS FULL numa tabela grande filtrando poucas linhas:
--   falta índice ou a estatística subestima a seletividade.
-- * Estimativa de linhas (Rows) muito longe do real: estatística velha
--   ou distribuição de dados enviesada (histograma pode ajudar).
-- * Função sobre a coluna no WHERE (ex.: TRUNC(data) = ...): impede o
--   uso de índice comum; reescreva como faixa (>= início AND < fim).

-- 3. Recoletar estatísticas da tabela (janela combinada com a operação)
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname          => USER,
    tabname          => 'PEDIDOS',
    estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
    method_opt       => 'FOR ALL COLUMNS SIZE AUTO',
    cascade          => TRUE  -- inclui índices
  );
END;
/

-- Regra prática: mediu, comparou o plano antes/depois, documentou.
-- Tuning sem medição é opinião.
