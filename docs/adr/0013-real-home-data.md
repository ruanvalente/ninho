# ADR-0013: Dados reais nas Homes (criança e responsável)

## Status

Accepted

## Date

2026-12-05

## Context

A issue #53 pede que a Home da criança e a Home do responsável deixem de
exibir conteúdo de demonstração como se fosse real (`demoHomeSummary`,
`demoGuardianHomeSummary`). As sessões concluídas já persistem localmente
([ADR-0012](0012-activity-sessions-local-persistence.md)), a rotina salva
já existe ([ADR-0011](0011-single-local-routine-with-daily-completion.md))
e o perfil da criança já é configurável; faltava derivar as duas Homes
dessas fontes. Não há espaço para sincronização remota, para dados
inventados preencherem lacunas nem para linguagem clínica (`PRODUCT.md`
§4, §37, §38).

## Decision

- `DefaultHomeRepository` e `DefaultGuardianHomeRepository` derivam o
  resumo somente dos repositórios existentes — `RoutineRepository`,
  `ActivitySessionRepository`, `ActivityRepository` e
  `ChildProfileRepository` — sem acesso direto a `SharedPreferences`
  ([ADR-0002](0002-local-first-persistence.md)) e sem tocar no contrato
  de sessões da #51.
- "Hoje" é o dia local de `finishedAt ?? startedAt`; "hoje" decide a
  conquista da criança, o resumo do dia e as atividades recentes do
  responsável. O tempo somado é sempre o `elapsed` da própria sessão;
  `description`, `difficulty` e `estimatedMinutes` da atividade
  reidratada nunca são consumidos ([ADR-0012](0012-activity-sessions-local-persistence.md)).
- Carga atômica por tela: se qualquer fonte obrigatória lançar exceção,
  o repositório propaga e o ViewModel vai para falha com retry; nenhum
  bloco é renderizado com dado parcial. Exceções: o nome da criança na
  home infantil continua best-effort, e um perfil ausente no responsável
  é ausência válida (empty com CTA), não falha.
- Uma única enum de categoria, `ActivityCategory`: `HomeCategory`,
  `GuardianActivityKind`, `HomeSuggestion` e `HomeContinueActivity`
  foram excluídos. "Para você" mostra as categorias distintas do
  catálogo, em ordem de primeira aparição; a conquista é a contagem de
  sessões de hoje (`N == 0` omite o bloco). Blocos sem fonte real são
  omitidos ("Continue de onde parou", notas, sugestão) ou viram empty
  states honestos com CTA, sem inventar conteúdo.
- `weekdayLabel`/`isSameLocalDay` (`lib/models/date_labels.dart`) e
  `elapsedLabel` (`lib/models/duration_labels.dart`) são os helpers
  puros compartilhados por Histórico, Progresso e Homes, para que
  contagens e minutos confiram entre as telas.

## Consequences

- As Homes passam a refletir exatamente o que está persistido; onde não
  há dado, a UI diz isso em vez de mostrar um exemplo.
- A prévia de recentes do Progresso (`recentSessions`, recorte da
  semana ou tudo, só título e categoria) e "Atividades recentes" da
  home do responsável (só hoje, com passos e tempo) continuam com
  contratos diferentes — divergência conhecida, a confirmar no human
  gate antes de qualquer unificação.
- Sem nova dependência, sem nova rota e sem migração: o rollback é
  reverter o PR.
