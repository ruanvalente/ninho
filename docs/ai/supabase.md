# Supabase Foundation — Ninho

## Status

**Supabase não está adotado no MVP.** A persistência é local e offline-first (`PRODUCT.md` §46, §47; ADR-0002). As skills `supabase` e `supabase-postgres-best-practices` foram trazidas de outro projeto e ficam disponíveis somente para uso futuro, com banco próprio e decisão registrada em ADR (ADR-0003).

Nenhum MCP Supabase, URL de projeto, `project_ref` ou credencial é versionado neste repositório. O `project_ref` de outro projeto **não** pode ser reaproveitado.

## Quando adotar

A adoção depende de decisão explícita do owner e de novo ADR. Antes disso:

1. Definir o ambiente de desenvolvimento e o projeto Supabase próprio.
2. Decidir o escopo do MCP (somente leitura por padrão) e registrar a decisão.
3. Versionar migrations em `supabase/migrations/`; nunca executar SQL direto em produção.
4. Detalhar o conteúdo da migration (tabelas, enums, políticas RLS, grants, triggers, impactos) e obter review/aprovação explícita.
5. Aplicar em ordem, um ambiente de cada vez, verificando o resultado após cada aplicação.
6. Ações destrutivas e mudanças de auth/config exigem confirmação separada.

## Fluxo de migração remota (quando houver banco)

- Detalhar a migration ao owner antes de executá-la — nunca aplicar primeiro e relatar depois.
- Preferir local/dev antes de qualquer outro ambiente; executar Supabase advisors depois de aplicar.
- RLS habilitado em toda tabela exposta; políticas com predicados de posse (`auth.uid()`), não apenas `TO authenticated`.
- Políticas de UPDATE incluem `USING` e `WITH CHECK`.
- Grants por menor privilégio; evitar `SECURITY DEFINER`.
- Nunca usar `service_role` no aplicativo Flutter. Chaves públicas, se usadas, ficam em config local/segura e nunca são secretas por definição.
- Se uma chave vazar em chat/log, rotacionar no dashboard — decisão do usuário.

## Modelo de dados do MVP (local)

Entidades conforme `PRODUCT.md` §11. Hoje vivem na persistência local, atrás de repositórios; amanhã podem virar tabelas remotas sem alterar a apresentação.

| Entidade | Campos (`PRODUCT.md` §11) | Observação |
| --- | --- | --- |
| `User` | `id`, `name`, `email`, `role`, `createdAt`, `updatedAt` | `role`: `child`, `guardian`, `professional` (profissional inativo no MVP) |
| `ChildProfile` | `id`, `name`, `birthDate`, `avatar`, `createdAt`, `updatedAt` | sem campos médicos |
| `UserPreferences` | `soundEnabled`, `animationMode`, `feedbackMode`, `contrastMode`, `fontScale` | preferências sensoriais |
| `Activity` | `id`, `title`, `description`, `category`, `difficulty`, `estimatedMinutes`, `objective`, `instructions`, `isFavorite` | categorias em `PRODUCT.md` §11.4 |
| `ActivitySession` | `id`, `activityId`, `startedAt`, `completedAt`, `duration`, `attempts`, `correctAnswers`, `totalQuestions`, `completed` | registro de participação, não avaliação clínica |
| `Routine` | `id`, `name`, `description`, `isActive`, `createdAt`, `updatedAt` | pertence ao responsável/perfil |
| `RoutineItem` | `id`, `routineId`, `title`, `description`, `icon`, `order`, `completed`, `completedAt` | etapa visual da rotina |
| `Achievement` | `id`, `title`, `description`, `icon`, `unlockedAt` | conquista por participação, sem ranking |

### Guardrails de dados

- Nenhum campo de diagnóstico, grau de TEA, histórico médico, documento clínico ou evolução terapêutica (`PRODUCT.md` §4, §45).
- Dados da criança são controlados pelo responsável; excluir dados é requisito de privacidade.
- Nada de inferência clínica a partir de sessões, tempo de uso ou acertos.
- Métricas de progresso são de participação — "Atividades realizadas", nunca "Nível de TEA" (`PRODUCT.md` §29).
- A transição futura é `Local Data → Repository → Remote Data Source` (`PRODUCT.md` §46), sem reescrever `views/` nem o contrato dos `viewmodels/` — a mudança fica dentro de `models/` (ADR-0001, ADR-0002).

## Checklist de adoção

1. ADR aprovado com escopo, ambiente e política de MCP.
2. `.env.example` documentando apenas o contrato público; valores reais fora do repositório.
3. Migrations revisadas quanto a RLS, grants, campos sensíveis e LGPD.
4. Repositórios locais existentes e testados com fakes antes de plugar a fonte remota.
5. Nenhuma chave secreta no cliente Flutter; nenhuma migration aplicada sem aprovação.
