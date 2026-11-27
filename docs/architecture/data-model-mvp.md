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
| `Routine` | `name`, `description`, `steps` | única rotina local do MVP; pertence ao perfil/responsável (ADR-0011) |
| `RoutineStep` | `id`, `title`, `icon`, `activityId?` | `icon` é id estável resolvido na View; `activityId?` liga etapas criadas pelo catálogo; sem campo de conclusão |
| `RoutineDayProgress` | `date` (`yyyy-MM-dd`), `completedIds` | conclusão de um dia, separada da rotina; ids de etapas removidas são ignorados |
| `RoutineProgress` | `completed`, `total`, `nextStep?` | read model puro, derivado da rotina e do dia |
| `RoutineSnapshot` | `routine?`, `dayProgress` | leitura conjunta usada pela rotina, pelo editor e pela Home |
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
- `Routine` 1:N `RoutineStep`; uma rotina no MVP, com no máximo um `RoutineDayProgress` por dia (ADR-0011).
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
- `InMemoryHomeRepository` fornece conteúdo de exemplo calmo até as issues de atividades/conquistas. Não persiste nada, não lê dados da criança e não gera inferência clínica; quando `RoutineRepository` é injetado, o card de rotina vem do progresso real e, sem rotina salva, o exemplo `3 de 5` / "Preparar mochila" permanece.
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
- `RoutineRepository` é o contrato real para a ação "Adicionar à rotina": `contains()` evita duplicar uma atividade já presente e `addActivity()` cria "Minha rotina" quando ainda não existe rotina salva. A View continua sem conhecer repositório, chave de persistência ou biblioteca (issues #18/#19, ADR-0011).
- `ActivityDetailViewModel` expõe carregamento, sucesso, não encontrado e falha para os detalhes, e idle/salvando/salvo/falha para a inclusão na rotina; a nova tentativa chama `load()` novamente e as mensagens são humanas em pt-BR, sem detalhes técnicos.
- `/atividade` mostra objetivo, instruções numeradas, categoria, dificuldade e duração; os CTAs levam a `/execucao-atividade` e confirmam a inclusão na rotina. Não há linguagem clínica, prescrição, ranking nem comparação.

### Execução da atividade (issue #15)

- `ActivitySession` registra a atividade, início, fim, etapas concluídas e total de etapas. É um registro não clínico de participação, sem desempenho, acerto, comparação ou dado da criança.
- `ActivitySessionViewModel` carrega a atividade via `ActivityRepository`, expõe `idle`, `loading`, `ready`, `completed`, `notFound` e `failure`, e avança uma instrução por vez; o relógio é injetável para testes. A conclusão da última etapa gera a sessão com tempo decorrido.
- `/execucao-atividade` é uma rota raiz, fora do shell: a navegação inferior fica oculta para manter o foco. A tela reusa `NinhoProgress`, sem animações ou sons adicionais, e respeita as preferências sensoriais aplicadas globalmente.
- O pedido de saída usa confirmação acessível com o texto de `PRODUCT.md` §40; a tela de resultado com tempo e métricas simples fica para #17.

### Rotina visual e criação/edição (issues #18/#19)

- `Routine` guarda nome, descrição e etapas ordenadas; `RoutineStep` guarda id estável, título, ícone e, quando vem do catálogo, `activityId`. Nenhum campo clínico, de desempenho, de áudio ou de notificação entra no modelo.
- `RoutineDayProgress` guarda a data (`yyyy-MM-dd`) e os ids concluídos daquele dia. A conclusão não vive na etapa: ao trocar de dia, o repositório devolve progresso vazio sem apagar a rotina (ADR-0011).
- `RoutineEditorViewModel` carrega a rotina existente, valida nome/etapas no Model, permite renomear, remover e reordenar com setas explícitas, e salva no mesmo repositório. Ao salvar, conclusões de etapas removidas são descartadas; etapas mantidas preservam a conclusão do dia.
- `RoutineViewModel` expõe loading, sucesso, falha de carregamento e falha de conclusão; um erro ao marcar mantém a lista visível e não mostra stack trace. A data é injetada para testar o reset diário.
- `/rotina` mostra lista e progresso do dia; `/criar-rotina` mostra o editor. As telas não usam áudio, não exibem "Excelente progresso" nem destacam "Etapa Atual", respeitam redução de movimento e oferecem mensagens acolhedoras para estados vazio e de erro.
- `InMemoryHomeRepository` compõe `RoutineRepository`: se houver rotina salva, o card da Home mostra `concluídas/total` e a próxima etapa; se não houver, mantém o conteúdo de exemplo calmo.

## Persistência local

- Entidades, contratos, regras e implementação em `models/`; `viewmodels/` consome repositórios e expõe estado; `views/` apenas renderiza (ADR-0001).
- `shared_preferences` foi aprovada para flags locais simples e não sensíveis — atualmente a conclusão do onboarding (`onboarding_completed`), atrás de `OnboardingRepository` (ADR-0005) — e para o perfil mínimo da criança (`child_profile`), atrás de `ChildProfileRepository` (ADR-0006), além das preferências sensoriais (`sensory_preferences`), atrás de `SensoryPreferencesRepository` (ADR-0007), e da rotina única (`routine`), atrás de `RoutineRepository` (ADR-0011). O restante das entidades segue sem biblioteca definida até decisão específica.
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
