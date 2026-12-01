# Módulos

**Estado:** inventário estático inicial em [baseline de 28/11/2026](../specs/modernizacao/baseline-2026-11-28.md); execução manual e validação de regras em runtime continuam pendentes. O código contém domínios de usuários, clientes, projetos, workflows, finanças/operações e associações, além de configurações e relatórios. A existência de CRUD no controller não prova que todo o fluxo está acessível ou correto.

## Domínios observados no código

| Domínio | Evidência principal | Observação |
|---|---|---|
| Acesso/usuário | `view/login`, `view/login/recover`, `controller/user_controller.dart` | Login local, cadastro e recuperação aparecem no código; segurança/fluxo ainda não validados nesta baseline. |
| Cliente | `EntityType.Client`, `ClientController`, `tb_client` | Cadastro/lista/resumo; dados pessoais e endereço relacionados. |
| Projeto | `EntityType.Project`, `ProjectController`, `tb_project` | Cadastro/lista/resumo; associações e workflow vinculados. |
| Workflow | `EntityType.Workflow`, `WorkflowController`, `tb_workflow`, `tb_step`, `tb_substep` | Templates e etapas/subetapas aparecem no schema/controller. |
| Finanças | `EntityType.Finance`, `FinanceController`, `tb_finance`, `tb_finance_operation` | Operações e relatório financeiro aparecem em UI/modelos; cálculos precisam de revisão específica. |
| Associações | `EntityType.Association`, `AssociationController`, `tb_project_finance_client` | Relacionamento entre projeto, finança e cliente. |
| Sistema/configuração | `EntityType.System`, `SystemController`, `tb_system` | Preferências incluem idioma/lembretes no modelo; comportamento não foi percorrido em runtime. |

As tabelas acima são inventário de código, não confirmação de comportamento entregue. Regras detalhadas com IDs estáveis ficam pendentes de execução manual e revisão dos casos de uso.

## Piloto visual de projetos — parcial

`lib/features/projects/` contém uma apresentação de lista e detalhe com busca e estados explícitos. O contrato `ProjectsRepository` fica no domínio; `LegacyProjectsRepository` implementa leitura somente do SQLite v1 existente dentro de uma transação, recebendo o banco injetado e o ID do usuário como argumento. A composição Riverpod observa o notifier `projectsSessionUserIdProvider`, que inicia em `null`; lê somente projetos daquele usuário, nomes de clientes associados e subetapas do workflow; não lê finanças, documentos pessoais ou endereços. Testes assíncronos fictícios demonstram troca/logout e ausência de dados da identidade anterior durante loading/erro. O stream legado emite mudanças, mas não é conectado: `readUser()` pode publicar um login antigo após logout/login concorrente. A fonte real e geração-segura da sessão continua bloqueada. A lista vazia é um resultado bem-sucedido distinto de sessão ausente, inconsistência referencial ou falha do banco, que aparecem como erro com ação de retry.

O adapter mantém códigos de status desconhecidos como desconhecidos e não calcula progresso quando alguma subetapa tem status não reconhecido. Campos opcionais permanecem ausentes; o fallback é apresentado pela localização da UI. Não há cadastro, edição, exclusão, exportação, escrita no banco, migração nem ligação ao `main.dart`. O notifier pode ser atualizado por um host confiável e revalida projetos ao mudar o ID; integração com o stream legado está bloqueada até que autenticação identifique e rejeite resultados de `readUser()` de gerações anteriores. `ProjectsRouterApp` adiciona a composição isolada com `ProviderScope`/`GoRouter` e rotas por ID; não é usada pelo bootstrap legado.

Os testes exercitam o adapter com SQLite em memória e dados inteiramente fictícios; o DDL mínimo foi derivado das declarações do schema atual e inclui somente as colunas lidas. Nenhum banco de usuário ou script completo de criação foi aberto/executado. Os testes cobrem filtro por usuário, relações de clientes e workflows, campos ausentes, status não reconhecido, referência quebrada, sessão ausente e erro de storage. Isso não comprova schema de instalações existentes nem equivalência visual/comportamental do legado.

Os exemplos fictícios estão somente em `tool/projects_preview.dart`, não em `lib/` nem no bootstrap `lib/main.dart`. O banner identifica a prévia; a execução em modo release é bloqueada. A partir da raiz, com Flutter 3.47.4 via FVM e dependências já disponíveis, execute:

```sh
fvm flutter run -d chrome -t tool/projects_preview.dart
```

Esse alvo alternativo não substitui `lib/main.dart`; não importar a ferramenta na composição de produção. A prévia não deve ser publicada. A inspeção visual feita até aqui cobre apenas a lista em paisagem: cores escuras, acento laranja, cartões, estados e progresso correspondem à direção aprovada. A interface implementada é mais plana, não usa superfícies translúcidas ou gradientes do conceito, e mantém navegação simples de uma seção. Ações de criar, editar, exportar, finanças e áreas extras do conceito não foram implementadas porque não há comportamento real correspondente nesta fatia. Detalhe e retrato ainda não tiveram comparação visual manual com os conceitos; os testes de widget verificam estrutura e redimensionamento, sem demonstrar fidelidade visual. As rotas por ID agora existem somente na composição isolada; integrar repositório e ligar o roteador ao fluxo real continuam pendentes.

Cada documento deve apresentar objetivo, acesso, telas/rotas, regras com IDs estáveis, estados relevantes, dados usados e pontos em aberto. IDs removidos não são reutilizados. Para mudanças propostas, usar `docs/specs/`; atualizar o módulo quando comportamento for entregue.
