# ADR-0001: Arquitetura MVVM no Flutter

## Status

Accepted — substitui a decisão anterior de módulos feature-first.

## Date

2026-11-24

## Context

O Ninho é um aplicativo mobile com onboarding, autenticação, perfil da criança, atividades, rotina, progresso, conquistas, conteúdos, ajustes e home. O ciclo de vida é orientado a tela: cada tela carrega estado, reage a ações do usuário e atualiza a interface sem reconstruir o restante do aplicativo.

`PRODUCT.md` §7.1 e §7.2 registram a sugestão inicial **feature-first**. Em 2026-11-24 o owner decidiu explicitamente por **MVVM**, por ser um app mobile. Pela ordem de precedência em `AGENTS.md` ("intenção explícita do usuário → segurança → ... → `PRODUCT.md`"), esta decisão prevalece. `PRODUCT.md` continua sendo a fonte de produto; a estrutura de `lib/` passa a ser definida por este ADR e por `docs/architecture/`.

## Decision

Organizar `lib/` por **camadas MVVM**, e não por módulos de feature:

```text
lib/
├── app/                 # casca da aplicação
│   ├── app.dart
│   ├── router/
│   └── theme/
├── core/                # primitivos compartilhados, sem regra de negócio
│   ├── accessibility/
│   ├── constants/
│   ├── design_system/
│   ├── storage/
│   └── utils/
├── models/              # MODEL — dados e regras
│   ├── entities/        # entidades do PRODUCT.md §11
│   ├── repositories/    # contratos + implementação local
│   └── datasources/     # fonte de persistência local
├── viewmodels/          # VIEWMODEL — estado e ações da tela
└── views/               # VIEW — telas e widgets
    ├── screens/
    └── widgets/
```

Fluxo de dados:

```text
View (evento do usuário)
  → ViewModel (ação, chama repositório)
  → Model (entidades, regras, persistência)
  → ViewModel (novo estado notificado)
  → View (rebuild)
```

Regras das camadas:

- **View** (`views/`): apenas renderiza estado e encaminha eventos. Não chama repositório, não calcula regra de negócio e não decide navegação complexa. Recebe estado e callbacks do ViewModel.
- **ViewModel** (`viewmodels/`): dono do estado da tela ou fluxo; expõe estado observável (notifier/stream), interpreta ações do usuário e chama repositórios do Model. Não conhece widgets nem `BuildContext`. Um ViewModel por tela/fluxo, não por entidade.
- **Model** (`models/`): entidades, contratos e implementações de repositório, fontes de dados e regras puras. Dart sem dependência de Flutter sempre que possível.
- **Core** (`core/`): somente primitivos reutilizados de fato e sem regra de negócio — design system, helpers de storage, acessibilidade, constantes e utils.
- **App** (`app/`): inicialização, tema, roteamento e wiring de dependências.
- Diretórios vazios não são criados antecipadamente: uma área do produto pode ocupar vários ViewModels e Views.

O mecanismo concreto de notificação de estado (por exemplo `ChangeNotifier` ou `ValueNotifier` do próprio SDK, ou outra biblioteca) é escolhido na fase técnica. **Nenhuma dependência é adicionada sem aprovação explícita.**

## Alternatives Considered

### Módulos feature-first (`features/<feature>/data|domain|presentation`)

- Prós: agrupa tudo de uma área em um lugar; facilita entrega por feature.
- Contras: duplica camadas dentro de cada feature e não reflete o ciclo de vida de telas mobile.
- Rejeitado nesta revisão: decisão explícita do owner por MVVM.

### Clean Architecture com casos de uso explícitos

- Prós: limites rígidos e ótima testabilidade.
- Contras: mais camadas e indireção do que o MVP precisa.
- Rejeitado por agora: o Model MVVM já guarda entidades, repositórios e regras; casos de uso podem ser extraídos depois se uma regra ficar complexa.

### MVC com controller acionando widgets diretamente

- Prós: simples.
- Contras: acopla lógica à árvore de widgets e dificulta testar estado sem renderizar.
- Rejeitado: conflita com `PRODUCT.md` §7.1 (estado desacoplado da UI).

## Consequences

- Toda mudança começa pela pergunta "é View, ViewModel ou Model?"; a camada define onde o código vive.
- Revisões verificam: nenhum repositório em `views/`, nenhum widget ou `BuildContext` em `viewmodels/`, nenhuma regra de UI em `models/`.
- Testes: unitários para regras em `models/` e para estado/ações em `viewmodels/`; widget tests para `views/`.
- A transição futura `Local Data → Repository → Remote Data Source` acontece dentro de `models/`, sem tocar `views/` e sem mudar o contrato dos `viewmodels/` (`PRODUCT.md` §46, ADR-0002).
- ADRs e docs de arquitetura passam a falar em camadas MVVM. `PRODUCT.md` §7 é documento histórico de produto e não define mais a estrutura de pastas.
