# ADR-0014: Persistência local de sessões de atividade, Histórico e Progresso

## Status

Accepted

## Date

2026-12-04

## Emenda — 2026-12-05

O gancho LGPD `clear()` passa a ser chamado: o `DataDeletionRepository`
o invoca na exclusão de dados da criança (e, por delegação, na exclusão
da conta) — decisão registrada no ADR-0012. A exclusão de sessões pelo
usuário deixa de ser "fora deste escopo". Nenhuma decisão arquitetural
nova; status continua `Accepted`.

## Emenda — 2026-12-06

O período selecionado no Progresso só é confirmado junto com os seus
dados: a troca carrega primeiro e o período muda no mesmo passo que as
sessões, nunca antes. Se a troca falhar com conteúdo já exibido, o
período antigo é mantido silenciosamente; se falhar sem conteúdo, o
retry retenta o período pedido. Nenhuma decisão arquitetural nova;
status continua `Accepted`.

## Emenda — atualização de Progresso e Histórico (#20/#21)

A instância de repositório da sessão autenticada coordena as gravações e a
limpeza de sessões locais da conta. Uma mutação concluída com sucesso sinaliza
os ViewModels de Progresso e Histórico abertos, que releem o repositório sem
consulta periódica. O Progresso mantém o filtro solicitado; a tela de conclusão
continua sem esperar pela gravação. A limpeza pode usar o escopo capturado da
conta, mas participa da mesma fila de gravações da sessão, sem sinal global
entre contas. Falhas de gravação não disparam a atualização.

## Context

A issue #51 pede que as sessões de atividade persistam localmente e que as
rotas `/historico` e `/progresso` deixem de ser placeholders (`PRODUCT.md`
§29, §30). Até então, `ActivitySessionViewModel.advanceStep()` criava a
`ActivitySession` só em memória e as duas rotas mostravam `PlaceholderScreen`.

A persistência local é uma restrição do MVP ([ADR-0002](0002-local-first-persistence.md));
`shared_preferences` já foi aprovada para dados locais pequenos e não sensíveis
([ADR-0005](0005-shared-preferences-for-local-flags.md),
[ADR-0006](0006-shared-preferences-for-minimal-child-profile.md),
[ADR-0007](0007-sensory-preferences-local-and-global.md)) e é o padrão usado
pela rotina ([ADR-0011](0011-single-local-routine-with-daily-completion.md)).
Não há espaço para sincronização remota (Firestore travado,
[ADR-0003](0003-supabase-deferred.md) e
[ADR-0009](0009-firebase-auth-and-firestore.md)), ranking, comparação entre
crianças ou linguagem clínica (`PRODUCT.md` §4, §43). O produto também não
diagnostica, não prescreve atividades e não transforma conclusão em resultado
clínico (`PRODUCT.md` §4, §45).

## Decision

Persistir **somente sessões concluídas** como uma lista JSON na chave
`activity_sessions` de `shared_preferences`, atrás de
`ActivitySessionRepository` e
`SharedPreferencesActivitySessionLocalDataSource`, no mesmo padrão da rotina.
O payload de cada sessão tem somente sete campos — `activityId`,
`activityTitle`, `category` (rótulo), `startedAt`, `finishedAt`,
`totalSteps`, `completedSteps` — sem serializar a `Activity` inteira e sem
identificador de criança (perfil único, H4). A lista é limitada às **100
sessões mais recentes** (FIFO na escrita), ordenadas por `finishedAt`
descendente na leitura. `clear()` existe no contrato como gancho LGPD
para a ação de exclusão pelo usuário; desde 2026-12-05 o
`DataDeletionRepository` o chama na exclusão de dados da criança (e, por
delegação, na exclusão da conta).

`ActivitySession.toJson()`/`fromJson()` são tolerantes: JSON inválido lê
como lista vazia e um registro malformado é descartado sem quebrar os demais.
A `Activity` reidratada por `fromJson()` é **parcial**: só `id`, `title` e
`category` são reais; `description`, `difficulty`, `estimatedMinutes` e
`instructions` são valores fabricados (placeholders neutros) e **não devem
ser consumidos** — nunca exibir a descrição nem usar dificuldade ou tempo
estimado para lógica. As telas usam só título, categoria e os passos/tempo
da própria sessão.

`advanceStep()` chama `save(session)` fire-and-forget com `try/catch`: a
persistência nunca altera o status da sessão nem mostra erro, para não
regredir o fluxo Execução → Resultado. Uma sessão abandonada não persiste
parcial (H1).

O Histórico agrupa as sessões por data local de `finishedAt` (`yyyy-MM-dd`),
grupos ordenados do mais recente para o mais antigo, e mostra título,
categoria, "X de Y passos" e tempo (variante A da Q2: sem
`attempts`/`correctAnswers`/`totalQuestions`, que ficam para a variante B,
só com aprovação do owner). O Progresso calcula a partir dos dados
persistidos, no recorte do filtro: atividades realizadas = número de sessões
concluídas; tempo = soma de `elapsed`; dias ativos = número de datas locais
distintas com pelo menos uma sessão concluída (contagem, nunca streak, H2).
O filtro é "Esta semana" (padrão; semana civil corrente, segunda a domingo,
data local, relógio injetado) ou "Tudo". Conquistas aparecem só como
contagem e categoria mais praticada (H3); a tela dedicada fica na issue #25.

Uma única rota `/progresso` é adaptada por perfil (Q3): a criança vê os
cards de participação; o responsável vê os mesmos cards mais a distribuição
por categoria e uma prévia de três sessões recentes com link para
`/historico`. `shellRoutes` virou função de `ShellProfile` (`_shellRoutes`),
e as rotas usam wrappers `StatefulWidget` (`_HistoryRoute`, `_ProgressRoute`)
no padrão de `_ActivitiesRoute`, para manter o ViewModel vivo entre
rebuilds de tema.

## Alternatives Considered

### Variante B — estender a entidade (§11.5)

Adicionar `attempts`, `correctAnswers` e `totalQuestions` à entidade para
exibir "tentativas e acertos" no Histórico. Adiado: exige coletar esses
dados durante a execução, fora do escopo mínimo da fundação, e só avança
com aprovação do owner. Não muda repositório, ViewModels, rotas ou testes
de estrutura.

### Banco local novo (`drift`, `hive`, `sqflite`)

Daria índices e consultas mais ricas, porém exigiria nova dependência,
esquema e migração sem necessidade para uma lista pequena com teto. O
ADR-0002 permite trocar a persistência depois sem alterar ViewModel ou View.

### Persistir sessões abandonadas parcialmente

Daria um histórico mais completo, mas misturaria sessões incompletas com
concluídas e complicaria as métricas de Progresso. Abandono não persiste;
só a conclusão grava.

## Consequences

- Nenhuma dependência nova é adicionada; testes usam
  `SharedPreferences.setMockInitialValues` e relógio/repositório falsos,
  seguindo a convenção existente.
- Histórico e Progresso mostram somente dados reais; o follow-up Q7 (Home do responsável com dados de exemplo) foi resolvido pela #53 ([ADR-0015](0015-real-home-data.md)).
- JSON inválido ou registros malformados são ignorados com segurança, sem
  quebrar o app. Falha de leitura em runtime degrada para empty/error,
  nunca crash.
- Reverter o PR restaura os placeholders; a chave `activity_sessions`
  fica inerte no dispositivo (nenhuma migração, nenhum dado remoto, nenhum
  outro código a lê).
- Filtro de período além de "Esta semana"/"Tudo" e a variante B
  continuam fora deste escopo e exigirão decisão própria.
