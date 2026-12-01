# Plano proposto — atualização para Flutter 3.47.4

**Spec:** PX-001 · **Estado atual:** pin Flutter 3.47.4 aplicado; analyze e teste do seletor passaram em cópia. Build iOS sem assinatura também passou em cópia, com target 15.0 gerado automaticamente; não foi executado no dispositivo. Android ainda não tem combinação validada e runtime Web está pendente. A tarefa 7 continua em andamento. Este detalhamento expande a tarefa 7 de [`tasks/todo.md`](../../../tasks/todo.md), usando a [baseline](baseline-2026-11-28.md). Não instalar ou atualizar SDK global.

## Objetivo e limites

Atualizar o pin do projeto e comprovar a compatibilidade de dependências e builds com Flutter 3.47.4 por etapas revisáveis. Resolver apenas bloqueios necessários para obter uma análise limpa e builds reproduzíveis; separar mudanças de comportamento, portabilidade da persistência Web e decisões de produto.

Este documento não aprova uma versão de Java/Gradle, aumento de deployment target do iOS, remoção de dependências, substituição de banco nem mudança de comportamento. Também não declara Web funcional porque a compilação Web passa. Essas decisões exigem evidência e revisão quando a implementação chegar a cada etapa.

## Baseline inicial (histórico)

Os registros abaixo descrevem a baseline inicial e devem ser lidos como histórico; o estado atual está resumido no cabeçalho. A baseline completa, com as correções posteriores e seus comandos, está em [`baseline-2026-11-28.md`](baseline-2026-11-28.md).

| Observação comprovada | Implicação para o plano |
|---|---|
| `.fvmrc` declara Flutter 3.41.9, ausente no cache FVM. Flutter 3.47.4/Dart 3.13.3 já estão instalados e `doctor` dessa SDK passou. | Fixar o projeto na 3.47.4 sem instalar ou atualizar uma SDK global; validar o caminho FVM efetivo antes de resolver pacotes. |
| Em cópia descartável, `pub get` teve sucesso; alterou somente o lock copiado: `intl` 0.20.2→0.20.3, `meta` 1.17.0→1.19.0, `vector_math` 2.2.0→2.4.4 e requisito mínimo de Dart `>=3.9.0-0`→`>=3.11.0-0`. Não alterou `pubspec.yaml`. | Revisar lock diff e origem de cada resolução. Não aceitar mudanças de dependência por conveniência nem inferir que resolução equivale a compatibilidade. |
| A mesma resolução atualizou `analysis_options.yaml` na cópia, adicionando exclusões para build e pastas de plataforma. Analyze com o arquivo migrado e com o original produziu os mesmos 8 achados em `lib/`. | Revisar migrações automáticas separadamente. Os achados observados não foram causados pelas exclusões adicionadas. |
| Analyze 3.47.4 encontrou três erros: `CupertinoPageTransitionsBuilder` não definido em `lib/main.dart:37–39`; quatro avisos de `default` inalcançável em `lib/view/forms/form_view.dart:1584, 1633, 1649, 1664`; uma informação de API depreciada em `lib/view/widgets/fields/widget_selectorfield.dart:69`. | Investigar primeiro os três erros de compilação; tratar avisos sem silenciar lint. Comparar API/documentação da versão alvo antes de escolher uma correção. |
| `build web` resolveu assets e chegou à compilação Dart/JS, mas falhou pelos mesmos três erros. Também emitiu avisos de service worker e `FlutterLoader.loadEntrypoint` depreciados e dry run WASM incompatível com imports antigos do plugin `flutter_secure_storage_web`. | Depois do bloqueio Dart, repetir compilação Web e registrar avisos à parte; build não prova execução, instalação PWA ou persistência Web. |
| Banco local usa `sqflite_common_ffi`; `DatabaseService._checkPlatformSupport()` aceita Windows/macOS/Android/iOS e rejeita Web. `AppController` e `DatabaseService` importam `dart:io`. | Portabilidade Web do banco permanece uma lacuna de arquitetura. Investigá-la em uma prova de persistência separada; não trocar banco como parte automática da atualização do SDK. |
| Build APK no alvo 3.47.4 falhou com Gradle wrapper 7.6.3 e Java 25.0.3 (`Unsupported class file major version 69`). | Levantar versões do Android Gradle Plugin, wrapper e JDKs disponíveis; validar uma combinação suportada antes de escolher mudança. A baseline não aprova downgrade de Java nem upgrade de Gradle. |
| Flutter tentou adicionar flags a `android/gradle.properties` durante o APK. No build iOS tentou elevar deployment target de 13.0 para 15.0 em `ios/Podfile` e `Runner.xcodeproj/project.pbxproj`. As alterações feitas pelos diagnósticos foram identificadas e revertidas. | Executar builds nativos em cópia ou branch com snapshot prévio e revisão de diff. Não aceitar migração automática sem avaliação de plugins, SDKs mínimos e compatibilidade de produto. |
| `doctor` identificou Android SDK 36.0.0, Java 25.0.3, Xcode 27.2, CocoaPods 1.17.0 e Chrome 158. Não há suíte `test/` no checkout. | Ferramentas estão presentes para testes de build, mas cobertura automatizada não existe. Reportar ausência de testes como lacuna, sem tratar comando vazio como sucesso. |

## Plano de execução proposto

Cada etapa deve ocorrer em branch de trabalho revisável ou cópia descartável, sem importar por cima as alterações locais preexistentes. Quando for preciso testar comandos que migram arquivos, iniciar de snapshot conhecido e comparar todos os arquivos antes de transportar qualquer mudança ao workspace.

### 7.1 Preparar ambiente isolado e registrar estado

**Objetivo:** tornar alterações de resolução, geração e build descartáveis até serem revisadas.

- **Dependências:** baseline técnica das tarefas 1–2; SDK 3.47.4 já disponível localmente.
- **Aceite:** cópia de trabalho não inclui banco real, segredos ou credenciais; status, `.fvmrc`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml` e configurações nativas têm snapshot comparável; remoção da cópia não toca o workspace.
- **Verificação:** inventariar arquivos excluídos; registrar hashes/diffs antes e depois; confirmar a cópia temporária isolada e removê-la ao final.
- **Arquivos prováveis:** somente diretório temporário e logs de diagnóstico; nenhum arquivo de produção deve ser alterado nesta etapa.

### 7.2 Fixar o SDK do projeto

**Objetivo:** fazer o FVM do projeto selecionar Flutter 3.47.4, que já está no cache global.

- **Dependências:** 7.1.
- **Aceite:** `.fvmrc` aponta para 3.47.4; o comando FVM executado na raiz informa Flutter 3.47.4/Dart 3.13.3; nenhuma SDK global é instalada/atualizada; o diff do pin é isolado e revisado.
- **Verificação:** executar `fvm flutter --version` e `fvm flutter doctor -v`; confirmar caminho resolvido, versão exata e status do repositório. Se o launcher tentar baixar/atualizar SDK, interromper e manter o snapshot via Flutter Tools já validado, sem prosseguir como se o pin estivesse comprovado.
- **Arquivos prováveis:** `.fvmrc` e, se aplicável, metadados locais ignorados pelo Git.

### 7.3 Resolver dependências com controle de lockfile

**Objetivo:** criar configuração de pacotes reproduzível para a SDK pinada.

- **Dependências:** 7.2.
- **Aceite:** `pub get` conclui; `pubspec.yaml` só muda se uma incompatibilidade comprovada exigir alteração direta; cada mudança em `pubspec.lock` tem explicação e diff revisado; não há atualização massiva de pacotes para versões mais novas sem motivo técnico.
- **Verificação:** começar em cópia, executar `fvm flutter pub get`, comparar `pubspec.yaml`, lock e `analysis_options.yaml`; classificar versão travada, requisito de SDK, motivo e impacto. Revisar overrides, inclusive `win32`, sem removê-los por antecipação. Reproduzir o resultado com lock aprovado antes de aplicar mudanças selecionadas.
- **Arquivos prováveis:** `pubspec.lock`; `pubspec.yaml` e `analysis_options.yaml` somente se mudança deliberada for necessária.

### 7.4 Investigar o bloqueio de API e limpar analyze

**Objetivo:** entender e corrigir incompatibilidades de código demonstradas no Flutter 3.47.4.

- **Dependências:** 7.3.
- **Aceite:** a origem dos três usos de `CupertinoPageTransitionsBuilder` em `lib/main.dart:37–39` está confirmada na API/imports disponíveis no alvo; a correção mínima compila e não altera a transição pretendida sem revisão; analyze conclui sem erros e sem alertas ocultados.
- **Verificação:** consultar documentação/código oficial da versão instalada e verificar importações; fazer a menor alteração isolada; executar analyze. Depois, avaliar os quatro `default` inalcançáveis e a propriedade depreciada, removendo/ajustando somente com comportamento coberto e sem supressões.
- **Arquivos prováveis:** `lib/main.dart`, `lib/view/forms/form_view.dart`, `lib/view/widgets/fields/widget_selectorfield.dart` e testes focados se necessários.

### 7.5 Validar compilação Web e separar runtime/persistência

**Objetivo:** comprovar compilação Web após resolver erros Dart e delimitar o trabalho independente para execução real.

- **Dependências:** 7.4.
- **Aceite:** `fvm flutter build web` conclui no lock revisado ou bloqueios restantes são reproduzíveis e atribuídos; warnings de service worker, inicialização Web e WASM são documentados sem silenciamento; relatório distingue build de execução e instalação PWA.
- **Verificação:** build Web em cópia limpa; testar abertura local em Chrome apenas se houver artefato compilado. Registrar inicialização, erros de console e caminho de persistência. Confirmar em teste que o banco atual rejeita Web; não criar migração/troca de banco nesta tarefa. Abrir tarefa separada de persistência Web se o produto exigir uso real.
- **Arquivos prováveis:** `lib/` ou `web/` apenas para correções de compilação estritamente necessárias; persistência e política PWA continuam fora desta mudança.

### 7.6 Investigar e validar Android sem escolher Java/Gradle por antecipação

**Objetivo:** encontrar combinação compatível entre JDK, Gradle wrapper e Android Gradle Plugin.

- **Dependências:** 7.2 e 7.3; análise de fonte oficial da matriz de compatibilidade aplicável.
- **Aceite:** combinação é sustentada pelas versões concretas de Gradle/AGP e toolchain disponível; não há versão imposta sem evidência; builds de verificação passam ou bloqueio detalhado fica documentado.
- **Verificação:** levantar `gradle-wrapper.properties`, plugins em `android/build.gradle`/`settings.gradle`, versões JDK encontradas e saída de `doctor`; validar candidato em cópia; executar build Android apropriado e revisar diff nativo completo. Se Flutter gerar `builtInKotlin`/`newDsl`, entender necessidade e compatibilidade antes de aceitar.
- **Arquivos prováveis:** `android/gradle/wrapper/gradle-wrapper.properties`, arquivos Gradle e eventualmente `android/gradle.properties`.

### 7.7 Investigar e validar iOS sem aceitar migração de deployment target automaticamente

**Objetivo:** validar CocoaPods, Xcode e o alvo mínimo de iOS com os plugins atuais.

- **Dependências:** 7.2 e 7.3.
- **Aceite:** deployment target escolhido está sustentado por requisitos de Xcode, plugins e suporte ao produto; migrações automáticas estão revisadas e intencionais; build sem assinatura conclui ou apresenta bloqueio objetivo.
- **Verificação:** comparar `Podfile`, configurações Xcode, deployment targets dos plugins e requisitos do projeto; executar `fvm flutter build ios --no-codesign` na cópia; revisar alterações de target, Podfile, registrants e arquivos de plataforma antes de transplantar mudanças.
- **Arquivos prováveis:** `ios/Podfile`, `ios/Runner.xcodeproj/project.pbxproj`, configurações de Flutter/CocoaPods.

### 7.8 Revisão final, rollback e fechamento da tarefa 7

**Objetivo:** demonstrar que o pin e mudanças aprovadas não perderam dados nem introduziram mudanças colaterais.

- **Dependências:** 7.4–7.7; bloqueios explicitamente aceitos ou separados em tarefas.
- **Aceite:** matriz final lista versão efetiva, resolução, analyze, testes existentes e builds por plataforma; diff contém somente alterações intencionais; rollback é possível sem remover trabalho preexistente; documentação reflete fatos observados.
- **Verificação:** executar `fvm flutter --version`, `fvm flutter analyze`, `fvm flutter test` (registrar ausência de testes quando não houver pasta), builds disponíveis e revisão manual da configuração. Comparar `git status` inicial/final, lock, projetos nativos e dados; reverter apenas arquivos comprovadamente gerados pela tentativa se não aprovados.
- **Arquivos prováveis:** `.fvmrc`, lockfile, mudanças Gradle/iOS aprovadas e documentos de arquitetura/infraestrutura.

## Critérios de rollback e interrupção

- Interromper a etapa se FVM tentar baixar/atualizar SDK global, se `pub get` alterar o manifesto sem justificativa, se um migrador nativo mexer em arquivos não entendidos ou se houver risco de tocar banco/dados locais.
- Antes de cada comando gerador, registrar hashes e diff limpo dos arquivos que ele pode modificar. Usar cópia para `pub get` e builds. Aplicar ao workspace somente mudanças revisadas individualmente, nunca restaurar diretório inteiro que possa conter trabalho de outra sessão.
- Se uma mudança intencional falhar, retornar somente os arquivos da própria etapa ao snapshot conhecido, preservar qualquer alteração preexistente e registrar logs, hash da SDK e comando. Não ocultar lint nem apagar testes para obter verde.
- Não testar com banco real nem credenciais. Não publicar artefatos, autenticação ou serviço remoto nesta atualização.

## Decisões e investigações ainda abertas

1. Qual combinação Android deve ser avaliada em nova rodada? O candidato AGP 7.3.1/KGP 2.2.20/Gradle 7.6.3/JDK 17 foi testado em cópia e falhou ao compilar o included build do Flutter porque KGP 2.2.20 rejeita `language version 1.4`. O template AGP9 também não produziu APK. Encerrar tentativas até revisar uma direção compatível com Flutter 3.47.4 e os plugins legados.
2. iOS 15 é um suporte mínimo de produto aceitável? Xcode 27.2 exige target 15.0; a compilação sem assinatura passou apenas após o migrador aplicá-lo em cópia.
3. A atualização inclui apenas compilação Web, ou depende também de resolver o banco local, login e persistência no navegador? O build Web e o runtime precisam de critérios separados.

O pin 3.47.4, analyze, teste de widget e build iOS sem assinatura foram validados em cópia. Dois candidatos Android falharam sem gerar APK; nenhuma configuração nativa foi transportada. O target iOS 15 requer decisão de suporte e validação em dispositivo/assinatura; runtime Web também segue pendente. Isso não fecha a tarefa 7 nem comprova suporte completo às plataformas. Mantenha-a aberta até revisar a matriz final e as evidências correspondentes.

A faixa Dart `>=3.3.3 <4.0.0` do manifesto foi mantida: o lock gerado sob Dart 3.13.3 pede `>=3.11.0-0`, mas ainda não há validação com Dart no limite inferior que justifique elevar o mínimo declarado. O racional e o comando de resolução estão na baseline técnica.
