# PRODUCT.md --- Ninho

> Aplicativo mobile de apoio, atividades, rotina e desenvolvimento de
> habilidades para crianças e adolescentes com TEA, com participação de
> pais/responsáveis e possibilidade futura de uso por profissionais
> especializados.

## 1. Visão do produto

### 1.1 Nome

**Ninho**

### 1.2 Tagline

**Aprender, explorar e crescer no seu ritmo.**

### 1.3 Propósito

O Ninho é um aplicativo mobile desenvolvido em Flutter para oferecer um
ambiente simples, previsível, acessível e acolhedor no qual crianças e
adolescentes com Transtorno do Espectro Autista (TEA) possam realizar
atividades lúdicas e educativas, organizar rotinas e acompanhar sua
participação.

O aplicativo também oferece aos pais ou responsáveis ferramentas para
configurar a experiência, criar rotinas, selecionar atividades,
acompanhar histórico e visualizar informações de participação.

O produto deve ser entendido como uma **ferramenta complementar de
apoio**. Não é uma ferramenta de diagnóstico, não substitui
profissionais de saúde, educação ou terapia e não deve prometer
tratamento, cura ou evolução clínica.

---

# 2. Problema

Famílias podem ter dificuldade para encontrar, organizar e acompanhar
atividades simples que possam fazer parte da rotina de uma criança ou
adolescente com TEA.

Também existe uma oportunidade de transformar atividades dispersas em
uma experiência digital:

- previsível;
- acessível;
- personalizável;
- visual;
- simples;
- segura;
- não competitiva.

O Ninho pretende centralizar atividades, rotina e acompanhamento de
participação em uma experiência única.

---

# 3. Objetivos do MVP

O MVP deve validar se o Ninho consegue:

1.  Oferecer atividades simples e interativas.
2.  Permitir que uma criança/adolescente navegue com pouca ajuda.
3.  Permitir que o responsável configure o perfil.
4.  Permitir criar uma rotina visual.
5.  Registrar atividades realizadas.
6.  Apresentar progresso de forma não clínica.
7.  Permitir personalizar estímulos visuais e sonoros.
8.  Oferecer conteúdo educativo básico aos responsáveis.
9.  Criar uma base arquitetural preparada para novas atividades.
10. Validar a proposta antes de adicionar funcionalidades complexas.

---

# 4. Não objetivos do MVP

O MVP não deve:

- diagnosticar TEA;
- classificar grau de autismo;
- avaliar clinicamente a criança;
- substituir terapia;
- prescrever atividades terapêuticas;
- prometer melhora clínica;
- comparar crianças;
- criar ranking;
- vender desempenho como resultado médico;
- coletar dados médicos desnecessários;
- implementar uma rede social;
- implementar marketplace;
- implementar acompanhamento profissional completo;
- utilizar IA para diagnóstico ou recomendações clínicas.

---

# 5. Público-alvo

## 5.1 Criança/adolescente

Experiência principal de consumo.

Objetivos:

- realizar atividades;
- seguir uma rotina;
- explorar conteúdos adequados;
- visualizar conquistas;
- receber feedback positivo;
- desenvolver autonomia na utilização do aplicativo.

A interface deve considerar diferentes necessidades de suporte. O
produto não deve assumir que todas as pessoas com TEA possuem as mesmas
características.

## 5.2 Pais/responsáveis

Objetivos:

- configurar o perfil;
- definir preferências;
- criar rotinas;
- selecionar atividades;
- acompanhar participação;
- consultar histórico;
- acessar conteúdos educativos.

## 5.3 Profissionais

Não faz parte do fluxo principal do MVP.

A arquitetura deve permitir uma futura experiência para profissionais
autorizados, mas o MVP não precisa implementar dashboard profissional.

---

# 6. Princípios do produto

## 6.1 Acolhimento

O Ninho deve parecer um espaço seguro, não uma ferramenta médica.

## 6.2 Previsibilidade

A navegação, posicionamento dos elementos e comportamento dos
componentes devem ser consistentes.

## 6.3 Baixa estimulação

Evitar excesso de animações, cores, sons, notificações e elementos
simultâneos.

## 6.4 Autonomia

A criança/adolescente deve conseguir realizar o máximo possível sem
depender do responsável.

## 6.5 Personalização

Sons, animações, contraste, tamanho de texto e outras preferências devem
ser configuráveis.

## 6.6 Linguagem positiva

O produto não deve utilizar culpa, punição ou comparação.

## 6.7 Não clínico

Resultados devem representar participação ou desempenho dentro da
atividade, nunca diagnóstico ou evolução médica.

---

# 7. Stack e arquitetura

> **Nota de arquitetura (2026-11-24):** por decisão explícita do owner, a estrutura adotada é **MVVM** em `lib/` (`app/`, `core/`, `models/`, `viewmodels/`, `views/`), conforme [ADR-0001](docs/adr/0001-mvvm-architecture.md) e `docs/architecture/`. Esta seção mantém a sugestão inicial como registro histórico; em caso de conflito, prevalece o ADR-0001.

## 7.1 Tecnologia

- Flutter
- Dart
- Material 3 como base visual, com Design System próprio
- Arquitetura MVVM (View, ViewModel, Model) — ver ADR-0001
- Gerenciamento de estado desacoplado da UI (ViewModels)
- Persistência local no MVP
- Testes unitários e de widgets
- Preparação para sincronização futura

A escolha de biblioteca específica para gerenciamento de estado deve ser
feita na fase técnica, priorizando simplicidade, testabilidade e
manutenção.

## 7.2 Arquitetura sugerida

> Estrutura atualizada por ADR-0001 (MVVM). A estrutura feature-first abaixo foi a sugestão inicial.

```text
lib/
├── app/                 # casca: app.dart, router/, theme/
├── core/                # primitivos compartilhados sem regra de negócio
│   ├── accessibility/
│   ├── constants/
│   ├── design_system/
│   ├── storage/
│   └── utils/
├── models/              # Model: entidades, repositórios, datasources
├── viewmodels/          # ViewModel: estado e ações por tela/fluxo
└── views/               # View: screens/ e widgets/
    ├── screens/
    └── widgets/
```

A View não deve conter regras de negócio complexas. ViewModels não importam widgets nem `BuildContext`; Models não importam View/ViewModel. Detalhes em [ADR-0001](docs/adr/0001-mvvm-architecture.md) e [`docs/architecture/layers.md`](docs/architecture/layers.md).

---

# 8. Navegação principal

A navegação principal do usuário será:

```text
Início
Atividades
Rotina
Progresso
Perfil
```

A Bottom Navigation deve utilizar ícone + texto.

Não depender exclusivamente de ícones.

---

# 9. Fluxo geral do MVP

```text
Splash
  ↓
Onboarding
  ↓
Seleção de perfil
  ↓
Login/Cadastro
  ↓
Configuração do perfil
  ↓
Preferências sensoriais
  ↓
Home
  ├── Atividades
  │     ├── Detalhes
  │     ├── Execução
  │     └── Resultado
  │
  ├── Rotina
  │     └── Criar/Editar rotina
  │
  ├── Progresso
  │
  └── Perfil
        ├── Perfil da criança
        ├── Acessibilidade
        └── Notificações
```

---

# 10. Identidade visual

## 10.1 Conceito

A identidade deve comunicar:

- segurança;
- acolhimento;
- calma;
- desenvolvimento;
- autonomia;
- inclusão.

## 10.2 Paleta inicial

```text
Primary:       #0F766E
Secondary:     #10B981
Background:    #F8FAFC
Surface:       #FFFFFF
Text Primary:  #1E293B
Text Secondary:#64748B
Highlight:     #FBBF24
Warning:       #F97316
Error:         #EF4444
```

As cores devem ser utilizadas com parcimônia.

## 10.3 Componentes

Criar Design System para:

- Button;
- SecondaryButton;
- IconButton;
- Card;
- ActivityCard;
- RoutineCard;
- ProgressCard;
- AchievementCard;
- Avatar;
- SearchBar;
- FilterChip;
- ProgressBar;
- Toggle;
- Dialog;
- BottomNavigation;
- TopBar;
- EmptyState;
- ErrorState;
- ContentCard.

---

# 11. Modelo de dados inicial

## 11.1 User

```text
id
name
email
role
createdAt
updatedAt
```

Roles:

```text
child
guardian
professional
```

Professional pode existir no modelo, mas não precisa estar ativo no MVP.

## 11.2 ChildProfile

```text
id
name
birthDate
avatar
createdAt
updatedAt
```

Evitar armazenar informações médicas que não sejam necessárias.

## 11.3 UserPreferences

```text
soundEnabled
animationMode
feedbackMode
contrastMode
fontScale
```

## 11.4 Activity

```text
id
title
description
category
difficulty
estimatedMinutes
objective
instructions
isFavorite
```

Categorias:

```text
attention
memory
emotions
communication
social
autonomy
motor
```

## 11.5 ActivitySession

```text
id
activityId
startedAt
completedAt
duration
attempts
correctAnswers
totalQuestions
completed
```

## 11.6 Routine

```text
id
name
description
isActive
createdAt
updatedAt
```

## 11.7 RoutineItem

```text
id
routineId
title
description
icon
order
completed
completedAt
```

## 11.8 Achievement

```text
id
title
description
icon
unlockedAt
```

---

# 12. Tela 01 --- Splash

## Objetivo

Apresentar a identidade do Ninho enquanto a aplicação inicializa.

## Elementos

- Logo;
- Nome Ninho;
- Tagline;
- Ilustração suave.

## Regras

- Não utilizar animações intensas.
- Não bloquear o usuário desnecessariamente.
- Deve desaparecer automaticamente após inicialização.

---

# 13. Tela 02 --- Onboarding 1

## Título

**Um espaço para aprender no seu ritmo**

## Objetivo

Explicar a proposta de atividades.

## Conteúdo

"Atividades simples e divertidas para explorar novas habilidades."

## CTA

**Continuar**

---

# 14. Tela 03 --- Onboarding 2

## Título

**Organize seu dia de forma visual**

## Objetivo

Mostrar a proposta de rotina.

## Conteúdo

"Monte uma rotina com pequenas etapas e acompanhe o que já foi feito."

## CTA

**Continuar**

---

# 15. Tela 04 --- Onboarding 3

## Título

**Cada pequena conquista importa**

## Objetivo

Explicar o acompanhamento de participação.

## Conteúdo

"Acompanhe suas atividades e descubra o que funciona melhor para você."

## CTA

**Começar**

## Secundário

**Já tenho uma conta**

---

# 16. Tela 05 --- Seleção de perfil

## Objetivo

Identificar o tipo de experiência.

## Cards

### Criança/adolescente

Realizar atividades e acompanhar rotina.

### Responsável

Configurar e acompanhar.

### Profissional

Exibir "Em breve" no MVP.

---

# 17. Tela 06 --- Login

## Campos

- E-mail;
- Senha.

## Ações

- Entrar;
- Esqueci minha senha;
- Criar conta.

## Regras

A tela deve ser simples e acessível.

---

# 18. Tela 07 --- Cadastro

## Campos

- Nome;
- E-mail;
- Senha;
- Confirmação de senha.

## Consentimento

Checkbox obrigatório:

"Li e concordo com os termos de uso e política de privacidade."

---

# 19. Tela 08 --- Configuração do perfil da criança

## Objetivo

Criar a identidade da criança/adolescente dentro do aplicativo.

## Campos

- Nome;
- Idade/data de nascimento;
- Avatar;
- Preferências;
- Atividades favoritas.

## Regra

Deve existir:

**Configurar depois**

Não exigir informações desnecessárias.

---

# 20. Tela 09 --- Preferências sensoriais

## Objetivo

Adaptar a experiência.

## Configurações

### Sons

Ativado/desativado.

### Animações

- Normal;
- Reduzidas;
- Desativadas.

### Feedback

- Visual;
- Visual + som.

### Contraste

- Normal;
- Alto.

### Texto

- Normal;
- Grande;
- Muito grande.

---

# 21. Tela 10 --- Home criança/adolescente

## Objetivo

Ser o ponto de entrada para a experiência diária.

## Header

Na Home infantil, exibir “Olá, Lucas!” e, abaixo, “Bom dia!”, “Boa tarde!”
ou “Boa noite!”, conforme a hora local (05h, 12h e 18h marcam as transições).
Usar primeiro o nome do perfil infantil e, se não estiver preenchido, o
primeiro nome da conta ativa. Sem nome disponível, exibir só a saudação por
horário, sem deduzir o nome do e-mail ou usar dados de outra sessão.
Na Home do responsável, manter a saudação em uma linha com o nome da conta
ativa quando disponível.

Subtexto:

"O que vamos fazer hoje?"

## Card de rotina

Mostrar:

- quantidade concluída;
- quantidade total;
- barra de progresso.

CTA:

**Ver rotina**

## Continue

Mostrar atividade em andamento.

## Para você

Categorias:

- Atenção;
- Memória;
- Emoções;
- Comunicação.

## Conquistas

Mostrar uma pequena conquista recente.

---

# 22. Tela 11 --- Home responsável

## Objetivo

Dar visão rápida do dia da criança.

## Header

"Olá, Ana 👋"

## Resumo

- Atividades;
- Tempo;
- Rotina concluída.

## Atividades recentes

Mostrar últimas sessões.

## Sugestão

Uma atividade recomendada de forma não clínica.

Exemplo:

"Que tal experimentar uma atividade de reconhecimento de emoções?"

---

# 23. Tela 12 --- Atividades

## Objetivo

Explorar o catálogo.

## Elementos

- Título;
- Busca;
- Filtros;
- Lista/grid de atividades.

## Filtros

- Todas;
- Atenção;
- Memória;
- Emoções;
- Comunicação;
- Social;
- Autonomia.

## ActivityCard

Mostrar:

- imagem;
- nome;
- categoria;
- dificuldade;
- tempo.

---

# 24. Tela 13 --- Detalhes da atividade

## Objetivo

Explicar a atividade antes de começar. No redesign V2, o cabeçalho reúne ilustração, nome, categoria, duração e dificuldade; o painel seguinte agrupa o objetivo e as instruções numeradas.

## Informações

- Nome;
- Categoria;
- Dificuldade;
- Tempo;
- Objetivo;
- O que será praticado;
- Instrução.

## CTAs

**Começar atividade**

**Adicionar à rotina**

---

# 25. Tela 14 --- Execução da atividade

## Objetivo

Executar a atividade com mínima distração.

## Regras

- Mostrar somente informações necessárias.
- Área de interação grande.
- Feedback claro.
- Evitar elementos decorativos excessivos.
- Permitir sair com confirmação antes de abandonar uma atividade em andamento.
- No Encontre os Pares, mostrar as cartas reveladas na prévia. A criança pode começar imediatamente ou escolher a opção de três segundos; a contagem não é obrigatória.
- Durante a partida, mostrar o número de pares encontrados junto à barra de progresso e identificar acertos também por ícone e texto.

Exemplo:

```text
Encontre os pares

1 de 6 pares encontrados

[ card ] [ card ]
[ card ] [ card ]

Sair
```

---

# 26. Tela 15 --- Resultado

## Objetivo

Encerrar a sessão de maneira positiva, sem ranking. Separar a mensagem de conclusão do resumo da partida e manter ações de jogar novamente e voltar claramente distintas.

## Conteúdo

"Você completou a atividade."

Mostrar:

- tempo;
- tentativas;
- acertos;
- progresso.

## CTAs

**Fazer novamente**

**Voltar para atividades**

## Regra

Nunca transformar o resultado em avaliação clínica.

---

# 27. Tela 16 --- Rotina

## Visual v2

Agrupar a data, o nome, o progresso textual e a primeira etapa pendente
em um resumo. Usar cartões de etapas com rótulo e ícone de estado; o modo
de alto contraste mantém os contornos. Sem uma rotina, oferecer um caminho
direto para criar.

## Objetivo

Mostrar o dia visualmente.

## Exemplo

```text
Hoje · Segunda-feira

✓ Acordar
✓ Escovar os dentes
✓ Tomar café
○ Preparar mochila
○ Ir para escola
```

Cada etapa deve possuir:

- ícone;
- título;
- estado;
- ação de conclusão.

---

# 28. Tela 17 --- Criar/editar rotina

## Visual v2

Separar os dados da rotina das etapas numeradas, com campos claros e ações
de reordenação explícitas. Salvar fica no rodapé quando há espaço e dentro
da área rolável quando o teclado ou o texto ampliado reduz a altura útil.

## Objetivo

Permitir que o responsável monte uma rotina.

## Campos

- Nome;
- descrição;
- etapas.

## Ações

- Adicionar etapa;
- Reordenar;
- Editar;
- Remover.

## CTA

**Salvar rotina**

---

# 29. Tela 18 --- Progresso criança/adolescente

## Visual v2

Mostrar o período e um resumo de atividades realizadas, tempo e dias
ativos, seguido de conquistas. A barra de dias tem denominador explícito
apenas em “Esta semana”; “Tudo” mostra somente o total.

## Objetivo

Apresentar participação de forma simples.

## Dados

- atividades realizadas;
- tempo;
- dias ativos;
- conquistas.

## Linguagem

Usar:

"Atividades realizadas"

Não usar:

"Nível de TEA".

Usar:

"Você praticou memória 4 vezes esta semana."

Não usar:

"Sua memória melhorou 40%."

---

# 30. Tela 19 --- Progresso responsável

## Visual v2

Além do resumo por período, agrupar categorias e sessões recentes.
O Histórico mantém os registros agrupados por data, com nome, categoria,
etapas concluídas e duração. Não muda o escopo de dados por perfil.

## Objetivo

Fornecer uma visão mais detalhada.

## Cards

- Atividades;
- Tempo;
- Dias ativos.

## Categorias

Mostrar distribuição das atividades por categoria.

## Histórico

Mostrar sessões agrupadas por data.

---

# 31. Tela 20 --- Conquistas

## Objetivo

Celebrar participação.

## Exemplos

### Primeira atividade

"Você completou sua primeira atividade."

### Primeiros passos

"Você completou 5 atividades."

### Semana ativa

"Você realizou atividades em 5 dias."

## Regra

Não utilizar ranking ou comparação.

---

# 32. Tela 21 --- Conteúdos

## Objetivo

Oferecer conteúdo educativo aos responsáveis.

## Categorias

- Rotina;
- Comunicação;
- Autonomia;
- Organização;
- Atividades;
- Estratégias do dia a dia.

## Cards

Mostrar:

- imagem;
- título;
- categoria;
- tempo de leitura;
- resumo.

---

# 33. Tela 22 --- Detalhe do conteúdo

## Estrutura

- título;
- categoria;
- tempo de leitura;
- imagem;
- conteúdo;
- listas;
- exemplos;
- aviso quando necessário.

## Regra

Conteúdo de saúde deve deixar claro que informação educativa não
substitui orientação profissional.

---

# 34. Tela 23 --- Perfil

## Objetivo

Centralizar configurações.

## Opções

- Perfil da criança;
- Preferências;
- Acessibilidade;
- Notificações;
- Privacidade;
- Segurança;
- Ajuda;
- Sobre;
- Sair.

---

# 35. Tela 24 --- Perfil da criança

## Dados

- Avatar;
- Nome;
- Idade;
- Preferências;
- Favoritos.

## Ações

Editar perfil.

---

# 36. Tela 25 --- Acessibilidade

## Configurações

- reduzir animações;
- sons;
- feedback;
- contraste;
- tamanho de texto.

## Regra

As mudanças devem ser aplicadas de maneira previsível e imediata quando
possível.

---

# 37. Tela 26 --- Notificações

## Objetivo

Permitir lembretes opcionais.

## Tipos

- atividade;
- rotina;
- recomendação.

## Linguagem

Nunca usar culpa.

Evitar:

"Você perdeu sua sequência."

Preferir:

"Que tal fazer uma atividade hoje?"

---

# 38. Estados vazios

Implementar estados vazios para:

## Atividades

"Você ainda não realizou nenhuma atividade."

CTA:

**Explorar atividades**

## Rotina

"Crie uma rotina para organizar seu dia."

CTA:

**Criar rotina**

## Conquistas

"Suas conquistas aparecerão aqui."

---

# 39. Estados de erro

Mensagens devem ser simples.

Exemplo:

"Ops, não conseguimos carregar suas atividades."

CTA:

**Tentar novamente**

Nunca expor stack traces ou erros técnicos ao usuário.

---

# 40. Modal de confirmação

Exemplo:

**Sair da atividade?**

"Seu progresso desta atividade poderá ser perdido."

CTAs:

**Continuar atividade**

**Sair**

---

# 41. Sistema de atividades

O sistema deve ser modular.

Cada atividade deve implementar uma interface comum conceitual:

```text
Activity
├── metadata
├── instructions
├── start
├── interaction
├── feedback
└── result
```

Isso permite adicionar novas atividades sem alterar o restante do
aplicativo.

---

# 42. Atividades iniciais do MVP

O MVP deve possuir um conjunto pequeno, mas representativo.

## Memória

**Encontre os pares**

Objetivo:

Associação visual e memória.

## Atenção

**Encontre o objeto**

Objetivo:

Identificação e atenção seletiva.

## Emoções

**Como ele está se sentindo?**

Objetivo:

Reconhecimento de emoções em situações simples.

## Sequência

**O que vem depois?**

Objetivo:

Reconhecimento de padrões.

## Autonomia

**Minha rotina da manhã**

Objetivo:

Ordenação visual de atividades.

---

# 43. Gamificação

A gamificação deve ser leve.

## Permitido

- estrelas;
- conquistas;
- coleções;
- progresso;
- comemorações suaves.

## Proibido

- ranking;
- competição;
- comparação;
- punição;
- perda de pontos;
- pressão por sequência;
- mensagens que gerem culpa.

---

# 44. Acessibilidade

O MVP deve considerar:

- contraste;
- tamanho de fonte;
- áreas de toque;
- redução de movimento;
- controle de sons;
- feedback visual;
- feedback sonoro opcional;
- navegação consistente;
- sem dependência exclusiva de cor.

A aplicação deve respeitar as APIs de acessibilidade do sistema
operacional sempre que possível.

---

# 45. Privacidade e LGPD

Como o produto pode ser utilizado por crianças e adolescentes,
privacidade deve ser considerada desde o início.

Princípios:

- minimização de dados;
- consentimento adequado;
- controle pelo responsável;
- transparência;
- exclusão de dados;
- proteção de acesso;
- armazenamento seguro.

Não coletar informações médicas que não sejam necessárias ao
funcionamento do MVP.

O aplicativo não deve inferir diagnóstico ou condição clínica a partir
do comportamento do usuário.

---

# 46. Persistência

O MVP pode começar com persistência local.

Dados locais:

- perfil;
- preferências;
- atividades;
- sessões;
- rotina;
- conquistas;
- configurações.

A arquitetura deve permitir posteriormente:

```text
Local Data
    ↓
Repository
    ↓
Remote Data Source
```

sem reescrever a camada de apresentação.

---

# 47. Offline-first

Sempre que possível, as atividades do MVP devem funcionar sem conexão.

A experiência de realizar uma atividade não deve depender de internet.

Sincronização pode ser adicionada posteriormente.

---

# 48. Testes

## Unitários

Testar:

- regras de progresso;
- conclusão de atividade;
- cálculo de duração;
- rotina;
- desbloqueio de conquistas;
- preferências.

## Widget tests

Testar:

- ActivityCard;
- RoutineCard;
- ProgressCard;
- BottomNavigation;
- telas principais;
- estados vazios;
- estados de erro.

## Integração

Testar fluxos principais:

```text
Onboarding → Cadastro → Configuração → Home
```

```text
Home → Atividade → Execução → Resultado
```

```text
Home → Rotina → Criar → Concluir etapa
```

---

# 49. Critérios de aceite do MVP

O MVP será considerado funcional quando:

- [ ] Usuário consegue iniciar o aplicativo.
- [ ] Usuário consegue passar pelo onboarding.
- [ ] Responsável consegue criar perfil.
- [ ] Criança/adolescente possui perfil configurado.
- [ ] Preferências sensoriais podem ser alteradas.
- [ ] Home apresenta informações relevantes.
- [ ] Atividades podem ser listadas.
- [ ] Usuário consegue abrir detalhes.
- [ ] Usuário consegue executar uma atividade.
- [ ] Resultado da atividade é registrado.
- [ ] Atividade aparece no histórico.
- [ ] Rotina pode ser criada.
- [ ] Etapas da rotina podem ser concluídas.
- [ ] Progresso é calculado.
- [ ] Conquistas são desbloqueadas.
- [ ] Conteúdos podem ser visualizados.
- [ ] Acessibilidade pode ser configurada.
- [ ] Estados vazios existem.
- [ ] Estados de erro existem.
- [ ] Dados persistem localmente.
- [ ] Testes das principais regras estão implementados.

---

# 50. Roadmap

## Fase 01 --- Foundation

- Criar projeto Flutter;
- Configurar arquitetura;
- Configurar tema;
- Criar Design System;
- Configurar navegação;
- Configurar persistência;
- Configurar testes.

## Fase 02 --- Onboarding e perfil

- Splash;
- Onboarding;
- Seleção de perfil;
- Cadastro;
- Perfil da criança;
- Preferências.

## Fase 03 --- Home

- Home criança;
- Home responsável;
- Cards;
- Resumo diário.

## Fase 04 --- Atividades

- Catálogo;
- Filtros;
- Detalhes;
- Motor de atividades;
- Primeiras atividades;
- Resultado.

## Fase 05 --- Rotina

- Lista;
- Criar rotina;
- Editar;
- Concluir etapas.

## Fase 06 --- Progresso

- Histórico;
- Métricas de participação;
- Conquistas.

## Fase 07 --- Conteúdo

- Biblioteca;
- Detalhes;
- Conteúdos iniciais.

## Fase 08 --- Acessibilidade

- Sons;
- Animações;
- Contraste;
- Texto;
- Feedback.

## Fase 09 --- Qualidade

- Testes;
- Acessibilidade;
- Performance;
- Persistência;
- Tratamento de erros.

---

# 51. Futuro do produto

Depois da validação do MVP, avaliar:

- conta em nuvem;
- sincronização entre dispositivos;
- múltiplos responsáveis;
- perfis de profissionais;
- compartilhamento autorizado;
- relatórios;
- mais atividades;
- comunicação alternativa e aumentativa;
- recomendações personalizadas;
- funcionamento multiplataforma;
- notificações inteligentes;
- conteúdos por faixa etária;
- biblioteca de atividades configuráveis.

Qualquer sistema de recomendação deve ser apresentado como sugestão e
não como recomendação médica.

---

# 52. Diretriz final de produto

O Ninho deve ser construído com uma ideia central:

> **Não tentar "consertar" a criança. Criar um ambiente que ajude a
> criança a explorar, aprender, se organizar e desenvolver autonomia no
> seu próprio ritmo.**

Cada funcionalidade deve ser avaliada com três perguntas:

1.  Isso ajuda o usuário a realizar uma atividade ou organizar sua
    rotina?
2.  Isso aumenta autonomia ou reduz uma dificuldade prática?
3.  Isso pode ser feito de maneira simples, segura, acessível e não
    clínica?

Se a resposta for não, a funcionalidade deve ser questionada antes de
entrar no MVP.

O produto deve priorizar **qualidade da experiência, acessibilidade,
previsibilidade e utilidade real** em vez de quantidade de
funcionalidades.
