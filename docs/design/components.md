# Componentes — Ninho

Regras para criar, organizar e reutilizar componentes visuais. Complementa o `DESIGN.md`; em caso de conflito, o `DESIGN.md` prevalece.

## 1. Organização

| Tipo                       | Local                     | Exemplo                                             |
| -------------------------- | ------------------------- | --------------------------------------------------- |
| Componente de domínio      | `lib/views/widgets/`      | `ActivityCard`, `RoutineCard`, `ProgressCard`       |
| Primitivo genérico         | `lib/core/design_system/` | `NinhoButton`, `NinhoCard`, `NinhoTextField`        |
| Componentes compartilhados | `lib/core/components/`    | `TopBar`, `BottomNavigation` (sem regra de negócio) |

Um componente só sobe para camada compartilhada quando há reutilização real. Não criar diretórios vazios antecipadamente nem promover algo "por precaução" (ADR-0001).

## 2. Catálogo do MVP

`Button`, `SecondaryButton`, `IconButton`, `Card`, `ActivityCard`, `RoutineCard`, `ProgressCard`, `AchievementCard`, `Avatar`, `SearchBar`, `FilterChip`, `ProgressBar`, `Toggle`, `Dialog`, `BottomNavigation`, `TopBar`, `EmptyState`, `ErrorState`, `ContentCard` (`PRODUCT.md` §10.3).

`ActivityCard` mostra ícone suave (não há assets de ilustração no MVP), nome, categoria, dificuldade e tempo; `RoutineCard` mostra concluídas/total e barra de progresso (`PRODUCT.md` §23, §10).

No login, "Entrar" é a CTA principal; "Entrar com Google" usa `secondary`, com o mesmo alvo de toque e estados de loading/erro. A recuperação de senha (`/forgot-password`) mantém o texto acolhedor e não informa se a conta existe.

## 3. Tokens

- Consuma tokens semânticos implementados a partir do `DESIGN.md`; nunca codifique hex diretamente em widgets.
- Cores com parcimônia: teal para navegação/ações, mint para conclusão, âmbar para conquistas, laranja para atenção e carmesim discreto para erro.
- Foco sempre visível com contorno persistente; nunca remova o foco sem substituto visível.
- Estado nunca depende apenas de cor — use texto ou ícone junto (`PRODUCT.md` §44).
- Tipografia Plus Jakarta Sans: 400 para texto, 600 para rótulos/ações, 700 para títulos. Sem caixa alta em frases e sem alinhamento justificado.

## 4. Composição

- Prefira composição a duplicação e props explícitas a variantes booleanas em cascata.
- Uma única CTA principal por tela (`DESIGN.md` — Brand & Style). Ações secundárias usam o botão secondary ou ghost.
- Não embutir regras de negócio em primitivos: um botão não sabe o que é "concluir etapa da rotina".
- Elementos decorativos não competem com a tarefa: a execução da atividade mostra só o necessário (`PRODUCT.md` §25).

## 5. Dimensões e interação

- Botões primários e secundários: altura mínima de **52px** (ideal 56px), padding horizontal `space-lg` (24px), raio 12px.
- Checkboxes/radios/switches: área de toque de pelo menos **48×48px**, mesmo com elemento visual de 24px.
- Chips e filtros: altura 40px, formato pill; selecionado usa mint com checkmark visível.
- Barras de progresso: altura 12–16px, extremidades arredondadas, transição suave — sem pulso ou saltos bruscos.
- Campos de formulário: altura mínima 52px, borda 1.5px, foco com halo suave.
- Alvos adjacentes mantêm distância mínima de `space-sm` (12px) para evitar toques acidentais.

## 6. Estados

Todo componente interativo precisa definir:

- **loading** — indicador discreto, sem saltos de layout;
- **empty** — nomeia a ausência, explica o motivo e oferece próximo passo:
  - Catálogo sem resultado (issue #13): "Tudo bem por aqui" + **Ver todas as atividades**; catálogo vazio: "Nenhuma atividade por aqui ainda", sem culpa.
  - Atividades: "Você ainda não realizou nenhuma atividade." + **Explorar atividades**
  - Rotina: "Crie uma rotina para organizar seu dia." + **Criar rotina**
  - Conquistas: "Suas conquistas aparecerão aqui."
- **error** — mensagem humana e retry: "Ops, não conseguimos carregar suas atividades." + **Tentar novamente**; nunca stack trace ou erro técnico.

Mensagens em português brasileiro, sentence case, sem culpa (`PRODUCT.md` §38, §39, §37).

## 7. Acessibilidade (WCAG 2.2 AA)

- Use widgets semânticos (`Semantics`, `MergeSemantics`) e rótulos explícitos; ícone sozinho nunca é rótulo de controle.
- Navegação por teclado/leitores de tela com ordem lógica; Toque e foco com o mesmo destino.
- Respeite as preferências do sistema e do app: reduzir animações, sons, contraste e tamanho de texto (`PRODUCT.md` §20, §36).
- Contraste alto sem fadiga visual: texto primário `#0B1C30`, secundário `#3E4947`, nunca preto absoluto em fundo claro.
- Baixa estimulação: sem blink, confetes agressivos, sombras-chocantes ou gradientes chamativos; comemorações suaves (`PRODUCT.md` §43).
- Modal de confirmação de saída da atividade com **Continuar atividade** e **Sair**, sem punição (`PRODUCT.md` §40).

## 8. Implementação atual

- Tokens de cor em `lib/app/theme/app_colors.dart`; radius, spacing e tamanhos de toque em `lib/core/design_system/tokens.dart`.
- Temas de botões, campos, cards, switches, checkboxes, diálogos e progresso em `lib/app/theme/app_theme.dart`, com indicador de foco persistente de 2px. O `DialogThemeData` usa superfície clara, raio `lg`, borda sutil e título 700.
- A confirmação de saída da atividade (issue #16) usa `AlertDialog` com papel de alerta, não dispensa ao tocar fora, prioriza **Continuar atividade** no foco e o devolve ao controle de origem ao cancelar.
- O resultado da atividade (issue #17) é uma celebração discreta na própria tela de execução: badge suave, título "Você completou a atividade." e o card **Memórias da brincadeira** com tempo real e etapas percorridas, além do reforço "Sem contagem de erros". Os CTAs são **Fazer novamente** (primário) e **Voltar para atividades** (secundário). Não há ilustração, check-in emocional, selo de conquista, pontuação ou linguagem clínica; os números vêm da sessão. No jogo "Encontre os Pares" (issue #52) o resultado mostra pares encontrados e, quando registrados, tentativas e acertos da sessão (variante B, PRODUCT.md §11.5). A chegada do resultado é anunciada por região viva e leva o foco ao título.
- Primitivos em `lib/core/design_system/`: `NinhoButton`, `NinhoTextField`, `NinhoCard`, `NinhoToggle`/`NinhoCheckbox` (`ninho_toggle.dart`), `NinhoProgress` e `NinhoFocusRing`.
- Tipografia Plus Jakarta Sans declarada no tema; os arquivos das fontes ainda precisam ser incluídos no projeto.
- `ActivityCard` implementado em `lib/views/widgets/activity_card.dart` (issue #13), com ícone de categoria e rótulo acessível; `RoutineCard` e `ProgressCard` seguem previstos para a Home/progresso. As telas de rotina reutilizam `NinhoCard` e `NinhoProgress` com tokens Serene Nest, sem introduzir componente novo.
- Componentes compartilhados (issue #55) em `lib/views/widgets/`: `RoutineCard`, `ProgressCard` (+ `ProgressMetric`), `AchievementCard`, `EmptyState`, `ErrorState`, `ContentCard`, `NinhoSearchBar` e `NinhoFilterChip`, com testes de widget em `test/views/widgets/`. `EmptyState`/`ErrorState` compartilham o mesmo layout (ícone 36, título como cabeçalho semântico, mensagem humana em pt-BR, ação opcional via `NinhoButton`); `ErrorState` delega para `EmptyState` com ícone `cloud_off_outlined` e cor de erro. `NinhoFilterChip` envolve o `FilterChip` Material (altura mínima 40px, mint ao selecionar, checkmark visível) e `NinhoSearchBar` envolve o `NinhoTextField` com ícone de busca e botão "Limpar busca". Telas migradas: atividades (busca, filtros, vazio, erro), rotina (progresso, vazio, erro), home da criança (rotina, conquista, continuar, pausa, vazio, erro), home do responsável (resumo do dia, notas, sugestão, vazio, erro), detalhe e execução da atividade (não encontrado, erro). Os cards de sugestão da home da criança e os cards de atividade recente/acesso rápido do responsável permanecem locais por enquanto.
- `ActivityDetailScreen` (issue #14) reúne o mesmo ícone suave em um cabeçalho único, objetivo, passos numerados com rótulos acessíveis e os CTAs **Começar atividade** e **Adicionar à rotina**, com confirmação e mensagem de erro acolhedoras. Não usa ilustrações, dica prescritiva de mediação nem estímulos visuais intensos. O CTA agora grava no repositório real de rotina, sem duplicar a etapa (issues #18/#19, ADR-0011).
- `RoutineScreen` (issue #18) mostra data, lista de etapas com ícones estáveis e estado "Concluída"/"Não concluída", progresso discreto e CTA para editar. Etapas são alvos generosos com semântica própria; o toque conclui ou desmarca. Não há áudio, feedback com tom avaliativo, "Excelente progresso" nem destaque de "Etapa Atual". loading, vazio e erro usam frases humanas em pt-BR e respeitam redução de movimento.
- `RoutineEditorScreen` (issue #19) reusa `NinhoTextField` para nome, descrição e etapas, com setas para mover, botão nomeado para remover, foco visível e validação no ViewModel. Salvar atualiza a rotina existente ou cria uma quando não há nenhuma; falha de salvamento mantém o formulário preenchido.
- `NinhoAppShell` (issues #12 e #41) mantém a navegação inferior em um único lugar. No iOS, usa `CNTabBar`: `UITabBar` nativo no iOS 26+ (Liquid Glass) e fallback Cupertino em versões anteriores, com `tint` do tema, ícones de 22 pt e fundo da área da barra igual ao `scaffoldBackgroundColor` do app (a barra nativa é transparente); a altura do fallback se adapta ao texto do sistema (ADR-0010). No Android, permanece o layout Material 3 com `navigationBarTheme`. A semântica de ícone + texto, a seleção e as pilhas por aba são as mesmas nas duas plataformas.
