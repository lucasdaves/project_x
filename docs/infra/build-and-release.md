# Build, scripts e distribuição

**Estado: implementação parcial.** O ProjectX tem `scripts/verify.sh` para análise/testes locais e `scripts/build_web.sh` para uma prévia Web local; não há builds Android/iOS, configuração Shorebird nem pipeline validada. O aplicativo nunca foi para produção. Foram inspecionados `mletras/mobile-app/scripts/build_release.sh`, `ci_test_shard.sh` e `shorebird.sh`: eles cobrem build de lojas, instalação de toolchains em CI, environment files, tokens e release/patch. Nesta fatia só foi adotada a ideia de comandos explícitos e erros propagados; scripts que usam segredos, instalam ferramentas, arquivam builds ou publicam não foram copiados. Builds Android, iOS e deploy Web/PWA seguem pendentes.

## Verificação local implementada

Na raiz do ProjectX, execute:

```sh
./scripts/verify.sh             # flutter analyze --no-pub, depois flutter test --no-pub
./scripts/verify.sh analyze     # somente análise
./scripts/verify.sh test        # somente testes
./scripts/verify.sh --help
```

O script localiza a raiz pelo próprio caminho, aceita ser chamado de outro diretório e usa somente `fvm flutter`. Lê a versão esperada de `.fvmrc`, verifica a saída de `fvm flutter --version --machine` e para com erro se FVM faltar ou a versão ativa divergir. A seleção padrão `all` executa análise antes dos testes; cada comando usa `--no-pub`. O primeiro erro é reportado e seu código de saída é propagado. Não carrega `.env`, não lê segredos, não instala dependências/toolchains, não constrói artefatos, não limpa ou arquiva saídas e não publica.

Os contratos de argumentos, caminho com espaços, SDK incompatível/ausente, falha ao consultar versão, falhas de analyze/test e parada após o primeiro erro são exercitados com um executável FVM falso:

```sh
bash test/scripts/verify_script_test.sh
```

Verificação real desta fatia, em 29/11/2026: `./scripts/verify.sh` validou Flutter 3.47.4, `flutter analyze --no-pub` sem issues e `flutter test --no-pub` com 62 testes. Flutter imprimiu um aviso informativo de que existe outra versão disponível; nenhuma atualização foi executada. Essa verificação local não substitui CI, builds por plataforma nem qualquer prova de distribuição.

## Build Web local implementado

Passe obrigatoriamente um destino novo; o caminho relativo é resolvido a partir do diretório em que o comando foi chamado. O diretório pai precisa existir, o destino não pode existir (incluindo symlink) e precisa ficar fora do checkout:

```sh
./scripts/build_web.sh --output /caminho/para/uma-pasta-nova
```

O script verifica a versão FVM contra `.fvmrc` e executa todas as chamadas `fvm flutter` numa cópia temporária. A allowlist copiada é `.fvmrc`, `pubspec.yaml`, `pubspec.lock`, `l10n.yaml`, `analysis_options.yaml`, `.metadata` quando presentes, e as árvores `lib/`, `web/` e `assets/`. Entradas da allowlist que sejam symlinks são recusadas, assim como qualquer symlink dentro dessas três árvores. `.git`, `.env*`, caches e artefatos existentes não são copiados por diretório; arquivos necessários ao build colocados dentro das árvores permitidas fazem parte da cópia, portanto não se deve armazenar segredos nelas. A allowlist evita trazer arquivos ocultos de configuração do checkout, mas não inspeciona nem sanitiza conteúdo regular versionado das árvores incluídas.

Na cópia, roda `fvm flutter pub get` e `fvm flutter build web --release --no-pub`; o Flutter 3.47.4 instalado não aceita `--build-dir`, então o build padrão fica em `build/web` dentro da cópia temporária. Só após sucesso o conteúdo é montado num staging ao lado do destino. O diretório final é reservado com `mkdir` exclusivo, que falha atomicamente se outro processo tiver criado o destino; em seguida o staging é copiado para essa reserva, sem mover um diretório para dentro de um destino concorrente. Falhas de resolução/build não criam destino. Se a cópia final sofrer erro, o diretório fica marcado com `.build-incomplete` para não parecer uma saída completa; arquivos alheios nunca são removidos. Colisões iniciais e symlinks no destino são recusados antes da execução. O script não publica, faz upload, assina, limpa saídas existentes, lê `.env` nem recebe variáveis de configuração/segredos. Não substitui teste de runtime, hosting ou PWA.

Os argumentos, caminho com espaços, colisão inicial e concorrente, symlink de destino, destino dentro do checkout, ausência do pai/FVM, divergência de versão, isolamento da cópia e erros simulados de `pub get`/build são cobertos por:

```sh
bash test/scripts/build_web_script_test.sh
```

Build real isolado desta fatia passou com Flutter 3.47.4 e compilou em 15,1 s; a saída de teste ficou em `/tmp/project-x-web-build-check.x0Iq24/output`, fora do checkout. O build avisou que o service worker e `FlutterLoader.loadEntrypoint` em `web/index.html` estão depreciados e reportou incompatibilidades WASM em `flutter_secure_storage_web`; a saída release padrão foi criada. O registro também está em `tasks/todo.md`. Isso prova compilação, não runtime, persistência Web, hospedagem ou deploy.

## Scripts previstos

| Capacidade | Proposta | Critérios |
|---|---|---|
| Preparação e verificação | Implementado parcialmente por `scripts/verify.sh`; validação de toolchains por plataforma segue proposta | Usar SDK fixado via FVM, validar pré-requisitos e falhar com erro explícito; nunca instalar ferramentas globais silenciosamente. |
| Build | Implementado localmente para Web em `scripts/build_web.sh --output <diretório-novo>`; build Android/iOS e release seguem propostas | Seleção explícita, invocação a partir de qualquer diretório, argumentos inválidos retornam erro, exibir versão/ambiente e resultado. Android AAB; iOS IPA quando devidamente configurado; Web em diretório explícito para hospedagem. Não há publicação automática. |
| Testes em CI | `scripts/ci_test_shard.sh` se a suíte e CI justificarem divisão | Adaptar à hospedagem escolhida e validar o [Gitflow adotado](git-workflow.md), sem depender de variáveis específicas do Bitbucket. Não reportar sucesso quando não executou testes. Validar índices e total e preservar exit code. |
| Shorebird | `scripts/shorebird.sh` somente se adoção for decidida | Comandos explícitos de release/patch, versão alvo e plataforma, prévia, verificações e proteção contra publicação acidental. Não executar upload por padrão. |

Scripts devem tratar caminhos com espaços, não exibir segredos, não executar conteúdo de arquivos `.env` como shell, retornar códigos adequados, evitar sobrescrita silenciosa e respeitar o diretório de saída escolhido. Um build pode usar configuração pública de cliente; **não colocar segredos ou credenciais em `--dart-define` ou em artefatos distribuídos**, pois podem ser extraídos. Credenciais de assinatura e CI ficam em mecanismos apropriados e não versionados. Não criar `.env` obrigatório antes de existirem configurações reais; documentar somente variáveis necessárias e exemplos sem valores sensíveis.

## Artefatos e validação

- Android: AAB para loja e, quando necessário, APK de teste; assinatura de release será definida antes da distribuição. iOS: IPA/archive e símbolos, com Xcode, assinatura e conta necessários; builds sem assinatura servem apenas à verificação apropriada.
- Web: build de release e validação em servidor HTTP; configurar URLs diretas, MIME, HTTPS, cache, atualizações e rollback de deploy. Manifest não garante funcionamento offline; definir e testar separadamente a estratégia PWA, incluindo atualização com uma aba antiga aberta.
- Registrar versão e build de `pubspec.yaml`, Flutter/FVM efetivamente usado, plataforma, commit, configuração não sensível e caminhos de saída. Se houver arquivo de artefatos, escolha e retenção serão definidas; não gravar fora do repositório nem sobrescrever artefatos anteriores por padrão. Preservar símbolos conforme política de distribuição.
- Testes de scripts devem cobrir seleção de plataforma, ausência de pré-requisitos, versão inválida, falha de comando e caminhos com espaços usando executáveis falsos; testes de build reais ficam separados e exigem toolchains adequados. Nunca afirmar que build passou sem executá-lo.

## Shorebird — avaliação futura

Shorebird é opcional e não está adotado nem configurado neste projeto. Se for escolhido para Android/iOS, criar conta e app próprios, avaliar custos, política de lojas, versão de Flutter suportada, segurança de assinatura, staging e rollback. Uma release Shorebird precisa ser distribuída antes de receber patches. Mudanças de código nativo, assets ou engine/Flutter exigem release adequado; validar regras vigentes antes de publicar. Flutter Web tem deploy próprio; Shorebird não é a solução de atualização PWA. Fontes: [Code Push](https://docs.shorebird.dev/code-push/), [FAQ de plataformas](https://docs.shorebird.dev/code-push/faq/).

**Atenção para o alvo Flutter 3.47.4:** a documentação do Shorebird aponta risco de crash em iOS para patches de builds com ofuscação ou `--split-debug-info` feitos com Flutter anterior a 3.47.9. Não presumir que 3.47.4 seja adequado para esse cenário; reavaliar versão e opções ao planejar a distribuição. [Documentação oficial](https://docs.shorebird.dev/code-push/).

Testes com Shorebird em iOS dependem de dispositivo físico; o preview Android pode desinstalar o aplicativo e apagar seus dados locais. Usar dispositivos e dados descartáveis, conferir a documentação atual e preservar qualquer dado necessário antes de testar. [Preview](https://docs.shorebird.dev/code-push/preview/).

## Decisões futuras

Ambientes e flavors, nomes finais dos scripts, assinatura de loja, destino de artefatos, provedor de CI, hosting Web, configuração de observabilidade, adoção/custos Shorebird e política de publicação serão definidos quando necessários. Não copiar Firebase, Shorebird app ID, URLs, segredos ou flavors do `mobile-app`; as convenções de Gitflow foram adotadas separadamente em [git-workflow](git-workflow.md).
