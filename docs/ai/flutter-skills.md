# Skills Flutter — Seleção e Uso

Como as skills foram descobertas, quais foram instaladas no Ninho e como usar o `find-skills` para ampliar o conjunto.

## 1. Descoberta via `find-skills`

Em 2026-11-24 usamos a skill `find-skills` (disponível globalmente e versionada em `.agents/skills/find-skills/`) para pesquisar skills de Flutter:

```sh
npx skills find flutter
```

A busca retornou skills oficiais do repositório [`flutter/agent-plugins`](https://github.com/flutter/agent-plugins) (3,2K estrelas no GitHub), com milhares de instalações, e skills de Dart em [`dart-lang/skills`](https://github.com/dart-lang/skills). Critérios de verificação aplicados antes de instalar:

1. **Reputação da fonte** — preferência por `flutter/agent-plugins` e `dart-lang/skills` (oficiais).
2. **Contagem de instalações** — todas as escolhidas têm acima de 8 mil instalações.
3. **Alinhamento com o produto** — só skills que ajudam a cumprir `PRODUCT.md`, `DESIGN.md` e o [ADR-0001](../adr/0001-mvvm-architecture.md): arquitetura MVVM, estado desacoplado da UI, Design System, navegação, responsividade, acessibilidade, testes e offline-first.
4. **Auditoria de segurança** — avaliações Gen/Socket/Snyk da skills.sh ("Safe"/"Low Risk" na seleção instalada via CLI).

> Aviso de fonte: cinco skills do ranking (`flutter-managing-state`, `flutter-theming-apps`, `flutter-implementing-navigation-and-routing`, `flutter-improving-accessibility` e `flutter-caching-data`) foram removidas do HEAD atual de `flutter/agent-plugins`. Seus `SKILL.md` foram recuperados do commit oficial anterior à remoção (`44685e80869e5e0304075974c7f9c598f5a3a967`) e versionados aqui. As outras três foram instaladas pelo CLI e estão registradas em `skills-lock.json`.

## 2. Conjunto curado instalado

Versionadas em `.agents/skills/`. Carregar sob demanda — nunca carregar todas de uma vez.

| Skill | Instalações | Gatilho no Ninho | Referência de produto |
| --- | --- | --- | --- |
| `flutter-apply-architecture-best-practices` | ~47,6K | aplicar MVVM: separar `views/`, `viewmodels/` e `models/` | ADR-0001, `PRODUCT.md` §7.1 |
| `flutter-managing-state` | ~9,6K | estado do ViewModel, notificações e trânsito entre telas | `PRODUCT.md` §7.1 |
| `flutter-theming-apps` | ~9,5K | tema global, tokens e Material 3 — sempre com `DESIGN.md` | `DESIGN.md` |
| `flutter-implementing-navigation-and-routing` | ~9,3K | rotas, navegação principal e deep links | `PRODUCT.md` §8, §9 |
| `flutter-build-responsive-layout` | ~47,4K | mobile, tablet e desktop | `DESIGN.md` — Layout & Spacing |
| `flutter-add-widget-test` | ~43,4K | testar cards, navegação, telas e estados vazios/de erro | `PRODUCT.md` §48 |
| `flutter-improving-accessibility` | ~8,4K | leitores de tela e semântica | `PRODUCT.md` §44 |
| `flutter-caching-data` | ~8,7K | persistência/cache local e offline-first | `PRODUCT.md` §46, §47 |

## 3. Regras de uso

- Uma skill por necessidade explícita. Registre no plano qual foi usada — ou por que não foi necessária (`docs/ai/workflow.md` §1).
- `DESIGN.md` prevalece sobre qualquer recomendação genérica de theming/animação. O Ninho exige **baixa estimulação**: animações só com modos normal/reduzido/desativado respeitados (`PRODUCT.md` §20, §36).
- Nenhuma skill pode introduzir diagnóstico, recomendação clínica, ranking, competição ou linguagem de culpa.
- Ao usar `flutter-theming-apps`, converter os tokens do `DESIGN.md` (Serene Nest) em `core/design_system/`; nunca inferir cores ou fontes.
- Ao usar `flutter-caching-data`, manter a fronteira `Local Data → Repository → Remote Data Source` (`PRODUCT.md` §46).
- Ao usar `flutter-improving-accessibility`, complementar com `accessibility-review` ou `wcag-audit-patterns` quando fizer sentido — uma por revisão.
- Instalar skill nova exige confirmação explícita do usuário (`docs/ai/security.md` §4).

## 4. Como usar o `find-skills` para ampliar

1. Carregue a skill `find-skills` quando o usuário pedir uma capacidade nova ou perguntar "existe skill para X?".
2. Consulte primeiro o [ranking](https://skills.sh/); se não cobrir, rode `npx skills find <termo>` com termos específicos (`flutter testing`, `dart unit test`, etc.).
3. Verifique reputação, instalações e auditorias antes de recomendar.
4. Apresente nome, função, instalações, comando de instalação e link da skills.sh.
5. Instale somente após aprovação: `npx skills add <owner>/<repo>@<skill> -y -a opencode --copy`.
6. Atualize esta tabela e `docs/ai/README.md` após instalar.

## 5. Outras skills encontradas (não instaladas)

Mantidas como opções futuras — instalar só quando houver necessidade real e aprovação:

| Skill | Instalações | Uso possível |
| --- | --- | --- |
| `flutter-setup-declarative-routing` | ~41,5K | alternativa de navegação declarativa |
| `flutter-implement-json-serialization` | ~41,3K | serialização quando houver sincronização remota |
| `dart-add-unit-test` | ~21,6K | testes unitários das regras de progresso/rotina |
| `dart-collect-coverage` | ~20,6K | cobertura de testes |
| `flutter-architecting-apps` | ~10,3K | arquitetura em nível de aplicativo |
| `flutter-testing-apps` | ~8,9K | visão geral de testes |
| `flutter-animating-apps` | ~9,6K | **usar com cautela**: só dentro das preferências de animação reduzida/desativada |
| `flutter-add-integration-test` | ~42K | fluxos ponta a ponta quando `integration_test/` existir |
| `flutter-fix-layout-issues` | ~44,2K | diagnóstico de overflow e layout |
| `flutter-use-http-package` | ~39,6K | comunicação HTTP futura |
| `flutter-working-with-databases` | ~8,4K | persistência estruturada futura |
| `flutter-handling-concurrency` | ~8,5K | isolates e concorrência |
| `flutter-setup-localization` / `flutter-localizing-apps` | ~40,4K / ~8,4K | localização (pt-BR já é a língua do produto) |
| `flutter-building-forms` | ~8,6K | formulários de perfil e cadastro |
| `flutter-add-widget-preview` | ~40,4K | prévia de widgets |
| `flutter-reducing-app-size` | ~8,6K | otimização de build |
