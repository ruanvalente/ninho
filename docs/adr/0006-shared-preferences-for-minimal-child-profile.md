# ADR-0006: `shared_preferences` para perfil mínimo da criança

## Status

Accepted

## Date

2026-11-25

## Context

A issue #8 exige setup do perfil da criança com nome, idade, avatar, atividades favoritas, a opção "Configurar depois" e persistência local atrás de Model/repositório (`PRODUCT.md` §19). O [ADR-0005](0005-shared-preferences-for-local-flags.md) aprovou `shared_preferences` apenas para flags simples e deixou explícito que dado de criança exigiria decisão própria.

O [ADR-0002](0002-local-first-persistence.md) exige que a apresentação não saiba onde o dado é gravado. Também há requisitos duros de minimização (`PRODUCT.md` §45) e de não pedir informação médica (`PRODUCT.md` §4). A referência visual do setup usa faixa etária aproximada, não data de nascimento exata.

## Decision

Usar a dependência já existente `shared_preferences` para gravar **um único objeto JSON** na chave `child_profile`, atrás de `ChildProfileRepository` e `ChildProfileLocalDataSource`. O payload contém somente: `id`, `name` (nome/apelido), `ageRange` (faixa aproximada), `avatar`, `favoriteActivities` (ids das atividades iniciais do MVP), `createdAt` e `updatedAt`.

A faixa etária substitui `birthDate` neste setup: ela atende ao objetivo de adaptar leitura e ritmo sem coletar data exata de nascimento. "Configurar isso mais tarde" grava um perfil vazio (`name` vazio e sem seleções), sem expor dados da criança. Se já existir um perfil preenchido ao repetir a etapa, o adiamento não o substitui; um novo salvamento preserva `id` e `createdAt` e atualiza apenas `updatedAt`. Nenhum campo de diagnóstico, histórico médico, grau de TEA ou evolução terapêutica é gravado. O repositório também expõe `clearProfile()` para suportar exclusão futura pelo responsável.

A View continua sem conhecer a chave ou a biblioteca; o ViewModel depende somente do contrato do repositório.

## Alternatives Considered

### Apenas estado em memória

Evitaria nova decisão de persistência, mas não cumpriria o critério de persistência local da issue #8.

### Banco local novo (`drift`, `hive`, `sqflite`)

Daria estrutura para entidades futuras, porém exigiria nova dependência, esquema maior e mais código do que o MVP precisa neste ponto.

### Data de nascimento exata

Estaria mais próxima do campo genérico `birthDate` de `PRODUCT.md` §11.2, mas coletaria dado mais preciso que o necessário e contrariaria a minimização adotada no mock de setup.

## Consequences

- Nenhuma dependência nova é adicionada.
- Testes usam `SharedPreferences.setMockInitialValues`, seguindo a convenção já existente.
- Leituras com JSON inválido ou ids desconhecidos retornam perfil nulo/valores ignorados, sem quebrar o app.
- Trocar a persistência no futuro exige alterar apenas o datasource e a implementação do repositório, preservando ViewModel e View (ADR-0002).
- Qualquer campo novo de criança precisa de revisão de privacidade antes de entrar neste payload.
