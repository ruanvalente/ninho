# Configuração de IA do Projeto

Catálogo das ferramentas de IA versionadas neste repositório. Regras de uso: [`AGENTS.md`](../../AGENTS.md) · segurança: [`security.md`](security.md) · fluxo: [`workflow.md`](workflow.md) · skills Flutter: [`flutter-skills.md`](flutter-skills.md).

## MCP

| Servidor | Escopo | Modo | Uso |
| --- | --- | --- | --- |
| `context7` | global (harness) | documentação | dúvidas de bibliotecas/APIs Flutter, Dart e pacotes |
| `supabase` | **não configurado** | — | adiado até existir banco próprio e decisão por ADR (ver [`supabase.md`](supabase.md)) |

Não há `opencode.json` com MCPs de projeto no Ninho. Nenhum `project_ref` de outro repositório pode ser reaproveitado. Configurar MCP é decisão que exige confirmação explícita.

## Skills instaladas

Versionadas em `.agents/skills/`. Carregar sob demanda — **nunca carregar todas de uma vez**.

| Skill | Gatilho |
| --- | --- |
| `flutter-apply-architecture-best-practices` | aplicar MVVM em `lib/`: separar `views/`, `viewmodels/` e `models/` (ADR-0001) |
| `flutter-managing-state` | estado e ações do ViewModel; notificações e trânsito entre telas |
| `flutter-theming-apps` | tema global, tokens, cores, tipografia e Material 3 — sempre com `DESIGN.md` |
| `flutter-implementing-navigation-and-routing` | navegação entre telas, rotas e deep links |
| `flutter-build-responsive-layout` | adaptar layout a mobile, tablet e desktop |
| `flutter-add-widget-test` | testar renderização e interação de um widget com `WidgetTester` |
| `flutter-improving-accessibility` | leitores de tela, semântica e acessibilidade no Flutter |
| `flutter-caching-data` | persistência/cache local e suporte offline |
| `supabase` | **somente quando o projeto adotar Supabase** — integração, Auth, Storage, Realtime, MCP |
| `supabase-postgres-best-practices` | **somente quando houver Postgres** — antes de DDL, migration, RLS, índice ou query SQL |
| `find-skills` | descobrir novas skills no ecossistema (`npx skills find <termo>`) |

Detalhes, origem e critérios de seleção das skills Flutter em [`flutter-skills.md`](flutter-skills.md).

### Skills globais úteis (harness)

| Skill | Gatilho |
| --- | --- |
| `documentation-and-adrs` | registrar decisão, escrever/atualizar ADR, checar drift de docs |
| `accessibility-review` / `wcag-audit-patterns` | auditoria de acessibilidade antes de handoff |
| `code-review-excellence` | ritual de revisão e priorização de achados |
| `design-system-patterns` | tokens, tema e componentes reutilizáveis |
| `design-engineering` / `visual-design-foundations` | decisões de interface e fundamentos visuais |

## Testes

- Stack atual: **Flutter test** (`flutter test`) para testes unitários e de widget; `flutter analyze` para análise estática.
- Testes unitários: regras de progresso, conclusão de atividade, cálculo de duração, rotina, desbloqueio de conquistas e preferências (`PRODUCT.md` §48).
- Widget tests: `ActivityCard`, `RoutineCard`, `ProgressCard`, `BottomNavigation`, telas principais, estados vazios e de erro.
- Testes de integração dos fluxos principais (onboarding → cadastro → configuração → home; atividade; rotina) quando a suíte `integration_test/` existir.
- Não adicionar framework de testes nem trocar o existente sem aprovação explícita.

## Comandos

| Comando | Uso |
| --- | --- |
| `flutter pub get` | instalar dependências |
| `flutter analyze` | análise estática (gate obrigatório) |
| `flutter test` | testes unitários e de widget |
| `flutter build apk` / `flutter build ios` | validação de build quando aplicável |
| `npx skills find <termo>` | descobrir skills (via skill `find-skills`) |

## Fontes de verdade

- Produto e escopo: `PRODUCT.md`
- Visual: `DESIGN.md` (Serene Nest) + `docs/design/`
- Arquitetura: `docs/architecture/`
- Decisões: `docs/adr/`
- IA e fluxo: `docs/ai/`
