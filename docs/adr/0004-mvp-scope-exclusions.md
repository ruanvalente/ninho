# ADR-0004: Exclusões explícitas do MVP

## Status

Accepted

## Date

2026-11-24

## Context

Um aplicativo de apoio para crianças e adolescentes com TEA pode absorver infinitas funcionalidades: diagnóstico, prontuário, terapia, relatórios clínicos, recomendações personalizadas, rede social e gamificação agressiva. A equipe é pequena, o mobile é a experiência de referência e o MVP precisa validar um loop coerente: configurar, realizar atividades, seguir a rotina e acompanhar participação de forma não clínica.

## Decision

Ficam fora do MVP, conforme `PRODUCT.md` §4 e §5.3:

- diagnosticar TEA ou classificar grau de autismo;
- avaliar clinicamente a criança ou substituir terapia;
- prescrever atividades terapêuticas ou prometer melhora clínica;
- comparar crianças, criar ranking ou vender desempenho como resultado médico;
- coletar dados médicos desnecessários;
- usar IA para diagnóstico ou recomendações clínicas;
- rede social, marketplace e acompanhamento profissional completo (inclusive dashboard profissional ativo).

Resultados são sempre de **participação/desempenho dentro da atividade** (`PRODUCT.md` §26, §29). Gamificação é leve: estrelas, conquistas, coleções e comemorações suaves — sem competição, punição, perda de pontos ou pressão por sequência (`PRODUCT.md` §43).

## Alternatives Considered

### Incluir avaliação clínica ou recomendações de IA no MVP

- Prós: fluxo "completo" e aparente valor médico.
- Contras: carga regulatória, risco de privacidade de dados de crianças e quebra da proposta de ferramenta complementar.
- Rejeitado: o valor inicial está em acolhimento, previsibilidade e autonomia, não em tratamento.

### Manter o escopo implícito

- Prós: menos documentação.
- Contras: toda ideia nova parece caber; agentes relitigam decisões já tomadas.
- Rejeitado: `PRODUCT.md` já registra essas exclusões.

## Consequences

- Proposta em área excluída exige novo ADR antes da implementação.
- Microcopy não pode sugerir diagnóstico, evolução médica, cura, comparação ou culpa.
- A arquitetura MVVM não cria placeholders vazios para camadas ou tipos futuros — `professional` existe no modelo, mas permanece inativo (`PRODUCT.md` §11.1).
- Qualquer sistema de recomendação futuro é apresentado como sugestão não clínica (`PRODUCT.md` §51).
