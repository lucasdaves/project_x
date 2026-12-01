# Diretrizes para pessoas e agentes

Leia [README](README.md), [mapa da documentação](docs/README.md), [plano geral](tasks/plan.md) e [tarefas](tasks/todo.md) antes de alterar o projeto. A implementação atual é legada; `docs/architecture/` distingue fatos de arquitetura-alvo. Não apresente decisões como recursos implementados.

## Modo de trabalho

- Preserve alterações existentes, dados e comportamento não relacionado. Trabalhe em fatias pequenas com evidências de verificação; não apague arquivos, diretórios de plataforma ou dados sem uma razão validada.
- O usuário deseja implementação por GPT-6 Luna com raciocínio médio e revisão em outro chat. Não substituir modelo sem autorização; quando a ferramenta de delegação não disponibilizar o modelo, relate a limitação e prepare um handoff concreto. Esta preferência não impede tarefas de documentação ou revisão autorizadas.
- Antes de alterar persistência, autenticação ou importar dados, leia [plano de backup](docs/specs/backup/README.md), documente riscos e teste em cópias fictícias. Nunca execute migração destrutiva sobre dados reais como teste.
- Atualize documentação do comportamento efetivo na mesma mudança. Registre mudanças futuras como propostas em `docs/specs/`; ao entregar, atualize arquitetura, jornada ou módulo aplicável e tarefas com evidência. Não marque como concluído sem verificação.

## Arquitetura para código novo ou migrado

- Use MVVM por feature; o alvo é `lib/app`, `lib/core` e `lib/features/<feature>/{presentation,domain,data}` quando essas camadas forem úteis. Não reescreva todo o legado apenas para mover pastas.
- Views apresentam estado e encaminham ações. ViewModels/providers coordenam estado e ações; regras e contratos não dependem de widgets, Riverpod ou banco. Repositórios encapsulam acesso a dados. `presentation` não importa implementações `data` diretamente; montagem de dependências fica na composição apropriada. Defina fronteiras explícitas entre features.
- Riverpod para estado e composição, GoRouter para rotas e Drift + SQLite para dados locais são decisões arquiteturais alvo; versões e APIs precisam ser validadas com Flutter 3.47.4. Não declarar implementados antes da prova. Respeite o ciclo de vida e encerre recursos; não crie fonte duplicada de verdade.
- `core` abriga apenas capacidades realmente compartilhadas. Use o prefixo `Shared` nos componentes de interface reutilizáveis; widget privado de uma feature permanece nela. Evite transformar `core` em depósito de componentes específicos ou duplicar sem necessidade.

## Interface, textos e acessibilidade

- Para desenho e revisão visual, use `impeccable` como referência principal e `design-taste-frontend` como apoio para crítica e refinamento quando estiverem disponíveis. Leia as instruções aplicáveis à tarefa; adapte ao Flutter e às plataformas atendidas. A direção visual aprovada e as instruções do usuário prevalecem. Não alegue validação em navegador ou dispositivo sem executá-la.

- Crie cores e estilos semânticos em tema claro/escuro, consumidos por contexto (`context.colors`, `context.textTheme` ou equivalentes tipados); localize textos com `context.l10n` e recursos pt/en gerados. Não use cores fixas ou texto de interface novo em features. Valores de dados do usuário não são traduções. Não guarde `BuildContext` global nem strings traduzidas no ViewModel.
- Projete duas composições por viewport: retrato e paisagem. Uma largura intermediária em paisagem usa os mesmos componentes com menos colunas e drawer recolhido por padrão; não crie terceira interface específica de tablet. Em retrato, na Web e no mobile, use drawer acionado por ícone no topo, sem barra inferior de navegação; preserve uma ação de voltar nos detalhes quando necessária. Determine colunas pelas constraints locais, não pelo tipo do aparelho.
- Preserve foco, estado e navegação ao redimensionar quando possível; respeite escala de texto, safe area, teclado, leitor de tela, movimento reduzido e contraste. Não prenda a escala do sistema em 1. Status usa texto/ícone além de cor. Valide transparência sobre o fundo efetivo.
- Consulte [tema e componentes](docs/architecture/theme-and-localization.md) e [referências visuais](docs/design/README.md); imagens são conceitos, não promessa de dados ou funções.

## Qualidade e segurança

- Execute verificações proporcionais à fatia, incluindo testes de comportamento e análise estática; em mudanças Web/nativas documente builds e verificações por plataforma. Registre comandos, resultados e bloqueios; não afirme sucesso de um comando não executado.
- Preserve testes existentes; não silencie lints nem remova verificações para obter verde. Não registre senhas, tokens ou dados pessoais; trate dados importados como não confiáveis.
- Não coloque credenciais, respostas de recuperação ou tokens em backup. Guards não substituem autorização no backend. Não assuma sincronização automática dos dados de negócio.
- Flutter 3.47.4 é alvo, mas `.fvmrc` ainda pode apontar outra versão até a tarefa de atualização ser concluída. Não instale/atualize ferramentas globais silenciosamente.

## Git

- Seguir [Gitflow e convenções](docs/infra/git-workflow.md): branches `feature|bugfix|hotfix/PX-001-slug` ou `release/X.Y.Z`, commits `tipo(PX-001): descrição` e PRs `[PX-001] Descrição`. Não fazer push direto em `main` ou `develop`; encaminhar PRs aos destinos documentados.
- O identificador vem da spec local, não de ticket externo. Consulte e atualize o índice de specs ao criar uma nova iniciativa; não reutilize IDs. A configuração de proteção e CI ainda não foi comprovada.
