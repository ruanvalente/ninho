# Ninho — Plano de Issues, De/Para Stitch e Prioridades

> **Projeto Stitch:** `2763921125996500636` (Ninho)  
> **Design System Stitch:** `assets/a532f888281a4440a8f147204d6f508c` — Serene Nest  
> **Fontes:** `PRODUCT.md`, `DESIGN.md`, `docs/ai/workflow.md`, Stitch MCP (`get_project`, `list_screens`, `list_design_systems`)  
> **Atualizado em:** 2026-11-24

## 1. Objetivo

Servir como blueprint de implementação Flutter (MVVM) para o MVP do Ninho, fazendo o de/para entre:

- telas planejadas no produto;
- telas existentes no projeto Stitch `2763921125996500636`;
- issues a criar no tracker quando o repositório/fluxo de issues estiver ativo.

O Ninho **não** diagnostica, não classifica TEA, não substitui profissionais e não promete tratamento/cura (`PRODUCT.md` §4). Toda copy e UI devem seguir `DESIGN.md` (Serene Nest) e baixa estimulação.

## 2. Padrão de prioridades (workflow)

O workflow (`docs/ai/workflow.md`) usa labels de tracker como `bug`, `P1` etc. Para este plano, adotar:

| Prioridade | Significado | Critério |
| --- | --- | --- |
| **P0** | Bloqueador / fundação | Sem isso, o app não inicia ou não permite acesso seguro ao fluxo principal. |
| **P1** | MVP crítico | Fluxo principal da criança/responsável; necessário para validar o MVP. |
| **P2** | MVP importante | Completa experiência MVP, estados, configurações e conteúdo. |
| **P3** | Pós-MVP / expansão | Recursos valiosos, mas fora do fluxo mínimo inicial ou dependentes de decisão de produto/dados. |

> Labels finais devem ser confirmadas no tracker real (`docs/agents/issue-tracker.md` exige confirmação antes de criar labels ausentes).

## 3. Validação do DESIGN.md x Stitch

| Item | Status | Evidência |
| --- | --- | --- |
| Frontmatter tokens (cores, tipografia, radius, spacing) | **Alinhado** | `DESIGN.md` local corresponde ao `designTheme.designMd` retornado pelo Stitch para o projeto `2763921125996500636`. |
| Nome do design system | **Alinhado** | `Serene Nest` em ambos. |
| Fonte | **Alinhado** | Plus Jakarta Sans, pesos 400/600/700. |
| Cor custom/primária | **Alinhado** | `customColor: #0f766e`; primary `#005c55`, primary-container `#0f766e`. |
| Princípios de marca/acessibilidade | **Alinhado** | Baixa estimulação, previsibilidade, WCAG AA/AAA para superfícies legíveis, hit area mínima 52px/48px. |
| Design System publicado no Stitch | **Alinhado** | `list_design_systems` retorna `Serene Nest` (`assets/a532f888281a4440a8f147204d6f508c`, version 1). |

**Observação:** O `DESIGN.md` local e o Stitch estão semanticamente alinhados. Se houver divergência futura, atualizar `DESIGN.md` somente após confirmação explícita e registrar no `docs/design/stitch-reconciliation.md` (a criar quando houver reconciliação formal).

## 4. Inventário de telas no Stitch

| # | Tela (Stitch) | Screen ID | Tipo | Mapeamento no plano |
| --- | --- | --- | --- | --- |
| 1 | Splash — Ninho | `65e76fc22e2f41fb90b4cee1a6469fb0` | MVP | Splash / entrada |
| 2 | Onboarding 1 — Um espaço para você | `5440c26bf986410e8b0d83246dabb317` | MVP | Onboarding atividades |
| 3 | Onboarding 2 — Sua rotina visual | `97716949d20546daace4a983c5408ec1` | MVP | Onboarding rotina |
| 4 | Onboarding 3 — Seu progresso | `1cb44d333a994a79921f0724450929e1` | MVP | Onboarding progresso |
| 5 | Seleção de Perfil | `1d997248714448cdba4947dbe954549a` | MVP | Quem está usando |
| 6 | Login — Entrar no Ninho | `bd6cb004e3aa49c7be5abfba996ca256` | MVP | Login |
| 7 | Cadastro — Criar Conta | `49f3983dc91e45ebacd4aabe495e779f` | MVP | Cadastro responsável/conta |
| 8 | Cadastro — Perfil da Criança | `091c1b287caf4f3bbbbe4685be7767f6` | MVP | Perfil da criança (setup) |
| 9 | Preferências Sensoriais | `1280ab4e177b4f228ff2a92861d5e23c` | MVP | Preferências sensoriais (setup) |
| 10 | Home — Criança | `ccfadbc7a7e64241bc8ce76c4822eff0` | MVP | Home criança |
| 11 | Home — Responsável | `6537bd2fc96846e3b1f81d84e09faa7d` | MVP | Home responsável |
| 12 | Atividades — Catálogo | `dce13bc9df8f4881ade1b6a017f90f3a` | MVP | Biblioteca de atividades |
| 13 | Execução da Atividade — Encontre os Pares | `a2d9b34a493d407bbe26edd900b35d66` | MVP | Execução da atividade |
| 14 | Celebração Serena — Atividade Concluída | `f285bb8883734d03a10cb8f64adc3962` | MVP | Resultado / conclusão |
| 15 | Minha Rotina Visual | `49c62928bc194b28b36950d455342f5d` | MVP | Minha rotina |
| 16 | Progresso e Conquistas — Responsável | `91f8ca43f63048e9a893c5026d326d39` | MVP | Progresso responsável + conquistas |
| 17 | Perfil e Configurações — Família | `0a082519c98847b3a43fed1bab7b3cdf` | MVP | Perfil/configurações/sair |
| 18 | Edição de Preferências Sensoriais — Criança | `cdd17d6722f54aa780eb1a0497280bae` | MVP | Acessibilidade/preferências em perfil |
| 19 | Espaço de Calma — Autorregulação Imediata | `1b43bb0e293d4436b61cab64351da2d0` | Extensão | Regulação emocional / calma |
| 20 | Guia de Respiração — Bolha Serena | `0126ac598c0345bd9834fe7103c32baa` | Extensão | Ferramenta de calma |
| 21 | Pós-Desescalada & Acolhimento Afetivo | `d87d0a642b5f42df9adaaa4f8f082313` | Extensão | Pós-crise / acolhimento |
| 22 | Cartão PECS em Tela Cheia — Naninha Azul | `e3eb6b2e34e64e898f77020a86f60834` | Extensão | Comunicação alternativa |
| 23 | Apoios de Comunicação — Lucas | `3c14e574744a414aa46fbc6bddbea21e` | Extensão | Comunicação alternativa |
| 24 | Adicionar Cartão PECS — Lucas | `4037c6bd27d440768dc5c1ffdf914867` | Extensão | Gestão PECS |
| 25 | Hiperfocos & Interesses — Lucas | `6141c4f833454bae9c7e6ae599501b4b` | Extensão | Perfil/interesses |
| 26 | Novo Hiperfoco — Lucas | `8bf6ee7080d94605a3310638446e8ee1` | Extensão | Perfil/interesses |
| 27 | Relatório Clínico de Crises e Desescaladas | `d17ae1dec71a483d8efd969ea245118a` | Extensão sensível | Relatório para especialista |
| 28 | Prévia Completa do PDF — Relatório Clínico | `1a63624b6bb448bfb878e9c523330cfe` | Extensão sensível | Exportação PDF |
| 29 | Exportar Relatório Clínico Consolidado em PDF | `6f054b20ad3d4e298f8280e995a01d59` | Extensão sensível | Exportação PDF |
| 30 | Compartilhar com Especialistas — Ninho | `9f1916af12574b179b0ad9876989d849` | Extensão sensível | Compartilhamento controlado |
| 31 | Ilustração (asset) | `cf4a443764114d3ca0ab8a75f02bd84f` | Asset | Asset visual; não é tela de fluxo |

## 5. De/Para: Plano original x Stitch

| Item do plano original | Stitch | Status | Ação |
| --- | --- | --- | --- |
| Splash | Splash — Ninho (`65e76fc2...`) | Coberto | Implementar como **P0**. |
| Onboarding 1-3 | Onboarding 1/2/3 (`5440c26b...`, `97716949...`, `1cb44d33...`) | Coberto | P0. |
| Seleção de perfil | Seleção de Perfil (`1d997248...`) | Coberto | P0; "Profissional: Em breve". |
| Login | Login — Entrar no Ninho (`bd6cb004...`) | Coberto | **P0** (primeira implementação junto com Splash). |
| Cadastro | Cadastro — Criar Conta (`49f3983d...`) | Coberto | P0. |
| Perfil da criança | Cadastro — Perfil da Criança (`091c1b28...`) | Coberto | P0. |
| Preferências sensoriais (setup) | Preferências Sensoriais (`1280ab4e...`) | Coberto | P0. |
| Home criança | Home — Criança (`ccfadbc7...`) | Coberto | P1. |
| Home responsável | Home — Responsável (`6537bd2f...`) | Coberto | P1. |
| Biblioteca de atividades | Atividades — Catálogo (`dce13bc9...`) | Coberto | P1. |
| Detalhes da atividade | Detalhes da Atividade — Encontre os Pares (`3aa685fbc70d40d0a8d257ac74d6e4e8`) | **Coberto** | P1; tela criada no Stitch. |
| Execução da atividade | Execução da Atividade — Encontre os Pares (`a2d9b34a...`) | Coberto (exemplo) | P1; generalizar componente de execução. |
| Resultado | Celebração Serena — Atividade Concluída (`f285bb88...`) | Coberto (nome diferente) | P1; manter tom não clínico. |
| Minha rotina | Minha Rotina Visual (`49c62928...`) | Coberto | P1. |
| Criar rotina | Criar rotina — Responsável (`5c6b672eac154e6faed65b835b65f5a8`) | **Coberto** | P1; tela criada no Stitch. |
| Progresso criança | Meu progresso — Criança (`29ac41e08b134ae09287514375631748`) | **Coberto** | P1; tela criada no Stitch. |
| Progresso responsável | Progresso e Conquistas — Responsável (`91f8ca43...`) | Coberto (combinado) | P1; separar conquistas se necessário. |
| Conquistas | Minhas Conquistas — Criança (`325087b767ca40b8964257f8709cc2e2`); combinada também no Progresso responsável | **Coberto** | P2; tela dedicada criada no Stitch. |
| Conteúdos para responsáveis | Conteúdos para você (`c3578052e7dc49a99409d805f1e1fce8`) | **Coberto** | P2; tela criada no Stitch. |
| Detalhes do conteúdo | Entendendo rotinas visuais — Conteúdo Educativo (`a6dc6d3eef9b412485e7cfe6ab9c9ea0`) | **Coberto** | P2; tela criada no Stitch. |
| Perfil | Perfil e Configurações — Família (`0a082519...`) | Coberto | P1. |
| Perfil da criança (edição) | Parcial em Perfil/Configurações | **Parcial** | P2; definir entrada de edição. |
| Acessibilidade | Edição de Preferências Sensoriais — Criança (`cdd17d67...`) | Parcial | P1; incluir todas preferências do `PRODUCT.md` §20. |
| Notificações | Configurações de Notificações (`18ea5e5ccc0f435983ce812bcd982524`) | **Coberto** | P2; tela criada no Stitch. |
| Empty states (atividades/rotina/conquistas) | Biblioteca de Atividades — Ninho (`60a19c2334914cc0934cdff8e230151d`), Minha rotina — Estado Vazio (`9e343c73944c4b3fbaca46358fcddf7c`), Minhas Conquistas — Estado Vazio (`9451c76b72bc46858fb5ade3ae72cd71`) | **Coberto** | P2; estados vazios criados no Stitch. |
| Erro genérico/carregamento | Algo não deu certo — Ninho (`657629b3699547c2a3b7150d0153e618`) | **Coberto** | P1; estado de erro criado no Stitch. |
| Modal sair da atividade | Modal — Sair da atividade? (`c6765547147c4dea9b191b009d638d68`) | **Coberto** | P1; modal criado no Stitch. |
| Logout | Ação em Perfil/Configurações | **Parcial** | **P0** junto com Login (auth completa). |

## 6. Telas no Stitch não previstas no plano original (avaliar)

| Tela Stitch | Screen ID | Recomendação | Prioridade | Observação |
| --- | --- | --- | --- | --- |
| Espaço de Calma — Autorregulação Imediata | `1b43bb0e...` | Incluir como extensão MVP+ | P2 | Alinha com acessibilidade/regulação; sem promessa clínica. |
| Guia de Respiração — Bolha Serena | `0126ac59...` | Incluir | P2 | Baixa estimulação; animação opcional/respeitar preferências. |
| Pós-Desescalada & Acolhimento Afetivo | `d87d0a64...` | Incluir com cuidado | P3 | Linguagem deve ser acolhedora, não clínica; validar com `PRODUCT.md`. |
| Apoios de Comunicação — Lucas | `3c14e574...` | Backlog/P3 | P3 | Requer modelo de conteúdo e governança. |
| Cartão PECS em Tela Cheia — Naninha Azul | `e3eb6b2e...` | Backlog/P3 | P3 | PECS/comunicação alternativa: validar escopo e propriedade de conteúdo. |
| Adicionar Cartão PECS — Lucas | `4037c6bd...` | Backlog/P3 | P3 | CRUD de cartões; depende de decisão de produto. |
| Hiperfocos & Interesses — Lucas | `6141c4f8...` | Backlog/P3 | P3 | Pode ser valioso, mas não está no MVP original; exige cuidado com rotulagem. |
| Novo Hiperfoco — Lucas | `8bf6ee70...` | Backlog/P3 | P3 | Idem acima. |
| Relatório Clínico de Crises e Desescaladas | `d17ae1de...` | **Revisão de produto necessária** | P3 | Nome/copy "clínico" conflita com regra de não-clínico; renomear para "registro de apoio" se entrar. |
| Prévia Completa do PDF — Relatório Clínico | `1a63624b...` | **Revisão de produto necessária** | P3 | Exportação sensível; LGPD, consentimento, minimização. |
| Exportar Relatório Clínico Consolidado em PDF | `6f054b20...` | **Revisão de produto necessária** | P3 | Idem. |
| Compartilhar com Especialistas — Ninho | `9f1916af...` | **Revisão de produto necessária** | P3 | Compartilhamento exige controle explícito, auditoria e LGPD. |

## 7. Backlog de issues (proposta)

### P0 — Fundação e acesso (implementar primeiro)

| ID | Tipo | Issue | Critério de aceite (resumo) | Dependências | Stitch |
| --- | --- | --- | --- | --- | --- |
| P0-01 | FEAT | Configurar base Flutter MVVM + Design System Serene Nest | Tema/tokens do `DESIGN.md`, rotas, shell, estrutura `app/core/models/viewmodels/views`. | — | Design System `a532f888...` |
| P0-02 | FEAT | Splash screen | Exibe logo, nome, tagline; transição previsível respeitando preferências de animação. | P0-01 | `65e76fc2...` |
| P0-03 | FEAT | Onboarding 3 etapas + controle de primeiro acesso | 3 telas, skip/continuar, persistência local de conclusão. | P0-01 | `5440c26b...`, `97716949...`, `1cb44d33...` |
| P0-04 | FEAT | Seleção de perfil | Criança/Responsável; Profissional marcado "Em breve" desabilitado/informativo. | P0-03 | `1d997248...` |
| P0-05 | FEAT | Login | E-mail/senha, validação, estados loading/erro, link cadastro/recuperação. | P0-01 | `bd6cb004...` |
| P0-06 | FEAT | Logout | Ação "Sair" com confirmação, limpa sessão local, retorna para login/splash conforme estado. | P0-05, P1-08 | `0a082519...` (ação) |
| P0-07 | FEAT | Cadastro de conta | Nome, e-mail, senha, confirmação, aceite termos/privacidade; sem dados desnecessários. | P0-05 | `49f3983d...` |
| P0-08 | FEAT | Setup perfil da criança | Nome, idade, avatar, interesses; "Configurar depois"; sem dados médicos. | P0-04/P0-07 | `091c1b28...` |
| P0-09 | FEAT | Preferências sensoriais iniciais | Sons, animações, feedback, contraste, tamanho texto; aplicar imediatamente onde possível. | P0-08 | `1280ab4e...` |

### P1 — Fluxo principal MVP

| ID | Tipo | Issue | Critério de aceite (resumo) | Dependências | Stitch |
| --- | --- | --- | --- | --- | --- |
| P1-01 | FEAT | Home criança | Saudação, card rotina, continuar atividade, recomendações, conquistas; estados vazios. | P0-09 | `ccfadbc7...` |
| P1-02 | FEAT | Home responsável | Resumo do dia, atividades recentes, sugestão, acesso rápido. | P0-09 | `6537bd2f...` |
| P1-03 | FEAT | Bottom navigation + shell por perfil | 5 abas com ícone+texto; estado ativo; previsível. | P1-01/P1-02 | — |
| P1-04 | FEAT | Biblioteca de atividades | Busca, filtros, cards com categoria/dificuldade/duração. | P1-03 | `dce13bc9...` |
| P1-05 | FEAT | Detalhes da atividade | Objetivo, como funciona, começar, adicionar à rotina. | P1-04 | **Gap** |
| P1-06 | FEAT | Execução de atividade | UI limpa, foco na tarefa, sem estímulos extras; pausar/sair. | P1-05 | `a2d9b34a...` |
| P1-07 | FEAT | Modal sair da atividade | Confirmação clara; continuar/sair; não perder estado sem aviso. | P1-06 | **Gap** |
| P1-08 | FEAT | Resultado/Celebração Serena | Feedback positivo, métricas simples (tempo/tentativas/acertos) sem avaliação clínica. | P1-06 | `f285bb88...` |
| P1-09 | FEAT | Minha rotina visual | Lista do dia, marcar concluída, progresso visual. | P1-03 | `49c62928...` |
| P1-10 | FEAT | Criar/editar rotina | Nome, etapas, adicionar/editar/remover/reordenar, salvar. | P1-09 | **Gap** |
| P1-11 | FEAT | Progresso criança | Resumo semanal, categorias, sem linguagem clínica. | P1-03 | **Gap** |
| P1-12 | FEAT | Progresso responsável | Cards resumo, categorias, histórico; pode incorporar conquistas. | P1-03 | `91f8ca43...` |
| P1-13 | FEAT | Perfil e configurações | Entrada para perfil criança, acessibilidade, notificações, privacidade, ajuda, sobre, sair. | P1-03 | `0a082519...` |
| P1-14 | FEAT | Acessibilidade/preferências em perfil | Editar preferências sensoriais; aplicar em tempo real. | P1-13 | `cdd17d67...` |
| P1-15 | FEAT | Estados de erro/carregamento globais | Erro com "Tentar novamente"; loading previsível; mensagens humanas pt-BR. | P0-01 | **Gap** |

### P2 — Completar MVP

| ID | Tipo | Issue | Critério de aceite (resumo) | Dependências | Stitch |
| --- | --- | --- | --- | --- | --- |
| P2-01 | FEAT | Conquistas (criança) | Cards positivos, sem ranking/comparação. | P1-11 | Parcial |
| P2-02 | FEAT | Conteúdos para responsáveis | Lista de cards educativos, categoria, tempo de leitura. | P1-13 | **Gap** |
| P2-03 | FEAT | Detalhe de conteúdo | Leitura em blocos, sem parede de texto. | P2-02 | **Gap** |
| P2-04 | FEAT | Notificações/lembretes | Toggles, horário, copy positiva; sem culpa. | P1-13 | **Gap** |
| P2-05 | FEAT | Empty states | Atividades, rotina, conquistas; CTAs claros. | P1-04/P1-09/P2-01 | **Gap** |
| P2-06 | FEAT | Edição de perfil da criança | Editar avatar/nome/idade/interesses. | P1-13 | Parcial |
| P2-07 | FEAT | Espaço de Calma | Entrada rápida, baixa estimulação, saída clara. | P1-03 | `1b43bb0e...` |
| P2-08 | FEAT | Guia de Respiração — Bolha Serena | Animação opcional, respeita reduzir/desativar animações. | P2-07 | `0126ac59...` |

### P3 — Extensões / requer decisão de produto

| ID | Tipo | Issue | Critério de aceite (resumo) | Dependências | Stitch |
| --- | --- | --- | --- | --- | --- |
| P3-01 | FEAT | Pós-desescalada & acolhimento | Copy não clínica; validar necessidade e tom. | P2-07 | `d87d0a64...` |
| P3-02 | FEAT | Apoios de comunicação (PECS) | Modelo de dados, governança de conteúdo, acessibilidade. | P1-13 | `3c14e574...`, `e3eb6b2e...`, `4037c6bd...` |
| P3-03 | FEAT | Hiperfocos & interesses | Cadastro/visualização; cuidado com rotulagem; opt-in. | P1-13 | `6141c4f8...`, `8bf6ee70...` |
| P3-04 | SPIKE | Relatórios/compartilhamento com especialistas | **Requer revisão legal/produto/LGPD**. Renomear "clínico"; definir consentimento, minimização, auditoria, exportação segura. | P1-12 | `d17ae1de...`, `1a63624b...`, `6f054b20...`, `9f1916af...` |

## 8. Ordem de implementação recomendada

1. **P0-01** Base MVVM + tokens Serene Nest.
2. **P0-02** Splash.
3. **P0-05/P0-06/P0-07** Login, Logout, Cadastro (auth mínima). *Atende ao pedido: primeira tela splash e login/logout.*
4. **P0-03/P0-04/P0-08/P0-09** Onboarding e setup.
5. **P1-01..P1-15** Fluxo principal.
6. **P2** Complementos MVP.
7. **P3** Somente após decisão de produto/LGPD.

## 9. Regras para criação de issues no tracker

- Antes de criar issues, confirmar repo destino: `gh repo view --json nameWithOwner`.
- Prefixos de título conforme `docs/ai/workflow.md`: `FEAT: ...`, `BUG: ...`, `DOC: ...` etc.
- Incluir no corpo: contexto (`PRODUCT.md`/`DESIGN.md`), critérios de aceite BDD quando aplicável, camada MVVM afetada, estados de UI, acessibilidade, e referência Stitch (screen ID).
- Não criar labels novas sem confirmação explícita.
- Itens P3 sensíveis (relatórios/compartilhamento) devem ser tratados como **SPIKE/decisão** antes de FEAT.

## 10. Lacunas a resolver no Stitch

Atualizado em 2026-11-24 após criação de telas no Stitch (projeto `2763921125996500636`, Design System Serene Nest `assets/a532f888281a4440a8f147204d6f508c`):

| Gap | Status | Screen ID / Observação |
| --- | --- | --- |
| Detalhes da atividade | **Criado** | `3aa685fbc70d40d0a8d257ac74d6e4e8` — Detalhes da Atividade — Encontre os Pares |
| Criar/editar rotina | **Criado** | `5c6b672eac154e6faed65b835b65f5a8` — Criar rotina — Responsável |
| Progresso criança | **Criado** | `29ac41e08b134ae09287514375631748` — Meu progresso — Criança |
| Conquistas criança | **Criado** | `325087b767ca40b8964257f8709cc2e2` — Minhas Conquistas — Criança |
| Conteúdos lista | **Criado** | `c3578052e7dc49a99409d805f1e1fce8` — Conteúdos para você |
| Conteúdo detalhe | **Criado** | `a6dc6d3eef9b412485e7cfe6ab9c9ea0` — Entendendo rotinas visuais — Conteúdo Educativo |
| Notificações | **Criado** | `18ea5e5ccc0f435983ce812bcd982524` — Configurações de Notificações |
| Empty state — atividades | **Criado** | `60a19c2334914cc0934cdff8e230151d` — Biblioteca de Atividades — Ninho (estado vazio) |
| Empty state — rotina | **Criado** | `9e343c73944c4b3fbaca46358fcddf7c` — Minha rotina — Estado Vazio |
| Empty state — conquistas | **Criado** | `9451c76b72bc46858fb5ade3ae72cd71` — Minhas Conquistas — Estado Vazio |
| Erro genérico | **Criado** | `657629b3699547c2a3b7150d0153e618` — Algo não deu certo — Ninho |
| Modal sair da atividade | **Criado** | `c6765547147c4dea9b191b009d638d68` — Modal — Sair da atividade? |
| Fluxo de logout | **Pendente (decisão de UI)** | Ação em Perfil/Configurações (`0a082519...`); pode ser modal/confirmação. Sem tela dedicada nova. |

> Observação: o Stitch também gerou telas/ilustrações auxiliares durante a geração (assets visuais). Os IDs acima apontam para as telas de fluxo/estado relevantes para implementação.