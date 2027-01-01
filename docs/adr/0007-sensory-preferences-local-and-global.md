# ADR-0007: Preferências sensoriais locais e aplicação global

## Status

Accepted

## Date

2026-11-25

## Context

A issue #9 exige preferências sensoriais iniciais (sons, animações, feedback, contraste e tamanho do texto), aplicação imediata e previsível, persistência local e carregamento na inicialização (`PRODUCT.md` §20, §36). Não há assets de áudio nem eventos de feedback no MVP; o produto também não pode fazer inferência clínica (`PRODUCT.md` §4). O [ADR-0005](0005-shared-preferences-for-local-flags.md) cobre apenas flags simples e o [ADR-0006](0006-shared-preferences-for-minimal-child-profile.md) cobre o perfil mínimo da criança. O [ADR-0002](0002-local-first-persistence.md) exige que a apresentação não saiba onde o dado é gravado.

## Decision

Usar a dependência já existente `shared_preferences` para gravar **um único objeto JSON** na chave `sensory_preferences`, atrás de `SensoryPreferencesRepository` e `SensoryPreferencesLocalDataSource`. A entidade `SensoryPreferences` contém apenas cinco escolhas não clínicas: `soundMode`, `animationMode`, `feedbackMode`, `contrastMode` e `textSize`, cada uma com id estável, rótulo em pt-BR e valor padrão. Valores desconhecidos ou tipos inesperados no JSON caem no padrão correspondente, sem quebrar a leitura.

O estado é global, não de uma tela isolada: `main()` cria `SensoryPreferencesViewModel`, carrega as escolhas e só então chama `runApp`. A casca da app reconstrói tema e `MediaQuery` sempre que o ViewModel notifica. Cada mudança é **aplicada antes** da persistência terminar; as gravações são serializadas na ordem das mudanças e falhas viram mensagem humana. Assim, quando várias mudanças correm juntas, a última vence mesmo que uma gravação anterior termine depois. Após uma falha, tocar a mesma escolha novamente repete a gravação.

A aplicação global usa recursos já disponíveis, sem nova dependência:

- alto contraste, no sistema ou no app, ativa o tema de alto contraste mantendo tipografia e formas Serene Nest;
- `textSize` multiplica o tamanho que o sistema calcula para cada fonte (1.0 / 1.2 / 1.4), sem substituir a curva de escala do aparelho por uma escala linear;
- vale o ajuste mais restritivo de movimento entre aparelho e app; tema, transições e telas que leem `MediaQuery` usam a mesma decisão. Quando desativado, a troca de rota e de tema é instantânea;
- o padrão de animação é **reduzida**, evitando movimento automático agressivo;
- `SensoryPreferencesScope` expõe as escolhas para futuros eventos de feedback sonoro. Nenhum áudio é reproduzido nesta issue e nenhum asset é adicionado.

Os dois CTAs ("Salvar preferências e continuar" e "Configurar isso mais tarde") levam à Home. As escolhas já feitas são aplicadas e salvas automaticamente; adiar não apaga nem impõe obrigatoriedade.

## Alternatives Considered

### Estado apenas em memória

Simplificaria o código, mas as escolhas não sobreviveriam ao reinício e contrariaria a issue #9.

### Uma chave de `shared_preferences` por preferência

Facilitaria leitura individual, porém espalharia cinco chaves e exigiria mais código de migração; um único JSON segue o padrão do perfil da criança (ADR-0006).

### `TextScaler` absoluto (1.0 / 1.2 / 1.4)

Seria mais simples, mas zeraria a ampliação definida no sistema operacional para quem escolhesse "Normal", contrariando WCAG. A multiplicação preserva a preferência do dispositivo.

### Tocar som do sistema ao salvar

Daria feedback imediato, mas não há evento de feedback modelado no MVP e exigiria decidir origem do áudio. As escolhas ficam persistidas e expostas para uma issue futura.

## Consequences

- Nenhuma dependência ou skill nova é adicionada.
- O ViewModel não conhece widgets nem rotas; a View não conhece a chave nem a biblioteca de persistência.
- Testes usam `SharedPreferences.setMockInitialValues`, seguindo a convenção existente, e cobrem aplicação no bootstrap, mudanças em tempo real, integração com o jogo e escala não linear em tela estreita.
- A tela de splash passou a rolar quando o texto ampliado não cabe, para evitar overflow causado pelo novo escalonamento global.
- Trocar a persistência no futuro exige alterar apenas datasource e repositório (ADR-0002).
- Som e feedback sonoro continuam sem efeito prático até que existam eventos de feedback no app.
- Qualquer campo novo de preferência precisa de revisão de privacidade e não pode virar dado clínico.
