# AGENTS.md — Ninho

Regras operacionais para agentes de IA. **Este arquivo é um índice**, não uma especificação de produto.

## Fontes de verdade

| Tema | Fonte |
| --- | --- |
| Visão geral, comandos e estado atual | `README.md` |
| Produto, escopo, voz, decisões de negócio | `PRODUCT.md` |
| Visual, tokens, tipografia, componentes | `DESIGN.md` (Serene Nest, prevalece) + `docs/design/` |
| Arquitetura MVVM e limites de camada | `docs/architecture/` |
| Decisões registradas | `docs/adr/` |
| Políticas de IA (skills, secrets, comandos) | `docs/ai/security.md` |
| Gates de fluxo do agente | `docs/ai/workflow.md` |
| Catálogo de skills | `docs/ai/README.md` + `docs/ai/flutter-skills.md` |
| Persistência e Supabase (futuro) | `docs/ai/supabase.md` |

Se duas fontes conflitarem, use a ordem: intenção explícita do usuário → segurança → `DESIGN.md` (visual) / `PRODUCT.md` (produto) → arquivo específico → este arquivo.

> **Nota de arquitetura:** `PRODUCT.md` §7 registra a sugestão inicial *feature-first*. Por decisão explícita do owner (2026-11-24), a estrutura adotada é **MVVM**, definida no [ADR-0001](docs/adr/0001-mvvm-architecture.md) e em `docs/architecture/`. A intenção explícita prevalece sobre o texto histórico de produto.

---

## 1. Ferramentas e comandos

- Stack: Flutter + Dart (`sdk: ^3.14.0` em `pubspec.yaml`), Material 3 como base visual com Design System próprio (**Serene Nest**).
- Comandos disponíveis: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk` / `flutter build ios`. Não desabilite gates existentes.
- Estrutura **MVVM** em `lib/`: `app/` (casca), `core/` (primitivos), `models/` (dados e regras), `viewmodels/` (estado e ações) e `views/` (telas e widgets) — [ADR-0001](docs/adr/0001-mvvm-architecture.md).
- Gerenciamento de estado vive nos ViewModels; o mecanismo de notificação é decidido na fase técnica (`PRODUCT.md` §7.1): priorizar simplicidade, testabilidade e manutenção.
- Não há formatter configurado: siga o estilo existente do arquivo. Não introduza formatter sem aprovação.
- Nova dependência ou nova skill exige confirmação explícita.
- Repositório Git ativo: features são integradas em `develop` via PR; releases saem de `main`. Não fazer push, merge, release ou fechamento de issue sem autorização explícita.

---

## 2. Arquitetura e limites

- A View (`views/`) não contém regras de negócio: apenas renderiza estado e encaminha eventos.
- Entidades, regras e repositórios vivem em `models/`; estado e ações da tela em `viewmodels/`. Somente código genuinamente compartilhado e sem regra de negócio vai para `core/`.
- Componentes de domínio (`ActivityCard`, `RoutineCard`, `ProgressCard`) ficam em `views/widgets/`; primitivos sem regra de negócio em `core/design_system/`.
- `viewmodels/` não importa widgets nem `BuildContext`; `models/` nunca importa `views/` ou `viewmodels/`.
- Persistência local no MVP, atrás de repositórios, para permitir sincronização futura sem reescrever a apresentação (`PRODUCT.md` §46, ADR-0002).
- Não crie diretórios vazios antecipadamente nem duplique regras entre camadas.
- Veja `docs/architecture/` e os ADRs em `docs/adr/`.

---

## 3. Segurança, privacidade e dados — regras duras

- O produto **não** diagnostica, não classifica grau de TEA, não avalia clinicamente, não substitui terapia, não prescreve atividades e não promete melhora clínica (`PRODUCT.md` §4).
- Não comparar crianças, criar ranking, vender desempenho como resultado médico nem coletar dados médicos desnecessários (`PRODUCT.md` §4, §45).
- Não usar IA para diagnóstico nem recomendações clínicas. recomendação futura é sempre **sugestão não clínica** (`PRODUCT.md` §4, §51).
- LGPD desde o início: minimização de dados, consentimento do responsável, controle de exclusão e armazenamento seguro (`PRODUCT.md` §45).
- Nunca expor segredos. Supabase **não** está adotado no MVP; o `project_ref` de outro projeto não pode ser reaproveitado (ADR-0003).
- Nunca executar sem confirmação explícita: `git push`, `git push --force`, `git reset --hard`, `git clean -fd`, deploy, exclusão de arquivos do usuário, instalação de dependência ou skill.
- Preserve alterações do usuário; nunca reescreva histórico do Git sem pedido.

---

## 4. UI, acessibilidade e baixa estimulação

- `DESIGN.md` é a fonte de verdade visual (Serene Nest): tipografia **Plus Jakarta Sans**, pesos 400/600/700, paleta teal/mint, superfícies suaves e cantos arredondados.
- `PRODUCT.md` §10.2 traz uma paleta inicial; em conflito visual, `DESIGN.md` prevalece (ex.: `#0F766E` aparece como `primary-container`).
- Baixa estimulação: sem animações intensas, excesso de cores, sons, notificações ou elementos simultâneos (`PRODUCT.md` §6.3).
- WCAG 2.2 AA: foco visível, rótulos acessíveis via `Semantics`, contraste, alvos de toque generosos, redução de movimento e nunca depender apenas de cor.
- Bottom Navigation sempre com ícone **e** texto (`PRODUCT.md` §8).
- Preferências sensoriais (sons, animações, feedback, contraste, texto) aplicadas de forma previsível e imediata quando possível (`PRODUCT.md` §20, §36).
- Todo fluxo define estados de loading, empty e error com mensagens humanas em pt-BR, sem linguagem de culpa (`PRODUCT.md` §38, §39, §37).

---

## 5. Fluxo do agente

Siga os gates em `docs/ai/workflow.md`. Resumo:

1. **Context** — leia fontes de verdade e arquivos existentes antes de planejar; carregue apenas as skills necessárias.
2. **Analysis** — identifique a camada MVVM afetada (View, ViewModel ou Model), convenções reutilizáveis e estados de UI afetados.
3. **Planning** — plano curto com escopo e não-escopo; **pare e pergunte** diante de secrets, MCP, push, deploy, produção, dependência/skill nova ou exclusão de arquivos.
4. **Implementation** — mudanças pequenas e focadas, sem arquivos não relacionados.
5. **Tests** — siga as convenções Flutter existentes (`flutter test`).
6. **Code Review** — revise com foco em privacidade infantil, não-clínico, acessibilidade e identidade visual, usando o checklist de `docs/ai/workflow.md` §6.
7. **Validation** — execute `flutter analyze` e `flutter test` (e builds disponíveis) e reporte resultados.
8. **Documentation** — atualize docs afetados, incluindo `README.md` quando a mudança alterar comandos, features, arquitetura, releases ou limites de produto/privacidade; verifique drift (skill `documentation-and-adrs`).

**Definition of Done:** requisito implementado na camada MVVM correta · responsivo · estados completos · nenhuma inferência clínica · LGPD preservada · acessibilidade revisada · gates passando · segurança revisada · docs atualizados · nenhum push/commit/deploy automático.

---

## 6. Skills e catálogo

- Catálogo de IA: `docs/ai/README.md`. Skills Flutter instaladas e critérios de escolha: `docs/ai/flutter-skills.md`. Carregue sob demanda, nunca todas de uma vez.
- Skills versionadas no projeto em `.agents/skills/` (inclui `supabase`, `supabase-postgres-best-practices`, `find-skills` e o conjunto Flutter curado).
- `find-skills` é usada para descobrir novas skills (`npx skills find <termo>`); instalação exige confirmação do usuário.
- Skills globais úteis: `documentation-and-adrs` (ADRs/drift), `accessibility-review` / `wcag-audit-patterns` (auditoria), `code-review-excellence` (revisão), `design-system-patterns` (componentes).
