# ADR-0005: `shared_preferences` para flags locais simples

## Status

Accepted

## Date

2026-11-25

## Context

O [ADR-0002](0002-local-first-persistence.md) define persistência local no MVP atrás de repositórios e exige aprovação explícita antes de adicionar uma biblioteca concreta. A issue #5 (onboarding de primeiro acesso) precisa lembrar que as três etapas já foram concluídas, inclusive quando o usuário escolhe "Já tenho uma conta" e volta ao fluxo de login. O dado é um booleano não sensível, não clínico e não compartilhado entre dispositivos.

## Decision

Adicionar `shared_preferences` ao projeto para armazenar flags locais simples. O primeiro uso é `onboarding_completed`, escrito por `SharedPreferencesOnboardingLocalDataSource` e exposto por `OnboardingRepository`. ViewModels dependem somente do contrato do repositório; a View não acessa a biblioteca nem a chave. Nenhum dado de criança, preferência sensorial ou informação clínica é gravado nessas flags sem uma decisão própria.

## Alternatives Considered

### Estado apenas em memória

- Prós: nenhuma dependência nova.
- Contras: reiniciar o app reapresentaria o onboarding e poderia criar loop entre login e onboarding.
- Rejeitado: a issue #5 exige persistência da conclusão.

### Banco local estruturado desde o MVP

- Prós: prepara persistência para entidades maiores.
- Contras: dependência e esquema desproporcionais para um único booleano; antecipa decisão de modelo de dados.
- Rejeitado neste escopo.

### Supabase/backend remoto

- Prós: sincronização entre dispositivos.
- Contras: conflita com ADR-0002 e ADR-0003, exige rede e expõe dados desnecessariamente.
- Rejeitado.

## Consequences

- A conclusão do onboarding sobrevive ao reinício e ao retorno pelo login, sem repetir etapas.
- A chave é global ao dispositivo/app, adequada ao fluxo temporário com usuário de teste único; um modelo multi-perfil exigirá nova decisão.
- Testes usam `SharedPreferences.setMockInitialValues`, sem plataforma real.
- Trocar a implementação da fonte local continua interno a `models/` e não altera ViewModels nem Views.
