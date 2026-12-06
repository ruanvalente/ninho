# ADR-0016: Dados locais e aceite por conta do responsável

## Status

Accepted — 2026-12-06.

## Contexto

Perfil, rotina, sessões, aceite e onboarding usavam chaves únicas no
aparelho. O logout mantinha esses dados, mas outro responsável podia
herdar o mesmo espaço. Além disso, autenticação e aceite não tinham a
mesma verificação em todos os caminhos de entrada.

## Decisão

- O MVP permite várias contas no mesmo aparelho. A troca é feita saindo
  e entrando de novo; não há seletor de conta.
- A sessão autenticada usa um espaço de chaves versionado baseado no UID
  do Firebase, sem usar e-mail ou nome. A troca descarta a navegação e os
  ViewModels antigos. Leituras e gravações ligadas à sessão rejeitam um
  UID que não seja mais o atual.
- Perfil da criança, rotina e progresso diário, sessões de atividade,
  aceite e onboarding são separados. Preferências sensoriais continuam
  globais ao aparelho.
- Os dados antigos em chaves globais ficam preservados e invisíveis para
  as contas. Não há reassociação, importação nem exclusão automática. A
  exceção é a retomada de uma exclusão já confirmada na versão anterior
  e registrada pela #74, ainda acionada pelo botão de limpar.
- O aceite só libera a navegação após leitura da versão atual dos dois
  documentos. Cadastro por e-mail guarda o aceite no UID criado. Google,
  login por e-mail e sessão retomada seguem a mesma verificação de aceite.
  Aceite ausente ou antigo pede confirmação; erro de persistência bloqueia
  a entrada sem desfazer a autenticação.
- A limpeza da #74 mantém o UID original no marcador local enquanto
  houver trabalho pendente, sem guardar nome, e-mail ou dados da criança.
  A retomada usa esse UID, não o de outra conta que esteja autenticada.
  Como antes, a gravação do marcador e a exclusão remota não formam uma
  transação; um erro total de armazenamento limita a recuperação à sessão.

## Fora do escopo

Sincronização, regras do Firestore, revisão jurídica dos textos e um
fluxo de recuperação ou importação de dados antigos.
