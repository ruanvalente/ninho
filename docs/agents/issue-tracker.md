# Issue tracker

O diretório do Ninho **ainda não é um repositório Git**. Quando o remote for definido, este documento passa a valer integralmente; até lá, registre bugs e tarefas no tracker escolhido pelo usuário, seguindo os prefixos de `docs/ai/workflow.md`.

## Convenções (quando houver repositório Git)

- Use o `gh` CLI para todas as operações no GitHub Issues.
- **Criar issue**: `gh issue create --title "..." --body "..."` (use heredoc para corpos com múltiplas linhas). Títulos e corpos de issues e PRs seguem a convenção definida em `docs/ai/workflow.md`, incluindo o prefixo de tipo (`BUG`, `FEAT`, `REFACTOR`, `CI`, `DOC`, `TEST`).
- **Ler issue**: `gh issue view <numero> --json number,title,body,labels,comments`.
- **Listar issues**: `gh issue list --state open --json number,title,labels --jq '.[] | {number, title, labels: [.labels[].name]}'`, com filtros `--label` e `--state` conforme necessário.
- **Sub-issue**: `gh issue create --parent <pai> ...` ou `gh issue edit <pai> --add-sub-issue <filha>` (`gh` 2.94+). Sem sub-issues, coloque `Part of #<pai>` no topo da issue filha.
- **Dependências**: `gh issue create --blocked-by <n>,<n> ...` ou `gh issue edit <filha> --add-blocked-by <bloqueador>` (`gh` 2.94+). Sem dependências nativas, registre `Blocked by: #<n>` no topo da issue filha.
- **Comentar**: `gh issue comment <numero> --body "..."`.
- **Labels**: `gh issue edit <numero> --add-label "..."` / `--remove-label "..."`. Criar label ausente só após aprovação explícita e quando nenhuma existente representar o trabalho.
- **Fechar**: publique a explicação com `gh issue comment` e depois `gh issue close <numero>`.

## Regras

- Crie issues **apenas no repositório do usuário**. Antes da primeira criação, confirme o destino com `gh repo view --json nameWithOwner`; nunca abra issues em repos de terceiros usados apenas como origem de ferramentas ou skills.
- Não crie label, branch, commit ou PR por iniciativa própria — `docs/ai/security.md` exige confirmação explícita.
- Bug fix segue o gate 3 de `docs/ai/workflow.md`: registrar o bug antes de qualquer código.
