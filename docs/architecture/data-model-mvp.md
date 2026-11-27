# MVP Data Model — Ninho

> Modelo inicial de `PRODUCT.md` §11. Persistência local no MVP (ADR-0002); tabelas remotas somente após decisão própria (ADR-0003). Nenhuma migration remota executada por agente.

## Guardrails

- **Nenhum dado clínico**: sem diagnóstico, grau de TEA, histórico médico, documentos clínicos, prescrição ou evolução terapêutica (`PRODUCT.md` §4, §45).
- **Não inferir condição clínica** a partir de sessões, tempo ou acertos.
- **Progresso é participação**: "Atividades realizadas", nunca "Nível de TEA" (`PRODUCT.md` §29).
- **Sem ranking nem comparação** entre crianças (`PRODUCT.md` §43).
- **LGPD**: minimização, consentimento do responsável e controle de exclusão (`PRODUCT.md` §45).
- `role = professional` pode existir no modelo, mas o dashboard profissional não está ativo no MVP (`PRODUCT.md` §5.3, §11.1).
- Campos de data/hora em UTC; durações em milissegundos ou segundos de forma consistente.

## Entidades

| Entidade | Campos | Observação |
| --- | --- | --- |
| `User` | `id`, `name`, `email`, `role`, `createdAt`, `updatedAt` | `role` ∈ `child`, `guardian`, `professional` |
| `ChildProfile` | `id`, `name`, `ageRange`, `avatar`, `favoriteActivities`, `createdAt`, `updatedAt` | setup da issue #8 usa faixa aproximada no lugar de `birthDate`; sem campos médicos; pertence ao responsável (ADR-0006) |
| `UserPreferences` (`SensoryPreferences` no MVP) | `soundMode`, `animationMode`, `feedbackMode`, `contrastMode`, `textSize` | implementada na issue #9; `animationMode` ∈ normal, reduzida (padrão), desativada; `textSize` ∈ normal, grande, muito grande; não clínica (ADR-0007) |
| `Activity` | `id`, `title`, `description`, `category`, `difficulty`, `estimatedMinutes`, `objective`, `instructions`, `isFavorite` | implementada na issue #13; categorias abaixo |
| `ActivitySession` | `activity`, `startedAt`, `finishedAt`, `totalSteps`, `completedSteps` | implementada na issue #15 como registro não clínico de participação; sem acerto, pontuação, tentativas ou campos de `PRODUCT.md` §11.5 no MVP |
| `Routine` | `id`, `name`, `description`, `isActive`, `createdAt`, `updatedAt` | pertence ao perfil/responsável |
| `RoutineItem` | `id`, `routineId`, `title`, `description`, `icon`, `order`, `completed`, `completedAt` | `order` define a sequência visual |
| `Achievement` | `id`, `title`, `description`, `icon`, `unlockedAt` | desbloqueio por participação |
| `HomeSummary` | `routine`, `continueActivity`, `suggestions`, `achievement` | read model da Home da criança (issue #10): apenas composição para a View; não é entidade de domínio nem é persistida |
| `GuardianHomeSummary` | `guardianName`, `childName`, `childAgeLabel`, `intro`, `daySummary`, `notes`, `recentActivities`, `suggestion`, `quickAccess` | read model da Home do responsável (issue #11): visão do dia sem comparação, nota ou inferência clínica; não é persistida |

`UsageProfile` é um enum transitório (`child`, `guardian`, `professional`) usado pela seleção de perfil: não é persistido e não substitui `User.role` (`layers.md`).

`LocalAuthRepository` mantém o usuário de teste e as contas criadas em `/signup` apenas em memória, sem persistência, sem sincronização e sem dados clínicos. O nome informado no cadastro é validado, mas não é armazenado no MVP. É um substituto temporário até a autenticação real (`PRODUCT.md` §45, ADR-0002).

### Categorias de atividade

`attention` · `memory` · `emotions` · `communication` · `social` · `autonomy` · `motor` (`PRODUCT.md` §11.4). `sequence` aparece como atividade inicial na interface (`PRODUCT.md` §42) e foi mapeada à categoria `attention` na issue #13, sem criar campos clínicos. `Todas` é filtro da View, não categoria.

### Relacionamentos

- `User` 1:N `ChildProfile` (guardian) — quando houver múltiplos perfis.
- `ChildProfile` 1:1 `UserPreferences`.
- `Activity` 1:N `ActivitySession`.
- `Routine` 1:N `RoutineItem`.
- `ChildProfile` N:M `Achievement` (via desbloqueio).

## Atividades iniciais (`PRODUCT.md` §42)

| Atividade | Categoria | Objetivo (não clínico) |
| --- | --- | --- |
| Encontre os pares | `memory` | associação visual e memória |
| Encontre o objeto | `attention` | identificação e atenção seletiva |
| Como ele está se sentindo? | `emotions` | reconhecimento de emoções em situações simples |
| O que vem depois? | `sequence` | reconhecimento de padrões |
| Minha rotina da manhã | `autonomy` | ordenação visual de atividades |

### Setup do perfil da criança (issue #8)

- `ageRange` é uma das faixas `4 a 6`, `7 a 9`, `10 a 12` ou `13+`; opcional e aproximada (`PRODUCT.md` §19, ADR-0006).
- `avatar` usa ids estáveis (`lion`, `child`, `headphones`, `bird`, `star`); ícones e rótulos ficam na View.
- `favoriteActivities` referencia as atividades iniciais do MVP listadas acima; não cria categorias clínicas.
- "Configurar isso mais tarde" grava `name` vazio e listas vazias, preservando minimização de dados; se o perfil já estiver preenchido, a ação não o apaga (ADR-0006).

### Preferências sensoriais (issue #9)

- `soundMode` ∈ `enabled`, `silent`; `feedbackMode` ∈ `visualOnly`, `visualAndSound`; `contrastMode` ∈ `soft`, `high`; `textSize` ∈ `normal`, `large`, `veryLarge` com multiplicadores 1.0 / 1.2 / 1.4 aplicados sobre a escala do sistema.
- Padrões não clínicos: som ativado, animações reduzidas, feedback apenas visual, tons suaves e texto normal. Nenhum som é reproduzido nesta issue (ADR-0007).
- Escolhas são aplicadas antes da gravação, gravadas em JSON único e carregadas no bootstrap; leitura tolerante a ids desconhecidos e JSON inválido.

### Home da criança (issue #10)

- `HomeSummary` agrupa apenas read models: progresso de rotina, atividade em andamento, sugestões por categoria e uma conquista recente. Não é fonte de verdade de `Routine`, `Activity` ou `Achievement`.
- `InMemoryHomeRepository` fornece conteúdo de exemplo calmo até as issues de rotina/atividades/conquistas. Não persiste nada, não lê dados da criança e não gera inferência clínica.
- A saudação usa o nome do `ChildProfile` local e o período do dia; o fallback sem nome permanece acolhedor e sem culpa.

### Home do responsável (issue #11)

- `GuardianHomeSummary` agrupa resumo do dia, atividades recentes, sugestão não clínica e acessos rápidos. Não é fonte de verdade de `Routine`, `ActivitySession` ou `Achievement`.
- `InMemoryGuardianHomeRepository` fornece nomes e exemplos calmos até as issues de rotina, histórico e autenticação do responsável. Não persiste nada e não compara crianças.
- Tipos de ícone e destinos ficam na View (`GuardianActivityKind` e `GuardianQuickAccessKind` viram `IconData`/rotas apenas em `views/`), mantendo `models/` independente de Flutter e de navegação.

### Biblioteca de atividades (issue #13)

- `Activity` é uma entidade de catálogo com rótulos de categoria e dificuldade não clínicos; `durationLabel`, `metadataLabel` e `semanticsLabel` descrevem a atividade, nunca a criança. Duração estimada é positiva.
- `ActivityRepository` expõe `getActivities()`; `InMemoryActivityRepository` devolve as cinco atividades iniciais do MVP em lista não modificável. Não persiste nada, não lê perfil infantil e não gera histórico.
- Busca por texto e filtro por categoria são estado de apresentação no `ActivitiesViewModel`, que também expõe `loading`, `success`, `failure`, `clearFilters()` e `retry()`. Mudanças no filtro não recarregam o repositório.
- A rota `/atividades` mostra o catálogo com cards, busca e filtros; estados vazio e de erro usam mensagens acolhedoras em pt-BR. O toque no card abre `/atividade` com o `id` da atividade escolhida.

### Detalhes da atividade (issue #14)

- `ActivityRepository` também expõe `getActivityById(id)`, que devolve `null` para ids desconhecidos; a View nunca lê o repositório diretamente.
- `RoutineDraftRepository` é um contrato temporário para a ação "Adicionar à rotina": `InMemoryRoutineDraftRepository` guarda apenas ids em memória, sem dados da criança, persistência ou histórico. As issues #18/#19 substituem a implementação sem alterar a tela de detalhe.
- `ActivityDetailViewModel` expõe carregamento, sucesso, não encontrado e falha para os detalhes, e idle/salvando/salvo/falha para a inclusão na rotina; a nova tentativa chama `load()` novamente e as mensagens são humanas em pt-BR, sem detalhes técnicos.
- `/atividade` mostra objetivo, instruções numeradas, categoria, dificuldade e duração; os CTAs levam a `/execucao-atividade` e confirmam a inclusão na rotina. Não há linguagem clínica, prescrição, ranking nem comparação.

### Execução da atividade (issue #15)

- `ActivitySession` registra a atividade, início, fim, etapas concluídas e total de etapas. É um registro não clínico de participação, sem desempenho, acerto, comparação ou dado da criança.
- `ActivitySessionViewModel` carrega a atividade via `ActivityRepository`, expõe `idle`, `loading`, `ready`, `completed`, `notFound` e `failure`, e avança uma instrução por vez; o relógio é injetável para testes. A conclusão da última etapa gera a sessão com tempo decorrido.
- `/execucao-atividade` é uma rota raiz, fora do shell: a navegação inferior fica oculta para manter o foco. A tela reusa `NinhoProgress`, sem animações ou sons adicionais, e respeita as preferências sensoriais aplicadas globalmente.
- O pedido de saída usa confirmação acessível com o texto de `PRODUCT.md` §40; a tela de resultado com tempo e métricas simples fica para #17.

## Persistência local

- Entidades, contratos, regras e implementação em `models/`; `viewmodels/` consome repositórios e expõe estado; `views/` apenas renderiza (ADR-0001).
- `shared_preferences` foi aprovada para flags locais simples e não sensíveis — atualmente a conclusão do onboarding (`onboarding_completed`), atrás de `OnboardingRepository` (ADR-0005) — e para o perfil mínimo da criança (`child_profile`), atrás de `ChildProfileRepository` (ADR-0006), além das preferências sensoriais (`sensory_preferences`), atrás de `SensoryPreferencesRepository` (ADR-0007). O restante das entidades segue sem biblioteca definida até decisão específica.
- Testes unitários cobrem progresso, duração, conclusão, rotina, conquistas e preferências com repositórios falsos (`PRODUCT.md` §48).

## Transição futura (fora do MVP)

```text
Local Data
    ↓
Repository
    ↓
Remote Data Source
```

Se Supabase for adotado: migrations versionadas e revisadas, RLS com posse do responsável, grants mínimos, sem `service_role` no cliente e sem campos clínicos (`docs/ai/supabase.md`). Nenhuma URL ou chave é versionada antes da decisão.
