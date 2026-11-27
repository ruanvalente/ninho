# Ninho — Architecture Overview

## 1. Purpose

O Ninho é um aplicativo mobile de apoio, atividades, rotina e desenvolvimento de habilidades para crianças e adolescentes com TEA, com participação de pais/responsáveis (`PRODUCT.md` §1). É uma ferramenta complementar: não diagnostica, não substitui profissionais e não promete evolução clínica.

Este documento descreve a arquitetura em alto nível. Decisões de produto ficam em `PRODUCT.md` e regras visuais no `DESIGN.md`. A estrutura adotada é **MVVM**, conforme [ADR-0001](../adr/0001-mvvm-architecture.md) — decisão explícita do owner que prevalece sobre a sugestão feature-first de `PRODUCT.md` §7.

## 2. Goals

- Limites claros entre as camadas View, ViewModel e Model (`ADR-0001`).
- Tipagem estrita em Dart e manutenibilidade.
- UI desacoplada das regras de negócio (`PRODUCT.md` §7.1).
- Mobile-first, WCAG 2.2 AA e baixa estimulação (`PRODUCT.md` §44, §6.3).
- Privacidade por padrão: nenhum dado clínico no núcleo do MVP (`PRODUCT.md` §45).
- Offline-first: atividades funcionam sem conexão (`PRODUCT.md` §47).
- Simplicidade de MVP, sem abstrações prematuras.

## 3. Stack atual

| Camada        | Tecnologia                                                                                                      |
| ------------- | --------------------------------------------------------------------------------------------------------------- |
| Framework     | Flutter (`sdk: ^3.14.0`)                                                                                        |
| Linguagem     | Dart (strict)                                                                                                   |
| UI            | Material 3 com Design System próprio (Serene Nest)                                                              |
| Estado        | ViewModels com `ChangeNotifier`, observados pelas Views                                                         |
| Persistência  | local no MVP, atrás de repositórios em `models/` (ADR-0002); `shared_preferences` para flags simples (ADR-0005), perfil mínimo da criança (ADR-0006) e preferências sensoriais (ADR-0007) |
| Backend       | Firebase Authentication e Firestore (ADR-0009), isolados em `models/datasources/`                                |
| Testes        | `flutter test` (unitários para Model/ViewModel e de widget para Views)                                          |
| Quality gates | `flutter analyze`, `flutter test`, builds disponíveis                                                           |

A autenticação é remota via Firebase (ADR-0009); os demais dados do MVP seguem locais (ADR-0002). Supabase está adiado por ADR-0003. Nenhuma biblioteca de estado é adicionada sem aprovação explícita.

## 4. Estrutura MVVM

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
│   ├── entities/
│   ├── repositories/
│   └── datasources/
├── viewmodels/          # VIEWMODEL — estado e ações da tela
└── views/               # VIEW — telas e widgets
    ├── screens/
    └── widgets/
```

O fluxo é unidirecional:

```text
View (evento) → ViewModel (ação) → Model (regra/repositório)
              → ViewModel (novo estado) → View (rebuild)
```

| Camada        | Permissões                                                   | Proibições                                         |
| ------------- | ------------------------------------------------------------ | -------------------------------------------------- |
| `views/`      | renderizar estado, encaminhar eventos, usar tokens de design | chamar repositório, calcular regra de negócio      |
| `viewmodels/` | manter estado, interpretar ações, chamar repositórios        | importar widgets ou `BuildContext`, conhecer rotas |
| `models/`     | entidades, regras puras, contratos e implementação local     | importar `views/` ou `viewmodels/`                 |
| `core/`       | primitivos reutilizados de fato                              | conter regra de negócio                            |
| `app/`        | bootstrap, tema, rotas, wiring                               | conter regra de domínio                            |

Diretórios vazios não são criados antecipadamente. Detalhes por camada e o mapeamento das áreas do produto em [`layers.md`](layers.md).

## 5. Navegação e fluxo

Navegação principal: **Início · Atividades · Rotina · Progresso · Perfil**, com ícone + texto (`PRODUCT.md` §8). No MVP as rotas ficam em `app/app.dart`; a View encaminha eventos e dispara a navegação com `Navigator`, sem regra de negócio.

Fluxo geral do MVP (`PRODUCT.md` §9):

```text
Splash → Onboarding → Seleção de perfil → Login/Cadastro
      → Configuração do perfil → Preferências sensoriais → Home
```

> Fluxo temporário de teste local: `Splash → Login → Onboarding → Seleção de perfil → Setup do perfil da criança → Preferências sensoriais`, com usuário fictício em memória (`responsavel@example.com` / `senha123`). A conclusão do onboarding é persistida localmente: "Começar" e "Já tenho uma conta" registram a flag e saem da tela; um retorno a `/onboarding` com a flag ativa redireciona para `/profile-selection`, evitando repetir as etapas. A seleção de perfil já está implementada: `Criança/adolescente` e `Responsável` abrem `/child-profile-setup`; `Profissional` aparece como "Em breve" e não navega. A escolha da seleção não é persistida. O setup (`PRODUCT.md` §19) permite concluir com nome/apelido ou escolher "Configurar isso mais tarde": ambos persistem um perfil mínimo local (ADR-0006) e abrem as preferências sensoriais (#9). A tela de cadastro (`/signup`, acessível pelo link "Criar conta" no login) valida nome, e-mail, senha e confirmação, exige o consentimento de termos/privacidade e cria a conta no Firebase Authentication; após o sucesso vai para `/onboarding`. As preferências sensoriais (`/preferencias-sensoriais`, issue #9) são carregadas antes do `runApp`, aplicadas de imediato e gravadas localmente; os dois CTAs levam à Home. A Home da criança (`/home`, issue #10) mostra saudação com o perfil local, progresso de rotina, continuar atividade, sugestões por categoria, conquista recente e pausa para respirar, com estados de loading, vazio e erro e navegação inferior com ícone e texto; o card de rotina usa `RoutineRepository` real (ADR-0011); atividades e conquistas seguem como exemplo em memória até suas issues. A Home do responsável (`/home-responsavel`, issue #11) mostra saudação, resumo do dia, atividades recentes, sugestão não clínica e acessos rápidos, com os mesmos estados e navegação inferior; seus cards usam um `GuardianHomeSummary` em memória, sem comparação entre crianças. A autenticação usa Firebase (ADR-0009): sessão existente abre a Home e visitante começa no login. Nesta issue, `/home-responsavel` é alcançado apenas por rota direta: a entrada pós-autenticação/seleção de perfil fica pendente das issues de navegação/autenticação, e "Trocar" abre somente o placeholder acordado — sem troca real de perfil.

A partir da Home: atividades (detalhes → execução → resultado), rotina (criar/editar), progresso e perfil (criança, acessibilidade, notificações).

## 6. Dados e privacidade

- Entidades em `PRODUCT.md` §11; detalhes em [`data-model-mvp.md`](data-model-mvp.md).
- Persistência local atrás de repositórios em `models/`; a transição futura não reescreve `views/` nem o contrato dos `viewmodels/` (`PRODUCT.md` §46).
- Nenhum dado médico, diagnóstico ou inferência clínica; LGPD e consentimento do responsável desde o início (`PRODUCT.md` §45).
- O perfil da criança usa faixa etária aproximada em vez de data de nascimento exata e guarda somente preferências não clínicas (ADR-0006).
- Preferências sensoriais são escolhas de conforto, não dados de saúde; o escalonamento de texto multiplica a configuração do dispositivo sem substituí-la (ADR-0007).
- Progresso mede participação, nunca evolução médica (`PRODUCT.md` §29).
- Perfil profissional existe no modelo, mas não há dashboard ativo no MVP (`PRODUCT.md` §5.3).

## 7. Áreas funcionais

Onboarding, autenticação, perfil, atividades, rotina, progresso, conquistas, conteúdo, ajustes e home são **áreas do produto**, não pastas. Cada uma se distribui entre View, ViewModel e Model — veja o mapeamento em [`layers.md`](layers.md) e a lista em `PRODUCT.md` §7.2.

## 8. Fora do MVP

Diagnóstico, classificação de TEA, avaliação clínica, terapia, prescrição, promessa de melhora, comparação/ranking, dados médicos desnecessários, IA clínica, rede social, marketplace e acompanhamento profissional completo (`PRODUCT.md` §4). A arquitetura não cria placeholders para eles (ADR-0004).

## 9. Sistema de atividades

Cada atividade implementa uma interface conceitual comum: `metadata`, `instructions`, `start`, `interaction`, `feedback` e `result` (`PRODUCT.md` §41). Isso permite adicionar novas atividades sem alterar o restante do aplicativo. A execução é coordenada pelo `ActivitySessionViewModel`; as entidades e regras ficam em `models/`. As atividades iniciais estão em `PRODUCT.md` §42.
