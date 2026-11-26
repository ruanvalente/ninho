# ADR-0010: UITabBar nativo para o Liquid Glass no iOS

## Status

Accepted

## Date

2026-11-26

## Context

A issue #41 pede a navegação inferior com aparência Liquid Glass no iOS, mantendo o layout Material 3 atual no Android. A primeira implementação usou a `NavigationBar` Material envolvida por uma superfície com `BackdropFilter`. O resultado foi reprovado no device: o blur aproximado não reproduz o tab bar nativo do iOS 26.

O Flutter stable 3.50.1 não oferece um widget oficial de Liquid Glass; a proposta [flutter/flutter#170310](https://github.com/flutter/flutter/issues/170310) segue aberta, com o trabalho deslocado para `cupertino_ui` e PRs ainda pendentes. Não há como entregar a aparência esperada apenas com os widgets já disponíveis no projeto.

A shell precisa continuar com cinco destinos, ícone e texto sempre visíveis, chaves `child-bottom-nav` / `guardian-bottom-nav`, pilhas independentes por aba (ADR-0008), SafeArea, contraste WCAG 2.2 AA e baixa estimulação. Nenhuma rota, perfil, dado ou linguagem clínica muda. O owner aprovou explicitamente a inclusão de uma dependência para resolver o problema.

## Decision

Usar `CNTabBar` do pacote `cupertino_native_better` 2.13.0 na View `NinhoAppShell` quando `Theme.of(context).platform == TargetPlatform.iOS`. No iOS 26+ o pacote renderiza um `UITabBar` real, que traz o Liquid Glass nativo; em versões anteriores ele faz fallback para `CupertinoTabBar`. Os itens usam SF Symbols equivalentes aos ícones Material, com ícone e rótulo em todas as abas e `tint` a partir do `colorScheme.primary` do tema Serene Nest.

O `MaterialApp` registra `CNTabBarRouteObserver()` como `navigatorObserver` para evitar o conflito de z-order entre a view nativa e modais. Também fornece `DefaultCupertinoLocalizations.delegate`: o projeto usa o fork `material_ui`, que não expõe as localizações Cupertino exigidas pelo fallback do pacote.

No fallback Cupertino, a altura é `50 * escala de texto` para acomodar texto ampliado pelo sistema; no caminho nativo a altura é medida pelo próprio `UITabBar`. A SafeArea envolve a barra com `top: false`. Como a `UITabBar` é transparente, a View pinta a área da barra com `scaffoldBackgroundColor` do tema para que o fundo preto da janela não apareça ao redor da cápsula de vidro; os SF Symbols usam 22 pt, alinhados aos ícones da navegação Android. No Android e demais plataformas, a `NavigationBar` Material e o `navigationBarTheme` permanecem exatamente como antes.

## Alternatives Considered

### `NavigationBar` com `BackdropFilter` (implementação inicial)

Sem dependência nova, mas o resultado foi reprovado no device: blur e bordas desenhados em Flutter não reproduzem o material nativo. Houve ainda conflito entre a falsa superfície e a área segura. Rejeitada.

### Aguardar suporte oficial do Flutter

A issue [flutter/flutter#170310](https://github.com/flutter/flutter/issues/170310) está aberta e o trabalho foi movido para `cupertino_ui`, sem widget estável no SDK. Não desbloqueia a issue #41 e deixaria o iOS sem a navegação pedida. Rejeitada.

### `CNTabBarNative`

Também do `cupertino_native_better`, mas substitui a raiz por um `TabView` nativo. Isso conflita com os cinco `Navigator`s independentes do ADR-0008, que precisam viver em Dart para manter a pilha por aba e o `pop` local. Rejeitada.

### `CupertinoTabBar` puro do Flutter

Fornece blur padrão do Cupertino, mas não o Liquid Glass do iOS 26 e exigiria mapear ícones e estado selecionado manualmente. Rejeitada.

## Consequences

- Dependência nova `cupertino_native_better: ^2.13.0`, aprovada explicitamente pelo owner.
- A seleção da apresentação continua na View; ViewModels e Models não conhecem plataforma, SF Symbols nem a view nativa.
- O observer e o delegate de localizações são configuração do `MaterialApp`; removê-los reintroduz, respectivamente, o z-order com modais e a falha de localização no fallback.
- Testes de widget rodam no host macOS com `PlatformVersion.debugForceFallbacks = true` e concluem o timer de 500 ms do guard de debug antes de inspecionar a barra. A conferência visual definitiva precisa ser feita em hardware iOS, não no simulador.
- A barra nativa mede a própria altura; o fallback Cupertino ajusta a altura ao escalonamento de texto para preservar alvos de toque generosos.
- Android, web e desktop seguem inalterados; não há coleta de dados nem inferência clínica.
- A troca é de apresentação: rotas, perfis, chaves e pilhas por aba permanecem as do ADR-0008.
