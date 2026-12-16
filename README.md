# Oracle PL/SQL Toolkit

Scripts PL/SQL autorais e comentados em português, a partir de padrões que uso em produção há 18 anos com Oracle Database. Cada script é genérico (tabelas de exemplo `pedidos`, `clientes`) e pode ser adaptado — nenhum código de cliente ou empregador.

Parte da série **Oracle na Prática**, publicada no [LinkedIn](https://www.linkedin.com/in/andre-o-franca).

## Scripts

| Script | Tema | Episódio relacionado |
|---|---|---|
| [`01_bulk_collect_forall.sql`](scripts/01_bulk_collect_forall.sql) | Processamento em lote com BULK COLLECT + FORALL | EP. 25 — Processar linha a linha tem custo |
| [`02_commit_em_lote.sql`](scripts/02_commit_em_lote.sql) | COMMIT dentro do loop vs. em lote, com retomada segura | EP. 23 — O COMMIT dentro do loop |
| [`03_tratamento_excecoes.sql`](scripts/03_tratamento_excecoes.sql) | Exceções nomeadas, `SQLERRM`, log de erros sem mascarar falha | EP. 22 — Exceção tratada não é erro resolvido |
| [`04_tuning_estatisticas.sql`](scripts/04_tuning_estatisticas.sql) | Estatísticas, plano de execução e full scan evitável | EP. 14 — Estatísticas desatualizadas |
| [`05_idempotencia.sql`](scripts/05_idempotencia.sql) | Reprocessamento seguro com chave de idempotência | EP. 19 — Idempotência |
| [`06_dbms_scheduler_jobs.sql`](scripts/06_dbms_scheduler_jobs.sql) | Job noturno idempotente com DBMS_SCHEDULER e acompanhamento de falhas | — |
| [`07_locks_deadlock.sql`](scripts/07_locks_deadlock.sql) | Diagnóstico de locks: quem bloqueia quem e leitura de deadlock | — |

## Como usar

1. Rode os scripts num schema de estudo (Oracle XE / Always Free serve).
2. Cada arquivo cria suas tabelas de exemplo e traz o exemplo "antes/depois" comentado.
3. Adapte nomes de tabela/coluna ao seu contexto; a lógica é o que importa.

## Autor

André de Oliveira França — Especialista Oracle | Desenvolvedor Back-end Sênior.
[LinkedIn](https://www.linkedin.com/in/andre-o-franca)

## Arquitetura

```mermaid
flowchart LR
    E[Episódios Oracle na Prática] --> S[Scripts PL/SQL comentados]
    S --> B[(Oracle Database)]
    S --> T[Toolkit reutilizável<br/>lote · exceções · tuning<br/>idempotência · jobs · locks]
```

## O que este projeto demonstra

- PL/SQL de produção: processamento em lote, exceções com log, idempotência
- Tuning e diagnóstico: estatísticas, locks e deadlock
- Automação com DBMS_SCHEDULER e acompanhamento de falhas
