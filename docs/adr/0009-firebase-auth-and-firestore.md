# ADR-0009: Firebase para autenticação e Firestore

## Status

Accepted

## Date

2026-11-26

## Context

O owner pediu a configuração do projeto Firebase `ninho-72645` para autenticação, banco de dados e login com e-mail/senha e Google. Até aqui, `LocalAuthRepository` guarda credenciais em memória e `DefaultStartupRepository` sempre começa no login (docs/architecture/overview.md).

O [ADR-0002](0002-local-first-persistence.md) define persistência local primeiro, atrás de repositórios. O [ADR-0003](0003-supabase-deferred.md) registra que o Ninho não adota Supabase e não reaproveita projeto alheio. Nenhum dos dois decide identidade remota: trocar o repositório de autenticação não exige reescrever ViewModels ou Views, desde que o contrato `AuthRepository` seja preservado.

A documentação oficial consultada via Context7 (`/websites/firebase_google`, `/websites/pub_dev_google_sign_in`) define o caminho: `flutterfire configure` gera `lib/firebase_options.dart`; `Firebase.initializeApp` deve rodar antes do `runApp`; `firebase_auth` expõe `signInWithEmailAndPassword`, `createUserWithEmailAndPassword`, `signOut` e `sendPasswordResetEmail`; no Flutter, o Google usa `google_sign_in` no nativo e `signInWithPopup` na Web; o Firestore nasce em modo travado (`allow read, write: if false`).

## Decision

Adotar Firebase como provedor de identidade e como infraestrutura remota do Ninho, com as seguintes fronteiras:

- `flutterfire configure --project=ninho-72645` gera configuração para Android, iOS e Web. `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist` e `firebase.json` contêm identificadores públicos e são versionados. Nenhuma chave privada, service account ou token é versionado.
- O SDK do Firebase fica isolado em `models/datasources/`. `AuthRepository` continua sendo o contrato usado por ViewModels e pela injeção em `NinhoApp`; `FirebaseAuthRepository` delega para `AuthDataSource`. `GoogleSignIn.initialize()` é chamado uma única vez por processo, dentro do datasource.
- `main.dart` inicializa `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` depois de `WidgetsFlutterBinding.ensureInitialized()` e antes do `runApp`. Testes não inicializam Firebase: recebem repositórios falsos.
- Login/cadastro passam a usar e-mail/senha e Google. Cancelamento do Google não é erro de credencial: vira um outcome separado, com mensagem acolhedora. Nenhum código do Firebase (`e.code`, `e.message`) chega à UI.
- `StartupRepository` consulta `AuthRepository.isSignedIn`; uma sessão existente leva à Home.
- O plugin `cloud_firestore` é adicionado e o acesso fica atrás de `FirestoreDataSource`. Nesta issue não há collection, escrita, sincronização ou regra de produção: as regras permanecem travadas até a revisão de schema e LGPD.
- Dados da criança, preferências e progresso continuam locais por enquanto ([ADR-0002](0002-local-first-persistence.md)). Firebase não é usado para diagnóstico, prescrição, pontuação clínica ou comparação entre crianças.

## Alternatives Considered

### Supabase

- Pros: já existem skills versionadas no repositório; SQL e RLS são familiares.
- Contras: não há projeto próprio configurado; o [ADR-0003](0003-supabase-deferred.md) proíbe reaproveitar `project_ref` alheio; o owner pediu Firebase explicitamente.
- Rejeitado para esta etapa. O ADR-0003 permanece válido: Supabase segue sem MCP e sem projeto conectado.

### Manter `LocalAuthRepository`

- Pros: zero dependência, testes simples, funciona offline.
- Contras: não atende login real, sessão entre execuções do app ou Google; usuários de teste não são conta.
- Rejeitado como implementação principal; permanece como fake para testes e fallback de desenvolvimento.

## Consequences

- Novas dependências: `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`. A instalação do `flutterfire_cli` e do `xcodeproj` (necessário para o `flutterfire configure` gerar o projeto iOS) é ferramental local, não dependência do app.
- A sessão passa a depender de rede para entrar e criar conta; a execução de atividades continua local e offline.
- Providers E-mail/Senha e Google precisam estar habilitados no console; a Web exige domínios autorizados, e o nativo exige a configuração de OAuth por plataforma. Sem isso, os fluxos retornam mensagens humanas de indisponibilidade.
- A primeira execução do `flutterfire configure` registrou um app Windows remoto no projeto; a configuração final versionada cobre apenas Android, iOS e Web.
- Regras do Firestore em modo travado impedem leitura/escrita remota até uma decisão futura específica, com revisão de minimização de dados (LGPD).
- O ADR-0002 não é revogado: a mudança é de autenticação e infraestrutura, não de persistência de dados da criança.
