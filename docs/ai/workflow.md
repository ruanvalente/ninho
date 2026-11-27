# Fluxo de Trabalho para Agentes de IA

Sequência padrão de gates para qualquer tarefa não trivial neste repositório. Tarefas pequenas e óbvias podem compactar gates, mas não pular Context, Segurança e Validação. Política de segurança: [`security.md`](security.md).

## Gates de aprovação do usuário

Válidos para **toda** mudança ou correção de bug. Estes gates não podem ser compactados:

1. **Análise** — investigar código, `PRODUCT.md`, `DESIGN.md`, docs e skills necessárias. Não criar branch nem tocar em arquivos de implementação.
2. **Proposta** — apresentar solução, arquivos afetados, riscos e critérios de aceite. Parar e aguardar autorização explícita do usuário.
3. **Bug primeiro** — se for bug fix (regressão ou comportamento incorreto), registrar a issue **antes** de qualquer branch ou código. O título começa com um prefixo em maiúsculas que identifica o tipo de trabalho, seguido de `:` e de um resumo curto (ver [Prefixos de títulos de issues](#prefixos-de-títulos-de-issues)). A issue também passa pela revisão do usuário.
4. **Branch e implementação** — após a autorização, criar branch com nome condizente (`fix/issue-<n>-<slug>` ou `feat/issue-<n>-<slug>`) quando houver repositório Git, e implementar somente o escopo aprovado.
5. **Revisão da implementação** — ao concluir, incluindo os gates de *Validation* abaixo, devolver o trabalho ao usuário. Não commitar, fazer push nem abrir PR neste ponto.
6. **Commit, PR e fechamento** — somente após o feedback de aprovação da revisão: commit com mensagem detalhada e objetiva, PR e fechamento da issue relacionada explicando o que foi entregue.
7. Push e deploy continuam exigindo confirmação explícita e separada (ver `security.md`).

Os gates abaixo complementam este fluxo: *Context* + *Analysis* correspondem ao passo 1, *Planning* ao passo 2, e *Implementation* a *Documentation* aos passos 4 e 5.

> **Estado atual:** repositório Git ativo com remote `origin`. Features são integradas em `develop`; releases são publicadas a partir de `main`. Os gates de branch, commit, PR e push se aplicam normalmente e continuam exigindo autorização explícita onde indicado.

## Prefixos de títulos de issues

| Prefixo | Tipo de trabalho |
| --- | --- |
| `BUG` | Regressão ou comportamento incorreto |
| `FEAT` | Nova funcionalidade |
| `REFACTOR` | Mudança interna sem alteração de comportamento |
| `CI` | Pipeline, build ou automação |
| `DOC` | Documentação |
| `TEST` | Testes |

Exemplo: `BUG: Resultado da atividade exibe tempo zerado`.

Os labels do tracker (`bug`, `P1`, etc.) continuam sendo usados normalmente: o prefixo não os substitui.

## 1. Context

Obter fatos antes de planejar.

- Ler `AGENTS.md`, `PRODUCT.md` e `DESIGN.md` conforme a natureza da tarefa.
- Consultar `docs/architecture/`, `docs/adr/` e `docs/design/` quando a mudança tocar estrutura, modelo de dados ou interface.
- Usar as skills e MCPs disponíveis **sempre que a tarefa se beneficiar deles**: carregar apenas as skills relevantes (catálogo em [`README.md`](README.md) e [`flutter-skills.md`](flutter-skills.md)); consultar Context7 para dúvidas de APIs Flutter/Dart. Registrar no plano quais skills/MCPs foram usados — ou por que não foram necessários.
- Verificar `git status --short` quando houver repositório Git, para não sobrescrever trabalho do usuário.

**Saída:** entendimento do estado real, com caminhos de arquivo.

## 2. Analysis

- Identificar a camada MVVM afetada: `lib/views/` (View), `lib/viewmodels/` (ViewModel) ou `lib/models/` (Model), conforme [ADR-0001](../adr/0001-mvvm-architecture.md).
- Procurar abstrações e componentes existentes em `lib/core/` antes de criar novos.
- Identificar a fronteira View ↔ ViewModel ↔ Model e onde a regra de negócio deve viver.
- Listar estados de UI afetados: loading, empty, error e, quando houver autenticação remota, unauthorized/forbidden.
- Listar riscos: dados de crianças, LGPD, inferência clínica acidental, estimulação excessiva e acessibilidade.

**Saída:** camada MVVM, convenções reutilizáveis e riscos de privacidade.

## 3. Planning

- Tela/fluxo novo ou mudança não trivial → plano curto, com escopo e não-escopo explícitos.
- Critérios de aceite em formato BDD para fluxos críticos (ex.: executar atividade, concluir etapa da rotina, alterar preferência sensorial).
- **Parar e perguntar** se houver: segredos, escrita/configuração de MCP, push, deploy, produção, nova dependência/skill ou exclusão de arquivos do usuário.
- Decisões estruturais duráveis viram ADR em `docs/adr/` (usar skill `documentation-and-adrs`).

**Saída:** plano pequeno, com escopo e não-escopo explícitos.

## 4. Implementation

- Mudanças incrementais, focadas, na camada MVVM correta.
- Seguir o estilo existente do arquivo; não introduzir formatter sem aprovação.
- Não tocar em arquivos não relacionados, não criar diretórios vazios, não duplicar regras entre camadas.
- Widgets ficam em `views/`; estado e ações em `viewmodels/`; entidades, regras e repositórios em `models/`. Primitivos sem regra de negócio em `core/design_system/`.
- View não chama repositório; ViewModel não importa widgets nem `BuildContext`; Model não importa View/ViewModel.
- Nunca coletar dados médicos desnecessários; nunca transformar participação em diagnóstico, evolução clínica ou ranking (`PRODUCT.md` §4, §29, §43).
- Animações e sons respeitam as preferências sensoriais (`PRODUCT.md` §20, §36) e a regra de baixa estimulação (`PRODUCT.md` §6.3).

## 5. Tests

- Usar o framework configurado: `flutter test` (unitários e de widget).
- Preferir testes de comportamento do usuário, não detalhes de implementação.
- Cobrir regras de progresso, duração, rotina, conquistas e preferências em `models/`, estado/ações dos ViewModels com repositórios falsos e os widgets do Design System em `views/` (`PRODUCT.md` §48, ADR-0001).
- Não adicionar frameworks nem trocar o existente sem aprovação explícita.

## 6. Code Review

Use revisores read-only quando fizer sentido (por exemplo, um subagente `general`/`explore` com prompt específico). Foque em: privacidade infantil, linguagem não clínica, acessibilidade, baixa estimulação e identidade visual.

### Checklist obrigatório nos prompts dos subagentes

Sempre que um subagent for chamado neste gate, incluir explicitamente a verificação de:

- **Comentários desnecessários** — remover comentários que apenas repetem o código, explicam o óbvio, descrevem código morto ou contrariam a política abaixo.
- **`try/catch` redundante** — manter apenas blocos que mapeiam erros para mensagens humanas, aplicam fallback legítimo ou evitam vazamento de detalhes; remover `catch` vazio, genérico ou que esconde falhas reais.
- **Legibilidade e manutenibilidade** — sinalizar funções longas, nomes vagos, aninhamento excessivo, duplicação, flags booleanas obscuras e oportunidades de early return ou helper puro. A sugestão deve ser concreta e tornar o código mais simples.

O prompt também deve exigir achados acionáveis com severidade, `arquivo:linha` e correção proposta, além de registrar explicitamente quando não há problemas. Não pedir aos subagentes que alterem arquivos, façam commit ou deploy.

### Skills carregadas no momento da revisão

- `code-review-excellence` para o ritual e priorização de findings.
- `multi-reviewer-patterns` quando mais de um subagent for usado.
- `flutter-improving-accessibility` ou `accessibility-review` para acessibilidade; uma só por revisão, conforme a necessidade.
- `flutter-theming-apps` e `design-system-patterns` para mudanças visuais.
- Skills de segurança/privacidade quando o diff tocar dados do perfil da criança ou preferências.

Se nenhuma skill instalada cobrir a necessidade, usar o `find-skills` (`npx skills find <termo>`) para localizar uma opção e avaliar reputação/contagem de instalações antes de recomendar. Instalar skill nova exige confirmação explícita.

### Política de comentários

- Comentários devem existir apenas como cabeçalho no início de arquivos quando agregam contexto e como docblock objetivo logo acima de funções, classes, widgets e unidades equivalentes.
- Evitar comentários inline, explicações redundantes e comentários que descrevem mudanças passadas.
- Texto dos comentários **em inglês**, mesmo com documentação em português brasileiro.
- Comentários explicam **por quê** ou **qual contrato** a unidade cumpre; o **como** fica evidente no código.

Corrigir findings reais antes de avançar. Se o diff estiver correto, registrar isso — não inventar problemas.

## 7. Validation

Executar os gates disponíveis e reportar resultados:

```sh
flutter analyze
flutter test
flutter build apk    # quando aplicável
```

Se algum gate falhar, corrigir ou reportar o bloqueio. Não desabilitar lint/test para "passar".

## 8. Documentation

- Atualizar docs afetados no mesmo trabalho (`README.md`, `docs/architecture/`, ADRs, `docs/design/`).
- `README.md` é a visão pública do projeto: atualize-o quando houver nova tela/rota/feature, mudança de comando/dependência/SDK, mudança de arquitetura/persistência/autenticação, nova release ou mudança nos limites de produto/privacidade. Use a seção "Manutenção deste README" como checklist.
- Verificar drift: quando o código mudou depois do doc, o doc está desatualizado.
- Preservar histórico de ADRs: nunca reescrever entradas antigas.

## Definition of Done

- [ ] Requisito implementado na camada MVVM correta (View, ViewModel ou Model)
- [ ] Responsividade mobile-first verificada
- [ ] Estados de loading, empty e error definidos
- [ ] Nenhuma linguagem ou inferência clínica; sem ranking ou comparação
- [ ] Dados de crianças e LGPD preservados
- [ ] Preferências sensoriais respeitadas (sons, animações, contraste, texto)
- [ ] Acessibilidade revisada (WCAG 2.2 AA)
- [ ] Gates disponíveis passando
- [ ] Segurança revisada conforme `security.md`
- [ ] Documentação atualizada
- [ ] Nenhum push, commit ou deploy automático
