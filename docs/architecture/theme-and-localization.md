# Tema, localização e componentes — contrato alvo

**Estado misto (28/11/2026):** os contratos de tokens semânticos claro/escuro, extensões de `BuildContext` e geração de mensagens pt/en estão implementados em `lib/core/theme/` e `lib/l10n/`. `MyApp` conecta os delegates e locales gerados, mas fixa pt-BR para manter as telas legadas no idioma atual; elas ainda não foram migradas para `context.l10n`. `ProjectsRouterApp`, isolado do bootstrap legado, aceita locale explícito para teste/host ou segue a resolução do sistema quando nulo; os estados de rota inexistente estão localizados em pt/en. A migração visual continua pendente. Ver [conceitos aprovados](../design/README.md).

## Contratos implementados

- `AppTheme.lightTheme` e `AppTheme.darkTheme` expõem `ThemeData` Material 3 com fonte Mulish, `ColorScheme` e a extensão tipada `AppThemeColors`.
- `AppThemeDimensions` é outra extensão tipada, exposta por `context.dimensions`, com gaps, paddings, espessuras de contorno/divisor, raios e medidas de componentes reutilizados. Os valores são os mesmos nos temas claro/escuro; a composição continua responsável por limites próprios de layout.
- `context.colors`, `context.textTheme` e `context.l10n` consultam o tema/localização no ancestral atual; não há estado global de tema ou `BuildContext` guardado.
- As cores fornecem papéis para fundo, superfícies, texto, contorno, foco, ação primária, seleção e fundos/textos de estados de sucesso, aviso, erro e informação. Os pares são sólidos; sobreposição/transparência e imagens ainda precisam de medição no contexto real.
- Seguindo a organização de `mletras/mobile-app`, os ARBs e as fontes geradas ficam juntos em `lib/l10n/`; `l10n.yaml` usa `app_pt.arb` como template. `AppLocalizations.supportedLocales` e `.localizationsDelegates` gerados são a configuração a fornecer à raiz. Não defina `MaterialApp.locale` para deixar a resolução seguir o locale do dispositivo; o locale pt é a preferência de fallback.
- Novos elementos podem ler `Theme.of(context)` por essas extensões e devem preservar o `MediaQuery.textScaler` recebido, sem conversão para escala fixa.

**Política dos arquivos gerados:** ARBs e `l10n.yaml` são a fonte editável; `lib/l10n/app_localizations*.dart` é gerado por Flutter 3.47.4 e permanece versionado porque o código importa essas classes diretamente. Não editar os Dart gerados à mão. Após alterar um ARB/configuração, executar `flutter pub get` e `flutter gen-l10n`, revisar o diff gerado e confirmar que outra geração na mesma versão reproduz os arquivos. A configuração inclui `format: true` para deixar a formatação determinística no checkout resolvido.

O fluxo ARB, delegates, locales e `flutter: generate: true` segue o [guia oficial Flutter de internacionalização](https://docs.flutter.dev/ui/internationalization) e a [referência do campo `generate`](https://docs.flutter.dev/tools/pubspec#generate-field).

`MyApp` agora fornece delegates/locales gerados, mas mantém `locale: pt-BR`; não habilita inglês visível nem migra os textos antigos. A raiz ainda aplica o tema legado e o `builder` limita a escala de texto a 1. Portanto, ainda não se afirma que o app tenha idioma selecionável, tema escuro/claro ativo ou suporte sistêmico à escala de fonte. A integração visual das telas legadas e a revisão do clamp permanecem pendentes.

`SharedResponsiveShell` em `lib/core/presentation/` oferece uma composição reutilizável sem substituir rotas ou telas: drawer modal em retrato; drawer persistente em paisagem larga; rail recolhido em paisagem intermediária, com fallback acessível para um único destino. `ProjectsFeatureShell` o usa na prévia isolada de lista e detalhe; a navegação legada continua sem integração. Os testes de widget cobrem constraints, seleção, Escape, redimensionamento com estado e escala fornecida ao shell; não validam visual em dispositivos/plataformas nem removem o clamp aplicado pela raiz do app.

### Dimensões semânticas

Os novos elementos da composição de projetos, do shell compartilhado e dos estados de rota consomem `context.dimensions`. `AppThemeDimensions.standard` fornece gaps de 4/6/8/12/16/20 logical pixels; paddings nomeados para página, card, estado vazio, aviso de prévia e badge; raios de card, badge e progresso; larguras de navegação compartilhadas; tamanho de ícones, progresso, contorno e divisor. `outlineWidth` define as bordas de cards, painéis e estado vazio. `dividerHeight` define o espaço vertical reservado pelo `Divider`, enquanto `dividerThickness` controla a espessura da linha. O tema permite `copyWith` e interpolação para que hosts e testes sobrescrevam dimensões sem mexer em widgets.

A grade desconta o padding horizontal efetivo da página e calcula colunas com `gapLarge`; o `Wrap` usa o mesmo token horizontal e verticalmente. A largura mínima de 320 logical pixels, o limite de três colunas e o breakpoint do shell continuam decisões locais da composição, não tokens globais. Uma regressão de widget substitui padding, gap, raio, largura de contorno e métricas do divisor e verifica a propagação em lista e detalhe. Outro teste percorre retrato 360×800 com escala de texto 1,8, drawer, lista e detalhe para combinações claro/escuro e pt-BR/en. Reproduziu overflow de 40 px na linha do estágio; ela agora quebra o status segundo as constraints disponíveis e passa nos quatro pares tema/idioma. A migração se limita ao código novo/migrado descrito; telas legadas que ainda usam medidas próprias não foram convertidas.

Verificação desta extensão: `fvm flutter test --no-pub test/features/projects/projects_preview_test.dart` passou com 8 testes; `fvm flutter analyze --no-pub` terminou sem issues; `fvm flutter test --no-pub` passou com 62 testes; `git diff --check` terminou sem achados. O detector Impeccable em `lib/app`, shell, tema, feature Projects e prévia retornou `[]`.

### Verificação desta fatia

Em cópia do workspace com Flutter 3.47.4:

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

Na fatia inicial de tema/localização, `analyze` terminou sem issues e `test` passou com 5 testes (4 novos de tema/localização/escala e o teste de widget existente). Em cópia limpa, `pub get` + `gen-l10n` geraram os três mesmos arquivos de `lib/l10n/`, com hashes idênticos. Os testes calculam contraste WCAG dos pares semânticos em superfícies sólidas, conferem os papéis do `ColorScheme`, renderizam pt/en por contexto e verificam texto ampliado. Nesta fatia do shell, Flutter 3.47.4 em cópia temporária com o `analysis_options.yaml` de `HEAD` terminou `flutter analyze --no-pub` sem issues e `flutter test --no-pub` com 11 testes passando; a geração l10n reproduziu os arquivos versionados. Não houve captura visual nem build/plataforma; as tarefas 10 e 22 permanecem abertas.

Hashes SHA-256 da geração reproduzida: `app_localizations.dart` `bc9e6302cf375944b402edfb46e66fd1722c08b275748d23bff40f247bdb9284`; `app_localizations_en.dart` `86950c2f18f70412d0124f89ee49e03aa8475932ef9fb404a98a78527f912651`; `app_localizations_pt.dart` `dabee2578831dac9028660210f2655b2e665d54cf8b3e85e195b0e9a15473bd5`. A cópia de validação usou o `analysis_options.yaml` rastreado no `HEAD`; o workspace tinha um bloco de exclusões não rastreado, que foi preservado. Todos os `pub get` desta fatia ocorreram nas cópias temporárias.

## Tema e contexto

Construir `ThemeData` claro e escuro com `ColorScheme`, tipografia e extensões de tema semânticas. Expor, por extensões tipadas sobre `BuildContext`, `context.colors` para papéis semânticos, `context.dimensions` para medidas recorrentes e `context.textTheme` para tipografia. Não usar `BuildContext` global. Cores e dimensões fora de widgets devem vir de configuração explícita, não de contexto global. ViewModels emitem estados e falhas sem definir cores, dimensões visuais ou textos traduzidos.

Papéis mínimos: fundo da página; superfícies e sobreposições; texto primário/secundário; bordas e foco; ação primária e conteúdo sobre ela; sucesso, aviso, erro e informação com fundo/texto/ícone; seleção; sombras e transparência. Cada variante implementa todos os papéis. Não embutir cor de tema nas features. Estados de interação incluem normal, hover, foco, pressionado e desabilitado.

Pares de cor propostos para o tema: escuro texto `#F1F5FA` e secundário `#B9C8D8` sobre `#1C2633`; botão `#101820` sobre `#FFAC78`. Claro texto `#152236` e secundário `#43546B` sobre `#FFFFFF`; botão `#152236` sobre `#FFAC78`. Testes anteriores dos pares sólidos dão respectivamente 13,96:1, 8,96:1, 9,73:1 e 15,98:1, 7,72:1, 8,69:1. Validar estados e fundos reais; transparência e blur mudam o resultado. Buscar WCAG AA: texto comum 4,5:1, texto grande e componentes/indicadores necessários 3:1 conforme aplicação. Verificar também contraste da indicação de foco, componentes e conteúdo sobre imagens. Ícones e rótulos acompanham cores de status.

## Internacionalização

Usar recursos Flutter gerados, com arquivos ARB para português e inglês, delegates e locales configurados; expor `context.l10n` na árvore de widgets. Texto da interface e mensagens novas entram em ambos os idiomas, com placeholders tipados, pluralização e formatação local de datas/números/moeda. ViewModels expõem códigos de erro ou tipos; apresentação traduz. Conteúdo do usuário não é traduzido automaticamente. Preferência de idioma, fallback e comportamento de locale devem ser definidos e testados; não prometer tradução automática nem vincular moeda ao idioma. Verificar textos extensos e mudanças de idioma sem reinício.

## Shared e layout

Criar os componentes compartilhados conforme uso comprovado: `SharedButton`, `SharedCard`, `SharedStatusTag`, campos, feedback, estados vazio/carregando/erro e navegação. Nomes são exemplos, não stubs obrigatórios. Cada componente aceita dados e callbacks, aplica semântica e estados e não contém regras de uma feature. Usar componentes Material acessíveis como base quando possível; evitar wrappers que só renomeiam widgets.

Dois modos pelo viewport: retrato e paisagem. Em paisagem, manter a composição em largura intermediária e reduzir colunas de acordo com largura útil; drawer recolhido por padrão quando necessário. Em retrato, reorganizar em fluxo vertical e abrir o mesmo drawer de navegação por ícone no topo, tanto na Web quanto no mobile; não usar barra inferior de navegação. O cabeçalho reúne botão do drawer, marca e ações globais pertinentes; adaptar ações à largura disponível sem remover acesso ou rótulos acessíveis. O drawer sobrepõe o conteúdo quando não houver espaço, com fechar, barreira, foco e retorno acessíveis; manter também a ação de voltar nos detalhes quando aplicável. Usar `LayoutBuilder`/constraints locais, dimensões mínimas por conteúdo e safe areas. Não escalar interface inteira proporcionalmente, nem bloquear escala de fonte. Preservar estado, foco e rolagem na transição sempre que viável. Testar toque, teclado, leitores de tela, tamanhos, redução de movimento e estados sem depender apenas de screenshots.
