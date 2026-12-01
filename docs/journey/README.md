# Jornadas

**Estado:** mapa estático inicial em [baseline de 28/11/2026](../specs/modernizacao/baseline-2026-11-28.md). As transições foram inferidas de chamadas de navegação no código e ainda não foram percorridas visualmente em runtime; trate-as como rotas observadas, não validação de jornada.

## Rotas/telas observadas

1. Inicialização chama `AppController.initAppConfigs`, que tenta preparar banco local; `SplashView` consulta se há login salvo e segue para `LoadView` ou `LoginView`.
2. `LoginView` permite tentar login local, abrir recuperação (`RecoverView`) ou cadastro (`EntityFormView` de usuário).
3. `LoadView` carrega usuário, clientes, projetos, finanças, workflows e associações, e encaminha para início (`HomeView`).
4. `HomeView` dá acesso a listas de clientes, projetos e finanças; o drawer oferece dashboard, clientes, projetos, finanças e associações.
5. `EntityListView` contém ações de criação por domínio e abre `EntityResumeView` para detalhes/resumos; a lista de projetos também oferece criação de workflow.
6. `EntityResumeView` exibe informações específicas de cliente, projeto, finanças e relatório, com ações observadas para editar, associar, exportar ou selecionar data conforme o tipo.
7. `EntityFormView` recebe tipos sistema, usuário, cliente, projeto, workflow, finanças e associação; a operação (criar/editar) e índice identificam o modo.

Não foram confirmados por navegação manual: sucesso/erro, acessibilidade, estados vazios, comportamento de voltar, responsividade real, persistência após reinício ou disponibilidade em cada plataforma. A tela de retrato retorna `Container()` em diversas views, evidência estática de layout incompleto nessa orientação.

## Prova isolada de rotas do piloto

`ProjectsRouterApp` em `lib/app/projects_router_app.dart` compõe, fora do `main.dart` legado, `/projects` e `/projects/:projectId` dentro do shell responsivo. O provider carrega projetos pelo `ProjectsRepository`, passando o ID do `projectsSessionUserIdProvider`; o adapter SQLite filtra por esse usuário. URL direta abre o detalhe após o carregamento se o ID corresponder a um projeto dessa sessão; ID indisponível ou caminho sem rota mostram estado localizado de não encontrado. Falha de leitura mostra erro genérico e retry; uma leitura bem-sucedida sem projetos mostra estado vazio. Navegar para detalhe mantém a lista na pilha; voltar preserva o filtro. Testes usam repositórios e IDs fictícios, e verificam que atualizar o notifier para outra identidade ou `null` impede que uma leitura anterior publique dados na sessão nova/ausente. A lista e o detalhe escondem conteúdo da sessão anterior enquanto a nova carrega e em erro. O provider começa sem sessão; não está conectado a `main.dart` nem ao stream de `UserController`, pois `readUser()` pode concluir fora de ordem com logout/login concorrente e publicar uma identidade antiga. Reload/forward do navegador e deep links em dispositivos também não foram verificados.

## Prévia local do piloto de projetos

`fvm flutter run -d chrome -t tool/projects_preview.dart` inicia uma experiência de desenvolvimento separada do fluxo normal. O aviso fixo identifica todos os valores como fictícios. O percurso disponível é lista → detalhe → retorno à lista; a busca por nome, cliente ou descrição filtra somente os objetos entregues à tela e persiste ao retornar. A prévia não lê nem grava dados, e `main.dart` continua direcionando para o fluxo legado. O entrypoint alternativo bloqueia execução em release e não deve compor o bundle de produção. A inspeção visual em Chrome foi realizada em cópia isolada no estado de lista em paisagem; os testes de widget verificam retrato, detalhe, retorno e redimensionamento. Não houve verificação em dispositivo nativo. A leitura real via adapter é uma composição diferente do preview e não foi testada com o banco de usuário.

Ao documentar uma jornada, registrar entrada, rota, ações, estados, saídas, proteção de acesso e comportamento sem conexão. Diferenciar rotas atuais de propostas e atualizar ao alterar comportamento. Não presumir que uma imagem conceitual representa funcionalidade entregue.
