# ADR-0011: Rotina única local com conclusão diária

## Status

Accepted

## Date

2026-11-27

## Context

As issues #18 e #19 pedem a rotina visual do dia e a criação/edição de rotina conectadas ao fluxo real: a ação "Adicionar à rotina" do detalhe da atividade (issue #14), o card da Home (issue #10) e as rotas `/rotina` e `/criar-rotina`. Até então, o detalhe usava um contrato temporário em memória e a Home mostrava um exemplo fixo (`3 de 5` / "Preparar mochila").

A persistência local é uma restrição do MVP ([ADR-0002](0002-local-first-persistence.md)); `shared_preferences` já foi aprovada para dados locais pequenos e não sensíveis ([ADR-0005](0005-shared-preferences-for-local-flags.md), [ADR-0006](0006-shared-preferences-for-minimal-child-profile.md), [ADR-0007](0007-sensory-preferences-local-and-global.md)). Não há espaço para múltiplas rotinas, áudio, notificações, sincronização remota ou novas dependências neste escopo. O produto também não diagnostica, não prescreve atividades e não transforma conclusão em resultado clínico (`PRODUCT.md` §4, §45).

## Decision

Manter **uma única rotina local**, gravada como um objeto JSON na chave `routine` de `shared_preferences`, atrás de `RoutineRepository` e `SharedPreferencesRoutineLocalDataSource`. O payload contém somente a rotina (`name`, `description` e `steps`) e o progresso do dia (`date`, `completedIds`). Cada `RoutineStep` tem `id`, `title`, `icon` (id estável resolvido na View) e `activityId?` quando originado do catálogo.

A conclusão **não** é um campo da etapa: pertence a `RoutineDayProgress`, identificado por data `yyyy-MM-dd`. `load()` compara essa data com o relógio injetado no repositório; se forem diferentes, devolve progresso vazio para o dia atual sem apagar a rotina. `save()` descarta ids de etapas que deixaram de existir, preservando a conclusão das etapas mantidas.

`contains()` e `addActivity()` são as operações usadas pelo detalhe da atividade. `addActivity()` não duplica uma atividade já presente; quando não há rotina salva, cria "Minha rotina" com aquela etapa. Edição, conclusão e leitura da Home usam o mesmo repositório injetado no app. Sem rotina salva, a Home continua mostrando o conteúdo de exemplo calmo.

A View continua sem conhecer a chave, a biblioteca ou regras de progresso; ViewModels expõem estado e ações, e regras puras ficam em `models/`. Nenhum campo clínico, de acerto, de pontuação, de áudio ou de notificação entra no payload.

## Alternatives Considered

### Conclusão gravada em cada etapa

Seria simples de ler, mas exigiria limpeza manual a cada dia e misturaria estado de domínio com estado de execução. Trocar de dia poderia acumular conclusões antigas e inflar o progresso.

### Múltiplas rotinas com seleção por dia

Atenderia usos futuros, mas exigiria modelos, navegação e regras de seleção fora do escopo aprovado. Uma rotina única cobre o MVP sem ambiguidade sobre qual progresso mostrar.

### Banco local novo (`drift`, `hive`, `sqflite`)

Daria índices e consultas mais ricas, porém exigiria nova dependência, esquema e migração sem necessidade para um objeto pequeno. O ADR-0002 permite trocar a persistência depois sem alterar ViewModel ou View.

### Manter `RoutineDraftRepository`

Evitaria mexer no detalhe, mas deixaria a ação sem persistência e desconectada da tela de rotina e da Home, contrariando as issues #18/#19. O contrato temporário foi removido.

## Consequences

- Nenhuma dependência nova é adicionada; testes usam `SharedPreferences.setMockInitialValues` e relógio/repositório falsos, seguindo a convenção existente.
- O reset diário acontece na leitura: não é necessária tarefa de limpeza nem migration remotamente.
- Editar a rotina pode remover conclusões de etapas excluídas; etapas mantidas preservam a conclusão do dia.
- JSON inválido ou ids desconhecidos são ignorados com segurança, sem quebrar o app.
- O card da Home passa a refletir dados reais quando existir rotina salva; o exemplo permanece apenas como fallback.
- Múltiplas rotinas, sincronização remota, notificações e áudio continuam fora do MVP e exigirão decisão própria.
