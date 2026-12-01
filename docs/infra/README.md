# Infraestrutura e execução

**Estado:** Flutter 3.47.4 está fixado em `.fvmrc`. Analyze e teste do seletor passaram em cópia. Build Web passou anteriormente, mas não valida execução nem persistência. No checkout, Android continua com Gradle 7.6.3/AGP 7.3.0/KGP 1.7.10; essa combinação falha com o JDK 25 selecionado pelo Flutter. Uma matriz experimental (Gradle 8.14/AGP 8.11.1/KGP 2.2.20/JDK 17) gerou APK debug em cópia após atualizar `path_provider_android` 2.2.2→2.2.23 apenas no lock da cópia. O build emitiu aviso de que KGP 2.2.20 pode divergir do Kotlin DSL 2.0.21 embutido; configuração e dependência candidatas aguardam revisão e não foram aplicadas ao checkout. Tentativas anteriores com Gradle 7.6.3/AGP 7.3.1/KGP 2.2.20 e template AGP9 falharam, conforme [relatório](../specs/modernizacao/baseline-2026-11-28.md). iOS `build --no-codesign` passou em cópia com Xcode 27.2 após Flutter elevar o deployment target de 13 para 15; essa redução de suporte precisa de revisão de produto. Runtime Web e execução/assinatura iOS ainda não foram validados.

**Rechecagem em 28/11/2026:** `fvm flutter --version` e `fvm flutter doctor -v` confirmaram Flutter 3.47.4/Dart 3.13.3 e toolchains locais disponíveis; `fvm flutter analyze --no-pub` passou sem issues e `fvm flutter test --no-pub` passou com 22 testes. `fvm flutter build web --no-pub` compilou em 17,7 s, com avisos de APIs de bootstrap depreciadas e dependências incompatíveis com WASM. Por erro na troca do diretório de trabalho, `pub get` e o build Web foram executados na raiz, não na cópia descartável planejada. O manifesto permaneceu igual ao estado prévio e não foi solicitada atualização de pacote. O lockfile já aparecia modificado; o SHA-256 atual coincide com a resolução validada em uma cópia isolada anterior, sem diferença de conteúdo observada. `build/web` é artefato ignorado. Nenhum build nativo foi repetido nesta rechecagem. Não se inferem runtime Web, armazenamento Web ou suporte Web do banco a partir da compilação. Consulte o registro detalhado na [baseline](../specs/modernizacao/baseline-2026-11-28.md).

Na baseline original, o manifesto aceitava Dart >=3.3.3. A composição Riverpod/GoRouter elevou essa faixa: a resolução completa atual com Flutter 3.47.4/Dart 3.13.3 grava Dart >=3.13.0 e Flutter >=3.47.0 no lockfile, agora refletidos em `pubspec.yaml`.

### Riverpod e GoRouter — composição isolada

`flutter_riverpod ^3.5.0` e `go_router ^18.1.4` foram resolvidos com Flutter 3.47.4/Dart 3.13.3 para a composição isolada de rotas de projetos. As páginas oficiais dos pacotes indicam Dart mínimo 3.12; o grafo efetivamente resolvido pelo Flutter 3.47.4 grava Dart >=3.13.0 e Flutter >=3.47.0 no lockfile, então essas faixas também foram declaradas no manifesto. A prova de compatibilidade desta composição foi executada somente em Flutter 3.47.4; o limite .0 é a restrição mínima do grafo, não uma execução validada nessa versão. Riverpod documenta `flutter_riverpod` como pacote Flutter; GoRouter é publicado por `flutter.dev` e cobre URLs/deep links. [Riverpod — instalação](https://riverpod.dev/docs/introduction/getting_started), [flutter_riverpod 3.5.0](https://pub.dev/packages/flutter_riverpod/versions), [go_router 18.1.4](https://pub.dev/packages/go_router/versions), [navegação Flutter](https://docs.flutter.dev/ui/navigation).

O `pubspec.lock` foi gerado por `fvm flutter pub get` e comparado com a resolução de uma cópia isolada: os arquivos coincidem. Além das duas dependências diretas, a resolução atualizou pacotes transitivos, incluindo `material_ui`, `cupertino_ui`, `riverpod`, `intl` e `async`; o diff completo deve ser revisado junto com o lockfile. A análise e os testes daquela fatia foram executados na cópia com o `analysis_options.yaml` rastreado pelo Git; a faixa de SDK reflete o grafo resolvido, não a versão de Dart instalada globalmente. A composição continua fora de `main.dart`.

### Leitura de projetos pela composição isolada

`LegacyProjectsRepository` implementa `ProjectsRepository` com queries SQLite somente de leitura em uma transação. O banco é injetado e o ID de sessão é recebido por argumento após leitura do `projectsSessionUserIdProvider`, um notifier observável que começa em `null` e fail closed. O `FutureProvider.autoDispose` distingue lista vazia, carregamento e erro; a mudança do ID revalida a leitura. Testes com providers e repositórios fictícios comprovam troca/logout durante leitura e que a conclusão tardia da leitura antiga não substitui dados da nova sessão. Lista e detalhe não mostram o valor anterior enquanto a nova sessão carrega ou falha. A integração com `UserController.stream` está bloqueada: `readUser()` pode emitir `Completed` fora de ordem após logout ou outro login, sem token de geração para reconhecer a resposta obsoleta. O host real não está conectado. O adapter lê projeto, associação, nome do cliente associado e subetapas do workflow, usando parâmetros SQL e selecionando somente campos necessários. Os testes de dados usam SQLite em memória e DDL fictício mínimo derivado de `database_scripts.dart`, somente com as colunas lidas pelo adapter; não executam o script completo nem abrem banco do usuário. O adapter FFI não dá suporte Web e não foi executado em build Web/nativo nesta fatia. Veja a [documentação da arquitetura](../architecture/state-routing-data.md), [módulo de projetos](../modules/README.md) e [baseline detalhada](../specs/modernizacao/baseline-2026-11-28.md).

`test/controller/user_controller_session_test.dart` exercita o `UserController` real por `withDependencies`, com credenciais, operações de dados e efeitos de sistema fictícios: resultado tardio após logout, troca A→B, erro tardio, writes login/login/logout enfileirados, leitura durante write, create/update/delete/recovery concorrentes e falhas simuladas de leitura/escrita/exclusão. Não usa `FlutterSecureStorage`, SQLite nem credenciais reais. A fixture contratual anterior em `session_generation_contract_test.dart` permanece como referência independente. `SystemController.readSystem()` verifica o guard antes de publicar e antes de iniciar recargas dependentes; os controllers chamados nessas recargas não aceitam guard, então não há prova de que uma emissão já iniciada por um deles será descartada em todas as trocas concorrentes. Se o storage falhar ao apagar, `setLogout()` retorna `false`, mas o segredo persistido pode continuar no dispositivo e uma inicialização futura pode lê-lo. As gravações multi-etapa de cadastro/edição não são transacionais e podem ter alterado registros antes de detectar a troca de sessão. Essas integrações seguem como riscos conhecidos.

Com FVM e toolchains de plataforma instalados, comandos candidatos a verificar na baseline, a partir da raiz:

```sh
fvm flutter --version
fvm flutter doctor -v
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter run -d chrome
fvm flutter build web
fvm flutter build apk
fvm flutter build ios --no-codesign
```

Essa lista é de comandos candidatos, não o log da execução. Na baseline, `pub get`, analyze, testes e builds foram verificados em cópia descartável. Nesta fatia de roteamento, `fvm flutter pub get` também foi executado na raiz para gerar o lockfile das dependências solicitadas; o lock foi comparado e coincide com a resolução da cópia isolada. A suíte e o analyze finais foram executados na cópia, com o `analysis_options.yaml` rastreado. Builds Android/iOS/Web não foram repetidos nesta fatia. O relatório registra a evolução desta baseline; deploy, PWA offline e serviços remotos permanecem por definir.

## Prévia local do piloto de projetos

A partir da raiz do repositório, com Flutter 3.47.4 via FVM e dependências já resolvidas, execute:

```sh
fvm flutter run -d chrome -t tool/projects_preview.dart
```

Esse target alternativo usa apenas fixtures fictícias e não lê nem grava dados; não muda `lib/main.dart` nem deve ser selecionado para distribuição. A execução release é bloqueada pelo próprio entrypoint. Não é necessário executar `pub get` especificamente para abrir a prévia quando as dependências já estão instaladas. Nesta revisão, a prévia foi executada localmente via web-server e vista no Chrome (Chromium) em 1280×720, paisagem: lista com drawer expandido, busca e cards; detalhe com botão de retorno, resumo e etapas. `ProjectsListView` calcula colunas a partir da largura interna após margens, usando largura mínima de card de 320 logical pixels e limite de três colunas. O teste widget em 800×600, paisagem intermediária, escala 1,8, confirma duas colunas e ausência de exceção; o teste falhava antes da alteração porque o segundo card permanecia na primeira coluna. Após a mudança, `fvm flutter analyze --no-pub` passou sem issues e `fvm flutter test --no-pub` passou com 60 testes. `impeccable detect --json lib/features/projects/presentation/projects_list_view.dart` retornou `[]`. A inicialização Web ainda emitiu os avisos já existentes sobre service worker e `FlutterLoader.loadEntrypoint` em `web/index.html`. A inspeção visual em retrato, runtime nativo e viewport intermediário no navegador permanecem pendentes; não foram validados aqui.

## Planejamento de build

[Build, scripts e distribuição](build-and-release.md) descreve a adaptação do padrão `mletras/mobile-app` para Android, iOS e Web, com Shorebird opcional. `scripts/verify.sh` executa análise e testes locais com FVM 3.47.4; `scripts/build_web.sh` produz uma saída Web local a partir de cópia temporária. Builds Android/iOS, release, deploy e pipeline ainda não foram implementados ou validados para o ProjectX.

[Gitflow e convenções](git-workflow.md) registra o padrão adotado para branches, commits e PRs, além dos controles de CI que ainda precisam ser configurados.
