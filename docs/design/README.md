# Design System — Ninho (Serene Nest)

Este diretório complementa o `DESIGN.md`, que é a **fonte de verdade visual** do projeto. Em caso de conflito, o `DESIGN.md` prevalece.

## Identidade

"Serene Nest": minimalismo tátil suave para pessoas no espectro do autismo, cuidadores e equipes multiprofissionais. Prioriza calma sensorial, previsibilidade espacial, segurança psicológica e facilidade cognitiva. Sem ruído visual de alta frequência, transições bruscas, sombras agressivas ou preenchimentos saturados (`DESIGN.md` — Brand & Style).

- `PRODUCT.md` §10.2 apresenta uma paleta inicial; em decisão visual, use os tokens do `DESIGN.md`. O teal `#0F766E` aparece como `primary-container`, enquanto a primária é `#005C55`.
- Material 3 é a base estrutural; o Design System próprio define tokens, componentes e comportamento.
- Tipografia: **Plus Jakarta Sans** apenas. Pesos 400 (texto corrido), 600 (rótulos e ações) e 700 (marcos e títulos). Sem pesos finos, sem caixa alta em frases e sem justificação.

## Tokens

Os tokens vêm do front matter do `DESIGN.md` e devem ser implementados em `lib/core/design_system/` (cores, tipografia, espaçamento, raios). Não infira valores de componentes nem os codifique diretamente em widgets.

| Grupo | Valores de referência |
| --- | --- |
| Primária | `primary` `#005C55`, `on-primary` `#FFFFFF`, `primary-container` `#0F766E` |
| Secundária | `secondary` `#006C49`, `secondary-container` `#6CF8BB` |
| Terciária | `tertiary` `#694D00`, `tertiary-container` `#876400` |
| Superfícies | `surface` `#F8F9FF`, `surface-container-lowest` `#FFFFFF`, `surface-container` `#E5EEFF` |
| Texto | `on-surface` `#0B1C30`, `on-surface-variant` `#3E4947`, `outline` `#6E7977` |
| Erro | `error` `#BA1A1A`, `error-container` `#FFDAD6` |
| Raios | `sm` 4px · `DEFAULT` 8px · `md` 12px · `lg` 16px · `xl` 24px · `full` pill |
| Espaçamento | `xs` 6px · `sm` 12px · `md` 16px · `lg` 24px · `xl` 32px |

Uso das cores (`DESIGN.md` — Colors): teal para estrutura e estados ativos; mint para validação e conclusão; âmbar suave para conquistas; laranja calibrado para atenção; carmesim discreto para erros — nunca vermelho saturado em tela cheia nem alerts piscando.

## Componentes

A lista completa de componentes do MVP está em `PRODUCT.md` §10.3. Regras de composição, estados e acessibilidade: [`components.md`](components.md).

- Componentes de domínio (`ActivityCard`, `RoutineCard`, `ProgressCard`, `AchievementCard`) ficam em `views/widgets/`.
- Primitivos sem regra de negócio ficam em `core/design_system/`.
- Um componente só sobe para `core/design_system/` ou `core/components/` quando há reutilização real (ADR-0001).

## Princípios

- Mobile-first: 360–599px com margem/coluna de `1rem`; tablet 600–1023px; desktop 1024px+ com container máximo de 1120px (`DESIGN.md` — Layout & Spacing).
- WCAG 2.2 AA: foco visível, rótulos com `Semantics`, contraste e alvos de toque generosos (mínimo 52px para botões, 48×48px para seletores).
- Baixa estimulação: sem animações intensas, excesso de cores/sons ou elementos simultâneos (`PRODUCT.md` §6.3).
- Navegação sempre com ícone + texto (`PRODUCT.md` §8).
- Estado nunca comunicado apenas por cor (`PRODUCT.md` §44).
- Linguagem positiva, sem culpa ou comparação (`PRODUCT.md` §6.6, §37).
