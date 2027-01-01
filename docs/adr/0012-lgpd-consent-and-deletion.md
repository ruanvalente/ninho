# ADR-0012: LGPD — consentimento registrado e exclusão de dados/conta

## Status

Accepted

## Date

2026-12-04

## Emenda — 2026-12-05

Desde a #51 as sessões de atividade passaram a persistir localmente
(ADR-0014), mas este ADR ainda afirmava que viviam apenas em memória e
que a exclusão da criança era só "perfil + rotina". Correção de drift,
sem decisão nova: a exclusão de dados da criança passa a incluir as
sessões (`DataDeletionRepository` chama `ActivitySessionRepository.clear()`),
e a exclusão da conta as inclui por delegação. Status continua `Accepted`.

## Emenda — 2026-12-06

O [ADR-0016](0016-account-local-data-scope.md) separa os dados locais e o
aceite por conta. A recuperação após exclusão remota usa o UID guardado no
marcador, e o aceite dos documentos atuais também é exigido após o Google
e ao retomar uma sessão.

## Context

O cadastro exibia o checkbox "Li e concordo com os termos de uso e
política de privacidade", mas nenhum termo ou política existia no aplicativo
ou no repositório — o usuário consentia com documentos inacessíveis. Além
disso, o PRODUCT.md §45 exige exclusão de dados e o Perfil só oferecia
"Sair" (issue #50, achados NINHO-02 e NINHO-08 da auditoria 2026-12-04).

No MVP, os dados da criança (perfil, rotina e sessões de atividade) vivem
em `SharedPreferences`; a conta de acesso vive no Firebase Authentication;
nenhuma collection do Firestore é lida ou escrita (ADR-0009, regras
travadas).

## Decision

- **Textos como código, não como asset.** Os documentos vivem em
  `lib/models/legal_documents.dart` como `LegalDocument` constantes
  (título, versão, data de atualização, aviso de minuta e seções), em
  pt-BR, e são exibidos em `LegalDocumentScreen` nas rotas
  `/termos-de-uso` e `/politica-de-privacidade`. Não há download nem
  dependência de rede para ler os documentos.
- **Minuta, não versão final.** Os textos são uma versão mínima (1.0,
  2026-12-04) pendente de revisão de produto e jurídico; o aviso de
  minuta aparece no topo de cada documento no app e a revisão é
  acompanhada pela issue #50. Quando um texto for revisado, a versão é
  incrementada e a data atualizada.
- **Aceite explícito com links.** O checkbox do cadastro vira um
  `Text.rich` com os termos "termos de uso" e "política de privacidade"
  como links que abrem os documentos. O cadastro continua exigindo o
  aceite explícito.
- **Consentimento registrado localmente.** Após o cadastro com sucesso, o
  `SignUpViewModel` grava um `ConsentRecord` (versão aceita de cada
  documento + data) em `SharedPreferences` (`consent_record`), atrás de
  `ConsentRepository`. Uma falha no registro local não desfaz o cadastro.
- **Exclusão pelo responsável, em Perfil.** A seção "PRIVACIDADE E
  DADOS" oferece: leitura dos documentos, "Excluir dados da criança"
  (perfil, rotina e sessões de atividade locais) e "Excluir conta" (conta remota via
  `FirebaseAuth.currentUser.delete()`, seguida da limpeza local:
  dados da criança, consentimento e marcador de onboarding). Ambas
  pedem confirmação em diálogo modal, com foco inicial na opção segura,
  seguindo o padrão do diálogo de logout.
- **Ordem da exclusão da conta.** Primeiro a conta remota; só depois a
  limpeza local. Se a exclusão remota falhar (por exemplo,
  `requires-recent-login`, que vira mensagem pedindo novo login), nada
  local é apagado. Depois de confirmar a exclusão remota, o app registra
  uma pendência local sem identificador de conta e tenta apagar os dados.
  Uma falha é parcial, não sucesso: a interface só permite repetir a
  limpeza local. Se o marcador tiver sido salvo, ao reabrir o app a tela
  de recuperação vem antes do login ou da Home. O marcador só é removido
  após limpar os dados. Não há atomicidade entre Firebase e o aparelho:
  se o processo parar antes de gravar o marcador, ele não estará
  disponível na próxima abertura. Se o armazenamento recusar a gravação,
  a limpeza ainda é tentada e pode ser retomada na sessão atual.
- **Preferências sensoriais preservadas.** São ajustes de acessibilidade
  do aparelho, não dados da criança: não são apagadas nem na exclusão
  de dados nem na da conta, como já acontece no logout.

## Alternatives Considered

### Documentos como assets Markdown carregados com rootBundle

- Pros: textos fora do código.
- Contras: carregamento assíncrono, mais superfície de erro e de teste
  para dois textos curtos e versionados junto com o aceite.
- Rejeitado para esta etapa.

### Excluir dados locais antes da conta remota

- Pros: garante a limpeza local mesmo se a exclusão remota falhar.
- Contras: apaga dados do usuário quando a conta continua existindo —
  perda sem a exclusão pedida.
- Rejeitado; a ordem adotada protege contra perda parcial.

### Exigir digitação de confirmação para excluir a conta

- Pros: mais proteção contra toque acidental.
- Contras: fricção extra num fluxo já modal e com foco na opção segura;
  sem precedente no app.
- Adiado; pode ser revisitado na revisão de produto/legal.

## Consequences

- O cadastro registra qual versão dos textos foi aceita e quando; mudar
  a versão dos textos distingue os aceites.
- `AuthRepository` ganha `deleteAccount()` com `DeleteAccountOutcome`
  (`deleted`, `requiresRecentLogin`, `unavailable`); o padrão é
  `unavailable`, então repositórios falsos existentes não quebram.
- `RoutineLocalDataSource` e `OnboardingLocalDataSource` ganham `clear()`,
  usados pelo `DataDeletionRepository`.
- Fora do escopo, como follow-ups: aceite no login com Google (que hoje
  cria conta sem passar pelo checkbox), exibição do consentimento
  registrado no Perfil e regras do Firestore (continuam travadas até
  decisão de schema e LGPD — ADR-0009).
