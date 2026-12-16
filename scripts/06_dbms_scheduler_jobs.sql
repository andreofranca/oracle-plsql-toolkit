-- =====================================================================
-- DBMS_SCHEDULER: job de manutenção com janela, log e reexecução segura
-- Padrão usado em rotinas noturnas de legado Oracle: o job chama uma
-- procedure idempotente, registra início/fim e nunca roda em duplicidade.
-- =====================================================================

-- 1) Procedure da rotina: idempotente (pode reexecutar sem duplicar efeito)
CREATE OR REPLACE PROCEDURE prc_manutencao_noturna AS
BEGIN
    -- Exemplo: expurgo de registros temporários vencidos, em lote
    LOOP
        DELETE FROM tb_temp_processamento
         WHERE dt_criacao < SYSDATE - 30
           AND ROWNUM <= 5000;
        EXIT WHEN SQL%ROWCOUNT = 0;
        COMMIT;  -- commit por lote, nunca dentro de loop linha a linha
    END LOOP;
END prc_manutencao_noturna;
/

-- 2) Job agendado: todo dia às 02:00, sem sobreposição
BEGIN
    DBMS_SCHEDULER.CREATE_JOB(
        job_name        => 'JOB_MANUTENCAO_NOTURNA',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'PRC_MANUTENCAO_NOTURNA',
        start_date      => TRUNC(SYSDATE) + 1 + 2/24,
        repeat_interval => 'FREQ=DAILY;BYHOUR=2;BYMINUTE=0',
        enabled         => TRUE,
        comments        => 'Expurgo de temporários e manutenção noturna');
END;
/

-- 3) Acompanhamento: últimas execuções e falhas
SELECT log_date, status, run_duration, additional_info
  FROM dba_scheduler_job_run_details
 WHERE job_name = 'JOB_MANUTENCAO_NOTURNA'
 ORDER BY log_date DESC
 FETCH FIRST 10 ROWS ONLY;

-- Regras práticas:
-- * Rotina de job precisa ser idempotente: se falhar no meio, reexecuta.
-- * Commit por lote controlado, com limite de linhas por transação.
-- * Nunca agendar sem consultar dba_scheduler_job_run_details depois:
--   job que falha em silêncio é pior que job que não existe.
