# Ninho — MVVM Layers

Organização de `lib/` por camadas MVVM, conforme [ADR-0001](../adr/0001-mvvm-architecture.md). Áreas do produto (`PRODUCT.md` §7.2) **não** são pastas: elas se distribuem entre View, ViewModel e Model.

## 1. Visão geral

| Camada    | Pasta             | Papel                                                     | Pode depender de            |
| --------- | ----------------- | --------------------------------------------------------- | --------------------------- |
| View      | `lib/views/`      | renderizar estado e encaminhar eventos                    | ViewModel, `core/`, Flutter |
| ViewModel | `lib/viewmodels/` | estado da tela, ações do usuário, chamadas a repositórios | Model, `core/`, SDK         |
| Model     | `lib/models/`     | entidades, regras, repositórios, persistência             | `core/` e pacotes puros     |
| App       | `lib/app/`        | bootstrap, tema, rotas, wiring                            | todas as camadas            |
| Core      | `lib/core/`       | primitivos compartilhados sem regra de negócio            | SDK e pacotes               |

Dependências apontam para dentro: `views/ → viewmodels/ → models/ → core/`. `models/` nunca importa `viewmodels/` ou `views/`.

## 2. View (`lib/views/`)

- `screens/`: uma tela por fluxo (onboarding, login, home, catálogo, execução de atividade, rotina, progresso, ajustes etc.).
- `widgets/`: componentes de apresentação reutilizáveis, inclusive os de domínio (`ActivityCard`, `RoutineCard`, `ProgressCard`, `AchievementCard`).
- `widgets/ninho_app_shell.dart`: shell compartilhada de navegação inferior, com uma pilha de rotas por aba (ADR-0008). As Homes não duplicam a `NavigationBar`. A View escolhe a apresentação pela plataforma (`Theme.of(context).platform`): no iOS usa `CNTabBar` com `UITabBar` nativo no iOS 26+ e fallback Cupertino em versões anteriores (Liquid Glass, issue #41, ADR-0010); no Android mantém o layout Material 3 atual.
- A View recebe o estado pronto e callbacks do ViewModel. Não acessa repositório, não formata regra de negócio e não decide cálculo de progresso.
- Estados de loading, empty e error são renderizados aqui, com mensagens humanas em pt-BR (`PRODUCT.md` §38, §39).
- Respeita `DESIGN.md`: Plus Jakarta Sans, tokens Serene Nest, alvos de toque generosos, baixa estimulação e WCAG 2.2 AA.

## 3. ViewModel (`lib/viewmodels/`)

- Um ViewModel por tela ou fluxo, com nome que termina em `ViewModel` — por exemplo `HomeViewModel`, `ActivitiesViewModel`, `RoutineViewModel`.
- Expõe estado observável e ações (`load`, `startActivity`, `toggleStep`, `updatePreferences`). A View apenas chama essas ações e reconstrói a partir do estado.
- Converte erro de repositório em estado de erro legível; nunca vaza stack trace ou detalhe técnico (`PRODUCT.md` §39).
- Não importa widgets, não usa `BuildContext` e não conhece rotas. Navegação fica em `app/router/`, disparada por evento/estado da View.
- Testável sem Flutter: basta injetar repositórios falsos (`PRODUCT.md` §48).

## 4. Model (`lib/models/`)

- `entities/`: `User`, `ChildProfile`, `SensoryPreferences` (`UserPreferences` no MVP), `Activity`, `ActivitySession`, `Routine`, `RoutineStep`, `RoutineProgress`, `RoutineDayProgress`, `RoutineSnapshot`, `Achievement` (`PRODUCT.md` §11, ADR-0007, ADR-0011).
- `repositories/`: contratos e implementação local no MVP. É a única camada que sabe onde os dados são persistidos (ADR-0002).
- `datasources/`: fonte local de persistência e acesso remoto isolado. Flags simples usam `shared_preferences`, aprovada em ADR-0005; o perfil mínimo da criança usa a mesma biblioteca, aprovada em ADR-0006; as preferências sensoriais também, aprovadas em ADR-0007; a rotina única e sua conclusão diária usam a mesma biblioteca, aprovadas em ADR-0011. A autenticação usa `AuthDataSource`/`FirebaseAuthDataSource` e o Firestore fica atrás de `FirestoreDataSource` (ADR-0009); nenhuma outra dependência sem aprovação explícita.
- Regras puras (duração, conclusão de atividade, desbloqueio de conquista, preferências) vivem aqui, ou em entidades/serviços do Model, e não dependem de Flutter.

## 5. App e Core

- `app/`: `app.dart`, `router/` e `theme/`. Faz o wiring dos ViewModels com os repositórios, configura tema, injeta as rotas da shell nas Homes e mantém o `NavigationBarTheme` Serene Nest (ADR-0008). Registra `CNTabBarRouteObserver()` e `DefaultCupertinoLocalizations.delegate` no `MaterialApp` para a barra nativa do iOS (ADR-0010).
- `core/`: `design_system/`, `components/`, `accessibility/`, `storage/`, `utils/` e `constants/`. Só entra aqui código genuinamente compartilhado e sem regra de negócio.
- Um primitivo só sobe para `core/design_system/` quando há segundo caso de uso real (ADR-0001).

## 6. Áreas do produto nas camadas

| Área (`PRODUCT.md` §7.2) | View (`views/screens/`)                                                                                                | ViewModel (`viewmodels/`)                         | Model (`models/`)                                                       |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------- | ----------------------------------------------------------------------- |
| Onboarding               | `onboarding_screen.dart`                                                                                               | `OnboardingViewModel`                             | `OnboardingRepository`, `OnboardingLocalDataSource` (flag de conclusão) |
| Seleção de perfil        | `profile_selection_screen.dart`                                                                                        | `ProfileSelectionViewModel`                       | `UsageProfile` (sem persistência no MVP)                                |
| Autenticação             | `login_screen.dart`, `sign_up_screen.dart`, `forgot_password_screen.dart`                                             | `LoginViewModel`, `SignUpViewModel`, `ForgotPasswordViewModel` | `AuthRepository`, `FirebaseAuthRepository`, `AuthDataSource`, `FirebaseAuthDataSource` (ADR-0009); `LocalAuthRepository` segue como fake |
| Perfil da criança        | `child_profile_setup_screen.dart`, `profile_screen.dart` (`ProfileScreen`, rota `/perfil`, seção `CONTA` com `Sair`; confirmação acessível `Sair da conta?`, `Sair da conta`, `Ficar`; `Sessão encerrada.` / `Não foi possível sair agora. Tente novamente.`) | `ChildProfileSetupViewModel`, `ProfileViewModel` (estado `idle`/`processing`/`success`/`failure`, `canSubmit`; `signOut()` aguarda `AuthRepository.signOut()`; sem widgets/`BuildContext`/rotas; `Sair` + `signOut`; `Sessão encerrada.` → app navega para `/login` limpando nested + root; logout **não** apaga `child_profile`, `sensory_preferences`, `routine`, `onboarding_completed`, progresso, conquistas, configurações ou preferências) | `ChildProfile`, `ChildProfileRepository`, `ChildProfileLocalDataSource` (ADR-0006); `AuthRepository.signOut()` / `isSignedIn` (ADR-0009) |
| Atividades               | `activities_screen.dart` (issue #13), `activity_detail_screen.dart` (issue #14), `activity_execution_screen.dart` (issue #15), `activity_result_screen.dart` (futuro) | `ActivitiesViewModel` (catálogo, issue #13), `ActivityDetailViewModel` (issue #14), `ActivitySessionViewModel` (issue #15) | `Activity`, `ActivityRepository` (`getActivities()` e `getActivityById()`), `RoutineRepository` real (issues #14/#18/#19), `ActivitySession` (issue #15) |
| Rotina                   | `routine_screen.dart`, `routine_editor_screen.dart` (issues #18/#19)                                                   | `RoutineViewModel`, `RoutineEditorViewModel`      | `Routine`, `RoutineStep`, `RoutineDayProgress`, `RoutineSnapshot`, `RoutineRepository`, `RoutineLocalDataSource` (ADR-0011) |
| Progresso                | `progress_screen.dart`                                                                                                 | `ProgressViewModel`                               | `ActivitySession`, regras de participação                               |
| Conquistas               | `achievements_screen.dart`                                                                                             | `AchievementsViewModel`                           | `Achievement`, regras de desbloqueio                                    |
| Conteúdo                 | `content_screen.dart`                                                                                                  | `ContentViewModel`                                | conteúdos educativos (quando modelados)                                 |
| Ajustes                  | `settings_screen.dart`, `accessibility_settings_screen.dart`, `sensory_preferences_screen.dart` (issue #9)             | `SettingsViewModel`, `SensoryPreferencesViewModel` | `SensoryPreferences`, `SensoryPreferencesRepository`, `SensoryPreferencesLocalDataSource` (ADR-0007) |
| Home                     | `home_screen.dart` (issue #10)                                                                                         | `HomeViewModel`                                   | `HomeSummary` (read model), `InMemoryHomeRepository` com `RoutineRepository` injetado e `ChildProfileRepository` para a saudação |
| Home do responsável      | `guardian_home/guardian_home_screen.dart` (issue #11)                                                                  | `GuardianHomeViewModel`                           | `GuardianHomeSummary` (read model) e `InMemoryGuardianHomeRepository` temporário                           |

Regras por área:

- **Atividades:** resultado nunca é avaliação clínica; a ação "Adicionar à rotina" chama o repositório real de rotina via ViewModel (`PRODUCT.md` §26). No catálogo (issue #13), busca e filtro ficam no ViewModel e não disparam nova leitura do repositório; `Todas` é apenas filtro da View. No detalhe (issue #14), a View lê o `id` da rota, o ViewModel carrega `getActivityById()` e usa `RoutineRepository.contains()` / `addActivity()` para evitar duplicatas; "Começar atividade" abre `/execucao-atividade` como rota raiz, fora do shell. A execução (issue #15) encapsula etapas em `ActivitySession` e `ActivitySessionViewModel`; a saída tem confirmação acessível e o resultado com métricas simples foi entregue na #17. Os ViewModels de catálogo, execução e rotina são criados uma vez por rota, em widgets próprios em `app.dart`, para que rebuilds de tema/MediaQuery não troquem o estado e deixem a tela presa no carregamento; a rota de execução também é quem dispensa o ViewModel, não a View.
- **Confirmação de saída (issue #16):** o diálogo da execução usa tema Serene Nest, papel de alerta e foco gerenciado; tocar fora não dispensa e o foco volta ao controle de origem ao cancelar.
- **Resultado da atividade (issue #17):** a celebração permanece na View de execução e lê apenas `ActivitySession` (tempo e etapas) do ViewModel; a formatação de tempo é apresentação, sem regra de negócio. Não há tentativas/acertos no modelo — a tela evita inventá-los e não transforma o resultado em avaliação clínica (**Fazer novamente** recarrega a sessão; **Voltar para atividades** retorna `true` ao detalhe, que se substitui pelo catálogo dentro da aba do shell). O texto do resultado também é anunciado como região viva e recebe o foco ao surgir.
- **Rotina (issues #18/#19):** existe uma única rotina local; etapas e conclusão do dia são estado do ViewModel, não regra dentro dos widgets. A conclusão é por dia (`yyyy-MM-dd`) e ids de etapa, com reinício automático em outro dia (ADR-0011). O editor valida nome e etapas no ViewModel, usa setas explícitas para reordenar e preserva a conclusão das etapas que continuam existindo. A tela é calma: sem áudio, sem "Excelente progresso" e sem destaque de "Etapa Atual". Rotas `/rotina` e `/criar-rotina` usam o mesmo repositório injetado no app.
- **Progresso:** linguagem de participação, nunca clínica — "Você praticou memória 4 vezes esta semana", nunca "Sua memória melhorou 40%" (`PRODUCT.md` §29).
- **Conquistas:** desbloqueio por participação; sem pontuação comparativa, ranking ou pressão por sequência (`PRODUCT.md` §43).
- **Conteúdo:** biblioteca para responsáveis; sem prescrição nem orientação clínica personalizada.
- **Ajustes:** preferências sensoriais aplicadas de forma previsível; notificações sem culpa (`PRODUCT.md` §20, §36, §37).
- **Home:** apenas composição e navegação, sem regras de negócio próprias (`PRODUCT.md` §21, §22). O repositório em memória permanece temporário para atividades e conquistas, mas já compõe `RoutineRepository`: com rotina salva, o card reflete o progresso real; sem rotina, mantém o exemplo calmo (`3 de 5` / "Preparar mochila"), sem alterar a View.
- **Home do responsável:** visão rápida do dia sem comparar crianças nem transformar participação em avaliação (`PRODUCT.md` §22). O `InMemoryGuardianHomeRepository` é temporário e será substituído pelos repositórios reais de rotina, sessões e histórico; a sugestão permanece não clínica.

## 7. Limites

- Código de domínio fica em `models/`; estado e ações em `viewmodels/`; apresentação em `views/`.
- Não duplicar regras entre `models/` e `viewmodels/`, nem entre ViewModel e widget.
- A navegação inferior é definida uma única vez em `views/widgets/ninho_app_shell.dart`; telas de Home apenas fornecem conteúdo e rotas de destino.
- Não criar diretórios vazios antecipadamente: as áreas acima são previstas, não necessariamente implementadas.
- Entidades principais em `PRODUCT.md` §11; detalhes em [`data-model-mvp.md`](data-model-mvp.md).
- [ADR-0001](../adr/0001-mvvm-architecture.md) define as camadas; ADR-0004 define o que fica de fora.
