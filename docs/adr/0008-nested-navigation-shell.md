# ADR-0008: Shell de navegação com pilhas por aba

## Status

Accepted

## Date

2026-11-26

## Context

A issue #12 pede uma navegação inferior compartilhada para os perfis de criança e responsável, com cinco destinos (`PRODUCT.md` §8): Início, Atividades, Rotina, Progresso e Perfil. As Homes implementadas nas issues #10 e #11 haviam duplicado a barra inferior, com listas de destinos, chaves e estados de foco próprios. Manter duas cópias aumenta o risco de divergência visual e comportamental, além de repetir a lógica de retorno à Home.

O projeto usa `MaterialApp` com rotas nomeadas simples e não adotou `go_router` (`docs/ai/`, ADR-0004). A shell precisa preservar a chave `guardian-bottom-nav`, usada pelos testes existentes, e respeitar Serene Nest (`DESIGN.md`): ícone **e** texto sempre visíveis, superfície suave, contraste acessível e baixa estimulação. Não pode haver inferência clínica nem dado novo: a navegação é apenas apresentação.

## Decision

Introduzir `NinhoAppShell` em `lib/views/widgets/`, uma View sem regra de negócio que concentra a navegação inferior. A estrutura é uma `Column` com um `IndexedStack` de cinco `Navigator`s independentes e uma `NavigationBar` com `labelBehavior: alwaysShow`. Não há `Scaffold` extra: cada rota de aba continua responsável pelo próprio conteúdo.

Cada aba possui uma `GlobalKey<NavigatorState>` própria. Trocar de destino apenas altera o `selectedIndex` do `IndexedStack`, preservando a pilha da aba; tocar a aba ativa executa `popUntil((route) => route.isFirst)` nessa pilha. O botão de voltar do sistema é tratado por `PopScope`: primeiro fecha a pilha da aba ativa; quando ela não tem mais rotas, fecha a rota da shell no `Navigator` raiz. Usa-se `pop()` direto nesse último caso porque `maybePop()` seria vetado pelo próprio `PopScope` (`canPop: false`) e chamaria o callback em ciclo.

As rotas iniciais por aba são:

| Aba        | Criança           | Responsável         |
| ---------- | ----------------- | ------------------- |
| Início     | `/home`           | `/home-responsavel` |
| Atividades | `/atividades`     | `/atividades`       |
| Rotina     | `/rotina`         | `/rotina`           |
| Progresso  | `/progresso`      | `/progresso`        |
| Perfil     | `/perfil`         | `/perfil`           |

`lib/app/app.dart` injeta a mesma lista `shellRoutes` nas duas rotas da shell e mantém as rotas nomeadas do `MaterialApp`. Os destinos também ficam disponíveis no `Navigator` raiz para compatibilidade com fluxos existentes, sem deep linking. A chave padrão é `child-bottom-nav` ou `guardian-bottom-nav` conforme o perfil; `bottomNavigationKey` permite sobrescrever em testes. A chave antiga `guardian-bottom-nav` foi preservada.

`AppTheme.light()` e `AppTheme.highContrast()` passam a definir `NavigationBarThemeData` com `surfaceContainer`, `secondaryContainer` no indicador, rótulos sempre visíveis e estados de foco/sobreposição coerentes com os demais controles. Nenhuma dependência ou skill nova é necessária.

Cada `Navigator` usa `onGenerateInitialRoutes` próprio, gerando apenas a rota inicial da aba. Sem isso, `Navigator.defaultGenerateInitialRoutes` inseriria `/` como primeira rota e o toque na aba ativa revelaria uma página não encontrada em vez de manter a Home.

## Alternatives Considered

### Manter a navegação duplicada nas duas Homes

Seria a menor mudança imediata, mas deixaria duas listas de destinos, duas chaves e duas regras de retorno à Home. Qualquer ajuste de acessibilidade ou tema precisaria ser feito duas vezes.

### `go_router` com `StatefulShellRoute`

É uma opção robusta para navegação aninhada, porém introduz dependência nova e exige migrar o mapeamento atual de rotas. A issue #12 não pede deep linking nem URLs, e a shell atual resolve o caso com recursos do Flutter.

### Um único `Navigator` com `pushReplacement` entre abas

Reduziria widgets, mas descartaria o estado de cada aba ao trocar de destino. A experiência esperada é cada aba manter sua própria pilha (por exemplo, voltar de um detalhe continua na mesma aba).

### `IndexedStack` sem `Navigator`s por aba

Preservaria o widget de cada aba, mas não permitiria rotas nomeadas independentes nem `pop` local. A navegação para detalhes precisaria ser reescrita em cada tela.

## Consequences

- A lógica de navegação inferior existe em um único lugar, na View; ViewModels e Models não conhecem abas nem rotas.
- Homes deixam de renderizar `bottomNavigationBar` e de gerenciar `FocusNode`s da navegação.
- Testes das Homes passam a bombear a shell; testes novos cobrem rotas por aba, persistência de pilha, reset da aba ativa, `PopScope`, chaves e acessibilidade.
- A navegação continua sem diagnóstico, ranking ou linguagem clínica e não coleta novos dados.
- Deep linking, rotas protegidas e integração com `go_router` continuam fora de escopo e exigirão novo ADR.
- O `PopScope` fecha a shell quando a pilha da aba está vazia; em dispositivos Android isso pode encerrar a app, comportamento padrão de voltar na tela inicial.
