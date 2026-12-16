-- =====================================================================
-- Locks e deadlock: diagnóstico rápido em produção
-- "O sistema travou" quase sempre é sessão esperando lock de outra.
-- Estas consultas mostram quem bloqueia quem, há quanto tempo e o SQL.
-- =====================================================================

-- 1) Quem está bloqueando quem agora
SELECT bloqueadora.sid        AS sid_bloqueadora,
       bloqueadora.username   AS usuario_bloqueador,
       bloqueadora.machine    AS maquina_bloqueadora,
       bloqueada.sid          AS sid_bloqueada,
       bloqueada.username     AS usuario_bloqueado,
       bloqueada.seconds_in_wait AS segundos_esperando,
       bloqueada.event        AS evento_espera
  FROM v$session bloqueada
  JOIN v$session bloqueadora
    ON bloqueadora.sid = bloqueada.blocking_session
 WHERE bloqueada.blocking_session IS NOT NULL
 ORDER BY bloqueada.seconds_in_wait DESC;

-- 2) SQL que a sessão bloqueadora executou (o que ela fez e não commitou)
SELECT s.sid, s.username, q.sql_text
  FROM v$session s
  JOIN v$sql q ON q.sql_id = s.prev_sql_id
 WHERE s.sid IN (SELECT blocking_session FROM v$session
                  WHERE blocking_session IS NOT NULL);

-- 3) Objetos travados e modo do lock
SELECT o.owner, o.object_name, o.object_type,
       l.session_id, l.locked_mode
  FROM v$locked_object l
  JOIN dba_objects o ON o.object_id = l.object_id
 ORDER BY o.object_name;

-- Leitura prática:
-- * Bloqueadora "INACTIVE" há muito tempo = transação aberta esquecida
--   (tela aberta, ferramenta de consulta sem commit). É a causa nº 1.
-- * Deadlock (ORA-00060): o Oracle mata uma das sessões sozinho; o
--   arquivo de trace mostra os dois SQLs — corrija a ORDEM de acesso
--   às tabelas para ser sempre a mesma nos dois fluxos.
-- * Matar sessão é último recurso: primeiro identifique dono e impacto.
