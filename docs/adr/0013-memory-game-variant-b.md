# ADR-0013: "Encontre os Pares" jogável com variante B

## Status

Accepted. D-01 (variante B), D-02 (`flutter_svg`) e D-03 (arte dos 6 pares) aprovados no human gate em 2026-12-05 e implementados no PR #70.

## Date

2026-12-05

## Context

A issue #52 pede a primeira atividade com interação real — "Encontre os
Pares" (memória) — sobre a interface comum de atividade (PRODUCT.md §41),
registrando tentativas e acertos na sessão (AC-02). A issue #51 havia
implementado a variante A (passos + tempo) e deixado a variante B
(`attempts`, `correctAnswers`, `totalQuestions`, PRODUCT.md §11.5) pendente
de aprovação do owner (ADR-0014). A decisão D-01 (variante B), a D-02
(`flutter_svg`) e a D-03 (6 pares + arte final) foram aprovadas no human
gate em 2026-12-05 e implementadas no PR #70.

## Decision

- Estender `ActivitySession` com `attempts`, `correctAnswers` e
  `totalQuestions` anuláveis. `toJson()` inclui cada chave só quando não
  nula; `fromJson()` tolera ausência ou tipo inválido (lê `null`, nunca
  lança por esses campos), então snapshots antigos continuam legíveis.
- `ActivitySessionViewModel` ganha o portão `isMemoryGame`
  (`activity?.id == 'pares'`): só nesse ramo `totalSteps`/`completedSteps`
  contam pares (6) e `advanceStep()` vira no-op. Não há interface abstrata
  nova para o §41 (YAGNI): o mapeamento vive no ViewModel. Um contador
  interno `_matchedPairs` separado evita o `RangeError` que
  `currentInstruction` teria ao indexar 3 instruções com 0–6 pares.
- A tabela de movimento (durações de virada e pausa por `AnimationMode`) é
  um padrão local da tela, com fonte única no ViewModel (`flipDuration` /
  `mismatchPause`).
- A tela lê `SensoryPreferencesScope` de forma tolerante
  (`dependOnInheritedWidgetOfExactType` + padrão reduzido/sem som quando o
  scope está ausente): testes e previews podem inflar `MaterialApp` sem o
  scope, e o app real sempre o fornece. Sem o scope, o modo de animação
  efetivo é `reduced` (salvo `disableAnimations`/`reduceMotion` do sistema)
  e o som fica desligado.
- As cartas são ilustrações SVG (`flutter_svg` ^2.3.0, resolvido 2.5.1 no
  Flutter 3.50.1), desenhadas para crianças com TEA: simples, concretas,
  sem rostos, no máximo 2–3 cores por figura. Em `flutter_svg` 2.5.x não
  existe mais `precachePicture`; o pré-carregamento usa
  `SvgAssetLoader(path).loadBytes(context)`, que aquece o mesmo
  `svg.cache` que `SvgPicture.asset` consulta.

## Consequences

- Outras atividades não mudam: os três campos ficam `null` e são omitidos
  do JSON; o fluxo por etapas e o resultado atuais seguem byte a byte.
- Reverter o PR restaura o fluxo por etapas; sessões com os novos campos
  seguem legíveis porque `fromJson` antigo ignora chaves desconhecidas.
- Se o owner recusar D-01, o fallback é pular só a alteração de
  `ActivitySession` e a inclusão dos campos na construção da sessão; se
  recusar D-02, a alternativa é PNG @2x/@3x isolada em `memory_card.dart`.


## Prévia do tabuleiro (#76)

A rodada abre com as cartas reveladas, sem contar tempo ou tentativas. A
criança pode observar sem limite e iniciar quando quiser, ou escolher iniciar
em três segundos. O início fecha as cartas sem trocar a ordem do baralho;
sair ou reiniciar invalida qualquer início pendente. A fase é anunciada em
texto e semântica, com a mesma preferência de movimento do jogo.
