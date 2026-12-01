# Arquitetura — estado e direção

## Estado atual observado

O app é Flutter. `lib/controller`, `lib/model`, `lib/view`, `lib/services` e `lib/utils` separam principalmente por tipo técnico. Controllers usam singletons e `BehaviorSubject`; `AppRoute` usa `Navigator`; serviços locais usam SQLite por `sqflite_common_ffi`. `AppLayout` recebe árvores de retrato/paisagem e usa `AppResponsive`, que mantém dimensões globais. `main.dart` liga os delegates e locales gerados, fixa pt-BR e limita escala de texto a 1. As telas legadas ainda usam tema e textos próprios. O piloto visual em `lib/features/projects/` recebe modelos por parâmetro e não acessa o banco; seu conjunto fictício existe somente em `tool/projects_preview.dart`, que bloqueia execução release e não é importado por `main.dart`. `SharedResponsiveShell` é usado pela prévia, mas ainda não foi ligado às rotas/telas legadas. `lib/app/projects_router_app.dart` agora contém uma composição isolada com `ProviderScope` e `GoRouter` para as rotas de projetos, recebendo uma lista de modelos por provider. Ela não é chamada por `main.dart`, não acessa repositórios nem controla a sessão local; a navegação legada permanece em `AppRoute`. Consulte o [contrato de estado e rotas](state-routing-data.md) e o [contrato de tema/localização](theme-and-localization.md). Essas observações não garantem funcionamento em todas as plataformas. `.fvmrc` fixa Flutter 3.47.4. A prévia Web foi executada em Chrome em cópia isolada e inspecionada visualmente em paisagem; os testes de widget cobrem retrato, detalhe, retorno e redimensionamento. Isso não valida dispositivos nativos nem integra a prévia ao fluxo de produção.

## Alvo aceito — a implementar

```text
lib/
  main.dart
  app/                         # bootstrap, composição, shell e router raiz
  core/
    data/                      # infraestrutura compartilhada, somente quando necessária
    domain/                    # contratos, erros e tipos compartilhados
    presentation/              # tema, extensões de contexto, Shared widgets, layout
    router/                    # políticas e composição de rotas
  features/
    projects/                  # mesmo padrão para clients, finances etc.
      presentation/            # views, widgets específicos, viewmodels/providers
      domain/                  # entidades e contratos necessários
      data/                    # repositórios, modelos e fontes de dados
  l10n/                        # ARB pt/en e configuração de geração
```

Nomes e pastas são referência, não exigência de criar estruturas vazias. Cada feature é organizada em pastas Dart, não pacotes separados por antecipação. `presentation` usa contratos de domínio; `data` os implementa. `domain` não importa Flutter, Riverpod, Drift nem `data`. A composição injeta implementações; features não acessam detalhes internos de outra diretamente. Tipos e componentes sobem a `core` quando têm responsabilidade compartilhada real, não por conveniência.

Riverpod é alvo para estado e dependências, Drift + SQLite para persistência e GoRouter para navegação. Riverpod/GoRouter têm uma prova isolada para projetos, mas a integração à composição principal, a persistência e o estado de sessão continuam pendentes. ViewModels coordenam estado; não armazenam `BuildContext`, cores, textos já localizados ou dados duplicados de forma permanente. Serviços remotos farão autenticação e validação de assinatura; não há backend de dados de negócio definido. A ordem e a ponte com o legado estão no [plano de implementação](../specs/modernizacao/README.md).
