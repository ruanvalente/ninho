# Ninho

Ninho é um aplicativo Flutter para apoiar a rotina visual de crianças e acompanhar atividades de forma serena. O foco é previsibilidade, baixa estimulação e acessibilidade. O produto **não** diagnostica, não classifica TEA, não prescreve atividades e não promete melhora clínica ([`PRODUCT.md`](PRODUCT.md) §4).

## Estado atual

- Release: [v0.3.0](https://github.com/ruanvalente/ninho/releases/tag/v0.3.0) (2026-12-05).
- Branches: `develop` integra features via PR; `main` recebe releases.
- Stack: Flutter/Dart (`sdk: ^3.14.0`), Material 3 com Design System **Serene Nest** e tipografia Plus Jakarta Sans.
- Persistência: `shared_preferences` para flags, perfil mínimo, preferências sensoriais e rotina; Firebase Auth para autenticação; `cloud_firestore` fica isolado em datasource com regras travadas.
- Firebase configurado no console: providers E-mail/Senha e Google habilitados, Firestore criado em `southamerica-east1` com regras travadas publicadas, SHA-1 de debug registrado e `GoogleService-Info.plist` com `CLIENT_ID`/`REVERSED_CLIENT_ID`. Resta só a validação manual com conta real ([#40](https://github.com/ruanvalente/ninho/issues/40)).
- O app Windows (`1:383597654851:web:0dd7594bea4e7da81bf5f6`) foi registrado por engano no `flutterfire configure` e é mantido no console Firebase; a decisão de remover ou manter está pendente do owner (achado NINHO-21). `firebase.json` cobre android/ios/web e não referencia esse app.
- Testes: 624 testes unitários e de widget; rodam em `flutter test` e na CI de todo PR para `develop`.

## Andamento

Trabalho guiado pela auditoria de 2026-12-04 (ver [GitHub Issues](https://github.com/ruanvalente/ninho/issues)).

**Concluído desde a auditoria:**

- CI com análise e testes ([#54](https://github.com/ruanvalente/ninho/issues/54)) e builds Android/iOS ([#60](https://github.com/ruanvalente/ninho/issues/60)).
- Design System Serene Nest ([#55](https://github.com/ruanvalente/ninho/issues/55)) e cobertura de testes ([#56](https://github.com/ruanvalente/ninho/issues/56)).
- README e versionamento alinhados às releases ([#57](https://github.com/ruanvalente/ninho/issues/57)).
- LGPD: Termos/Privacidade no app, consentimento registrado e exclusão de dados/conta ([#50](https://github.com/ruanvalente/ninho/issues/50)).
- Em aparelhos compartilhados, cada conta tem perfil, rotina, histórico, aceite e onboarding próprios; preferências sensoriais continuam globais. Dados antigos sem titularidade não são atribuídos nem apagados automaticamente ([ADR-0016](docs/adr/0016-account-local-data-scope.md)).
- Sessões persistidas localmente, com Histórico e Progresso com dados reais ([#51](https://github.com/ruanvalente/ninho/issues/51)).
- Primeira atividade jogável, "Encontre os Pares" ([#52](https://github.com/ruanvalente/ninho/issues/52)).
- Homes da criança e do responsável com dados reais ([#53](https://github.com/ruanvalente/ninho/issues/53)). No primeiro acesso, cada modo abre a Home correspondente; a Home do responsável oferece acesso ao perfil da criança ([#87](https://github.com/ruanvalente/ninho/issues/87)).

**A seguir:**

- Progresso da criança ([#20](https://github.com/ruanvalente/ninho/issues/20)) e do responsável ([#21](https://github.com/ruanvalente/ninho/issues/21)).
- Edição de acessibilidade e preferências sensoriais ([#23](https://github.com/ruanvalente/ninho/issues/23)) e estados globais de erro e carregamento ([#24](https://github.com/ruanvalente/ninho/issues/24)).
- Validação manual do Firebase com conta real ([#40](https://github.com/ruanvalente/ninho/issues/40)); tela dedicada de conquistas ([#25](https://github.com/ruanvalente/ninho/issues/25)); assinatura de release e deploy em lojas ([#58](https://github.com/ruanvalente/ninho/issues/58)).
- Pós-MVP ([#32](https://github.com/ruanvalente/ninho/issues/32)–[#35](https://github.com/ruanvalente/ninho/issues/35)).

## Quick start

Pré-requisitos:

- Flutter SDK compatível com Dart `^3.14.0`.
- Android SDK para builds Android; Xcode/macOS para builds iOS. O ambiente usado para esta release não tem Android SDK configurado.

```sh
git clone git@github.com:ruanvalente/ninho.git
cd ninho
flutter pub get
flutter run
```

`firebase.json`, `android/app/google-services.json` e `ios/Runner/GoogleService-Info.plist` versionam apenas identificadores públicos. Nenhuma credencial, chave privada ou token deve entrar no repositório; veja [`docs/ai/security.md`](docs/ai/security.md).

## Comandos

| Comando | Descrição |
| --- | --- |
| `flutter pub get` | Instala as dependências declaradas em `pubspec.yaml`. |
| `flutter analyze` | Executa a análise estática do projeto. |
| `flutter test` | Executa os testes unitários e de widget (616 testes na v0.3.0). |
| `flutter build apk` | Gera o APK de debug/release; depende de Android SDK. |
| `flutter build ios` | Gera o app iOS; depende de Xcode/macOS. |

Não há formatter configurado: siga o estilo existente de cada arquivo.

## CI

O workflow [`.github/workflows/ci.yml`](.github/workflows/ci.yml) (GitHub Actions) roda em todo PR para `develop` e `main` e em pushes para essas branches:

- **Analyze & test**: `flutter pub get`, `flutter analyze` e `flutter test` (canal stable, runner `ubuntu-latest`).
- **Build debug APK**: `flutter build apk --debug`, após o job de análise e testes.
- **Build release Android**: `flutter build apk --release` e `flutter build appbundle --release` (runner `ubuntu-latest`), após o job de análise e testes; o APK e o App Bundle são publicados como artifacts do workflow (`ninho-release-apk`, `ninho-release-aab`, retenção de 14 dias).
- **Build release iOS**: `flutter build ios --release --no-codesign` (runner `macos-latest`), após o job de análise e testes; o `.app` é publicado como artifact (`ninho-release-ios-app`, retenção de 14 dias). Não exige conta Apple Developer nem assinatura.

Não há segredos, deploy nem assinatura de release neste workflow. O build de release Android usa hoje a chave de debug (ver `android/app/build.gradle.kts`); a assinatura de release e o deploy em lojas ficam para a [#58](https://github.com/ruanvalente/ninho/issues/58). As lanes do Fastlane ([`fastlane/`](fastlane/)) reproduzem os mesmos builds localmente.

## Arquitetura

O código segue MVVM ([ADR-0001](docs/adr/0001-mvvm-architecture.md), [`docs/architecture/layers.md`](docs/architecture/layers.md)):

| Diretório | Papel |
| --- | --- |
| `lib/app/` | bootstrap, tema, rotas e wiring de dependências. |
| `lib/core/` | primitivos reutilizados, sem regra de negócio. |
| `lib/models/` | entidades, datasources, repositórios e regras puras. |
| `lib/viewmodels/` | estado e ações da tela (`ChangeNotifier`). |
| `lib/views/` | telas e widgets; apenas renderizam estado e encaminham eventos. |

A navegação usa shell por perfil com bottom navigation contendo ícone **e** texto; no iOS a aba nativa usa `cupertino_native_better` ([ADR-0010](docs/adr/0010-liquid-glass-native-ios-tab-bar.md)). Visual, tokens, tipografia e componentes seguem [`DESIGN.md`](DESIGN.md) e [`docs/design/`](docs/design/). Os testes vivem em `test/`, espelhando a estrutura de `lib/` (unitários e de widget). Decisões de arquitetura ficam registradas em [`docs/adr/`](docs/adr/).

## Funcionalidades implementadas

- Splash, onboarding, login/cadastro, recuperação de senha, seleção e setup de perfil.
- Perfil e configurações ([#22](https://github.com/ruanvalente/ninho/issues/22)): consulta e edição local do perfil da criança ([#30](https://github.com/ruanvalente/ninho/issues/30)), acesso às preferências sensoriais, privacidade e logout. Notificações, Segurança, Ajuda e Sobre aparecem como “Em breve”.
- Preferências sensoriais globais: o Ninho preserva a escala de texto do aparelho, respeita o alto contraste e aplica o ajuste mais restritivo de movimento entre o app e o sistema.
- Home da criança e Home do responsável.
- Biblioteca de atividades com busca, filtros, detalhes, execução passo a passo, confirmação ao sair e resultado sereno.
- Rotina visual diária: conclusão por data, criação/edição, reordenação e remoção de etapas, integração com "Adicionar à rotina" e card da Home ([ADR-0011](docs/adr/0011-single-local-routine-with-daily-completion.md)).
- Sessões de atividade persistidas localmente, com Histórico e Progresso mostrando dados reais e filtros "Esta semana"/"Tudo" ([ADR-0014](docs/adr/0014-activity-sessions-local-persistence.md)).
- Primeira atividade jogável, "Encontre os Pares" (jogo da memória 3×4 com SVGs próprios, prévia sem limite de tempo ou início em 3 segundos, tentativas e acertos no resultado) ([ADR-0013](docs/adr/0013-memory-game-variant-b.md)).
- Homes da criança e do responsável alimentadas por dados reais (rotina salva, sessões, catálogo e perfil), com empty states honestos onde ainda não há dado ([ADR-0015](docs/adr/0015-real-home-data.md)).
- Cliente Firebase Auth com sessão inicial; regras do Firestore mantidas em modo travado.
- Logout (`FEAT: Logout`, issue #4): `Perfil → CONTA → Sair`, com confirmação acessível (`Sair da conta?`, `Ficar`, `Sair da conta`); `await AuthRepository.signOut()`; sucesso (`Sessão encerrada.`) leva a `/login` limpando nested navigators e a pilha raiz (sem back protegido, sem reautenticação automática, sem repetir onboarding); falha mostra `Não foi possível sair agora. Tente novamente.` com `Tentar novamente`/`Voltar` sem navegar; encerra sessão de autenticação + estado sensível em memória, **não** apaga dados locais (`child_profile`, `sensory_preferences`, `routine`, `onboarding_completed`, progresso, conquistas, configurações, preferências) e não reseta preferências; `Sair da atividade` (issue #16) é separado.
- LGPD (`FEAT: LGPD — Terms/Privacy accessible and data/account deletion`, issue #50): Termos de Uso e Política de Privacidade (minuta v1.0, pt-BR, com data de atualização) legíveis dentro do app (`/termos-de-uso`, `/politica-de-privacidade`); o checkbox do cadastro abre os documentos e o cadastro exige aceite explícito; o consentimento (versão aceita + data) é registrado junto à conta (`consent_record`); `Perfil → PRIVACIDADE E DADOS` oferece leitura dos documentos, exclusão dos dados da criança (perfil, rotina e histórico de atividades locais) e exclusão da conta (conta remota e dados locais), ambas com confirmação. Se apenas a limpeza local falhar, o app informa e oferece retomada sem excluir a conta remota outra vez. Os textos são **minuta pendente de revisão de produto/legal**, não a versão final ([ADR-0012](docs/adr/0012-lgpd-consent-and-deletion.md)).

## Limites do MVP

- Rotina única local: sem múltiplas rotinas, áudio, notificações ou sincronização remota.
- Sem diagnóstico, classificação clínica, prescrição, promessa de melhora, ranking ou comparação entre crianças.
- Dados de crianças minimizados, com LGPD desde o início e sem campos médicos desnecessários.
- A tela dedicada de conquistas ainda não existe ([#25](https://github.com/ruanvalente/ninho/issues/25)); Histórico, Progresso e Homes já usam dados reais.
- A autenticação em dispositivo real depende da validação manual com conta real em [#40](https://github.com/ruanvalente/ninho/issues/40).

## Documentação

- Produto, escopo e voz: [`PRODUCT.md`](PRODUCT.md).
- Visual e Design System: [`DESIGN.md`](DESIGN.md) e [`docs/design/`](docs/design/).
- Arquitetura: [`docs/architecture/`](docs/architecture/).
- Decisões: [`docs/adr/`](docs/adr/).
- Regras para agentes e IA: [`AGENTS.md`](AGENTS.md), [`docs/ai/`](docs/ai/).
- Plano e prioridades de issues: [`docs/plan/`](docs/plan/) e [GitHub Issues](https://github.com/ruanvalente/ninho/issues).

## Releases e versionamento

- Feature branch → PR para `develop`; release → merge de `develop` em `main`, seguido de tag e release no GitHub.
- Regra de versionamento: `version` em `pubspec.yaml` segue a última tag de release (semVer), no formato `version: <versão da tag, sem o v>+<build>`. A versão atual é `0.3.0+1`, alinhada à tag `v0.3.0` (primeiro build alinhado).
- O build number (`+N`) incrementa a cada build daquela versão; nunca invente uma versão à frente das tags (sem `0.3.0` ou `1.0.0` antes da release correspondente).
- `pubspec.yaml` nunca deve divergir das tags: ao criar uma release, atualize `version` no mesmo trabalho.
- [v0.1.0](https://github.com/ruanvalente/ninho/releases/tag/v0.1.0) — MVP inicial.
- [v0.2.0](https://github.com/ruanvalente/ninho/releases/tag/v0.2.0) — navegação por perfil, atividades, rotina diária e autenticação Firebase.
- [v0.2.1](https://github.com/ruanvalente/ninho/releases/tag/v0.2.1) — README do projeto, governança de atualização documental e sincronização do `pubspec.lock`.
- [v0.2.2](https://github.com/ruanvalente/ninho/releases/tag/v0.2.2) — logout com confirmação acessível e retorno seguro ao fluxo de entrada.
- [v0.3.0](https://github.com/ruanvalente/ninho/releases/tag/v0.3.0) — LGPD, sessões com Histórico e Progresso, "Encontre os Pares", Homes com dados reais e CI com builds.

## Manutenção deste README

Atualize este arquivo no **mesmo trabalho** que entrega a mudança, como parte do gate *Documentation* ([`docs/ai/workflow.md`](docs/ai/workflow.md) §8). Isso inclui, no mínimo:

- nova tela, rota, feature ou mudança de comportamento visível;
- mudança de comando, dependência, SDK ou configuração de build;
- mudança de arquitetura, persistência ou autenticação (com ADR quando aplicável);
- nova release, tag ou mudança relevante no status de uma issue;
- mudança nos limites de produto, privacidade ou linguagem.

Ao editar:

- preserve fatos verificáveis — nomes, comandos, números, caminhos, links e condições;
- não transforme incerteza em garantia: se algo não pôde ser verificado, marque como pendente;
- não reescreva histórico de releases ou ADRs — acrescente novas entradas quando necessário;
- confira drift: se o código mudou depois do README, o README está desatualizado.
