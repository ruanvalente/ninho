# ADR-0003: MCP do Supabase adiado até existir banco próprio

## Status

Accepted

## Date

2026-11-24

## Context

As skills `supabase` e `supabase-postgres-best-practices` foram trazidas de `workspace/acolhe-para` para o Ninho, conforme pedido do owner. Naquele projeto o MCP aponta para um `project_ref` específico com `read_only=false`. O Ninho não tem banco, credenciais, dependência do Supabase, `.env` ou referência a projeto próprio em `PRODUCT.md` — e o MVP é local-first/offline-first (ADR-0002). Reaproveitar o `project_ref` de outro repositório conectaria este projeto a dados que não são seus.

## Decision

O MCP do Supabase **não é configurado** neste momento. Nenhum `opencode.json` com URL de Supabase é versionado. As skills permanecem disponíveis para uso futuro, mas o catálogo (`docs/ai/README.md`) e a política (`docs/ai/security.md`) deixam claro que não devem ser usadas contra projeto alheio.

Quando um banco próprio existir, a decisão sobre escopo do MCP (somente leitura por padrão, ambiente de desenvolvimento) volta à discussão e virá novo ADR, seguido de revisão de migrations e RLS.

## Alternatives Considered

### Copiar a configuração do outro projeto

- Prós: funcionaria imediatamente.
- Contras: apontaria para banco de outro domínio; risco de leitura indevida e confusão de contexto.
- Rejeitado: viola isolamento entre projetos e privacidade.

### Adicionar template com placeholder

- Prós: deixa o caminho preparado.
- Contras: config inativa gera falsa impressão de que há banco; exigiria decisão de escopo ainda não tomada.
- Rejeitado: será revisitado quando o banco existir.

## Consequences

- Nenhuma URL, chave ou `project_ref` de Supabase é versionado neste repo.
- Toda mudança de schema, quando houver banco, passa por migration versionada e aprovada — nunca por SQL ad hoc via MCP.
- Dados de crianças e LGPD continuam fora de serviços remotos enquanto não houver decisão explícita (`PRODUCT.md` §45).
