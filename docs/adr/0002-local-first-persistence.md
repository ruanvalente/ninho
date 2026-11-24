# ADR-0002: Persistência local primeiro, atrás de repositórios

## Status

Accepted

## Date

2026-11-24

## Context

`PRODUCT.md` §46 define persistência local no MVP e uma transição futura `Local Data → Repository → Remote Data Source` sem reescrever a camada de apresentação. `PRODUCT.md` §47 exige que as atividades funcionem offline: a experiência de realizar uma atividade não pode depender de internet. Também há requisitos de LGPD e minimização de dados de crianças (`PRODUCT.md` §45).

## Decision

O MVP persiste localmente: perfil, preferências, atividades, sessões, rotina, conquistas e configurações (`PRODUCT.md` §46). Em `models/repositories/` ficam os contratos e a implementação da fonte local; `models/datasources/` isola a persistência. Os `viewmodels/` dependem somente dos contratos, nunca da implementação, e as `views/` não acessam persistência (ADR-0001).

A biblioteca concreta de persistência é escolhida na fase técnica, priorizando simplicidade, testabilidade e suporte offline. A escolha virá como decisão complementar ou ADR específico; **nenhuma dependência é adicionada sem aprovação explícita**.

## Alternatives Considered

### Supabase/backend remoto desde o MVP

- Prós: sincronização imediata entre dispositivos.
- Contras: dependência de rede, custo de configuração, exposição desnecessária de dados de crianças e conflito com offline-first.
- Rejeitado: o MVP precisa validar o loop de atividades e rotina antes de backend (`PRODUCT.md` §3, §46).

### Sem persistência (estado apenas em memória)

- Prós: menos código.
- Contras: perfil, rotina, histórico e conquistas não sobrevivem ao reinício; quebra critérios de aceite (`PRODUCT.md` §49).
- Rejeitado.

## Consequences

- Repositórios são testáveis com fakes; regras de progresso e duração ficam em `models/` e não dependem de Flutter.
- Trocar a fonte local por remota no futuro não altera `views/` nem o contrato dos `viewmodels/` — a mudança é interna a `models/`.
- Dados locais seguem LGPD: minimização, controle do responsável e exclusão quando disponível.
- Nenhuma credencial ou chave de serviço é necessária no MVP.
- Migration futura para Supabase passa por ADR próprio (ADR-0003 e `docs/ai/supabase.md`).
