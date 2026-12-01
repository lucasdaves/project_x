# Plano de modernização do ProjectX

Status: proposta para revisão; nenhuma implementação autorizada por este documento. Diagnóstico estático em 28/11/2026; funcionalidades e builds ainda precisam ser executados e inventariados.

## Objetivo e premissas

Modernizar o gerenciador de projetos, clientes, fluxos e finanças para profissionais autônomos, preservando dados e regras existentes. Priorizar Android, iOS e Web responsiva, com PWA como experiência de desktop. Referências visuais fornecidas orientam materiais e composição, não conteúdo de jogos. Público internacional, com português e inglês na primeira versão. A direção é autenticação e assinatura remotas, dados de negócio locais por dispositivo e backup sob controle do usuário em suas próprias contas de armazenamento; não hospedar backups de dados de negócio em infraestrutura própria. Detalhes de offline e integração com provedores permanecem em aberto.

## Contexto de implantação

O usuário informou que o ProjectX nunca foi para produção. Não presumir base de usuários de produção ou migração obrigatória de dados reais; verificar se há dados de desenvolvimento que o usuário deseja preservar antes de substituí-los. Conta/assinatura, política offline, backup e criptografia, inventário de versões e dados existentes e detalhes de publicação/plataformas ficam para depois, sem bloquear fundação e interface. Antes de lançar ou implementar esses fluxos, retomar as decisões e testes pertinentes.

## Prioridades do produto

Ordem declarada pelo usuário; dependências técnicas e segurança podem exigir fundações antes de uma entrega visual completa:

1. Atualizar globalmente a disposição das telas, com shell compartilhado e linguagem visual coerente.
2. Implementar composições responsivas em retrato e paisagem, sem layout exclusivo para tablet.
3. Garantir Android, iOS e Web, com PWA instalável e política explícita de atualização/offline.
4. Organizar o código em feature-modules, com migração gradual e responsabilidades MVVM claras.
5. Criar documentação viva e diretivas de agentes verificáveis, atualizadas junto de cada mudança.
6. Implementar os temas claro e escuro validados visualmente, com tokens semânticos e contraste.
7. Implementar login e validação de assinatura remotos, importação/exportação e backup conforme [planejamento de backup](../docs/specs/backup/README.md).

**Fundação transversal:** atualizar o projeto para Flutter 3.47.4, versão que o usuário identificou e que existe no cache FVM local, após baseline e teste de compatibilidade. O `.fvmrc` atualmente declara 3.41.9; não foi alterado neste planejamento e a execução de 3.47.4 ainda não foi validada. Não pressupor que seja a stable mais recente publicada. Atualizar dependências e configurações nativas em incrementos, com builds/testes e rollback rastreável. Proteger dados legados, estabelecer testes e CI, acessibilidade e tradução pt/en desde as primeiras fatias. Não transportar o login inseguro atual para produção Web.

**Estratégia de entrega:** primeiro inventário, baseline e segurança dos dados; então validar Flutter e dependências, esboçar shell e contratos de feature/tema e provar Web/persistência. Entregar uma fatia vertical representativa com shell, responsividade, tema e feature organizada; migrar as demais telas progressivamente. Documentação e testes acompanham cada etapa. Login remoto e backup dependem do desenho da identidade, das migrações e das decisões offline, sem impedir o protótipo visual local. A ordem de prioridade define valor de produto, não obriga implementar camadas em ordem que provoque retrabalho.

## Diagnóstico inicial

- `pubspec.yaml` fixa Dart >=3.3.3 e dependências antigas; `.fvmrc` aponta Flutter 3.41.9. Isso é uma configuração declarada, não prova de que o projeto compila nessa versão. Validar versão instalada e stable no início, adotar como alvo 3.47.4 após validação e registrar resultados; não trocar versões às cegas.
- `lib/` agrupa controllers, models e views globalmente; há serviços de banco, memória e exportação, além de componentes em `view/widgets`. Controllers globais usam RxDart e singletons.
- A pasta Web e manifest existem, mas `AppController`, `AppResponsive` e `DatabaseService` usam `dart:io`/`Platform`; o banco usa FFI e rejeita Web. A exportação grava em diretório local. É necessário testar cada capacidade por plataforma, não presumir suporte por existir diretório.
- Banco SQLite versão 1, com dados relacionais; inicialização captura erros e segue. Inventariar schema, transações, formatos e dados reais antes de modificá-lo. Não há diretório `test/` identificado nesta inspeção.
- Login persiste login e senha juntos, consulta senha no banco e recuperação redefine senha para valor fixo. A solução depende do modelo de dados e de ameaças; não transportar esse contrato para Web ou sincronização.
- `MaterialApp` fixa pt-BR apesar de declarar inglês, textos estão distribuídos na UI, cores/estilos usam utilitários globais, e escala de texto é limitada a 1. O manifest ainda tem nome/descrição genéricos e orientação retrato.
- README descreve objetivo e funcionalidades, mas não setup, arquitetura ou limitações. A existência de lembretes descrita ali deve ser confirmada no inventário antes de ser tratada como funcionalidade disponível.

## Arquitetura proposta

Adotar **MVVM por feature** como decisão arquitetural: views/widgets renderizam estados e encaminham ações; ViewModels coordenam estado e casos de uso; repositórios expõem contratos de dados; implementações encapsulam plataforma. Usar o vocabulário MVVM de forma consistente e documentar responsabilidades. Evitar impor uma camada de domínio complexa onde não traz benefício. Direção escolhida: Riverpod para estado e composição de dependências, GoRouter para navegação e Drift + SQLite para persistência; validar as versões e a integração no Flutter 3.47.4 por prova técnica antes de fixá-las. Não adotar Cubit/Bloc ou get_it por padrão. Decidir uso de geração de código após prova e custo de manutenção.

```text
lib/
  app/             # inicialização, composição, navegação e configuração
  core/            # tema, localização, falhas e infraestrutura realmente compartilhada
  features/
    access/        # sessão e acesso, conforme decisão de segurança
    dashboard/
    clients/
    projects/
    workflows/
    finances/
    settings/
      presentation/ # views, widgets, view models e estado
      domain/       # entidades e contratos quando necessários
      data/         # repositórios e fontes de dados da feature
```

As subpastas `presentation/domain/data` são replicadas dentro de cada feature quando necessárias, não concentradas em `settings`. Dependências apontam para contratos; `presentation` não importa implementações de `data`; domínio independe de Flutter e plataforma. Compartilhamento entra em `core` somente quando houver uso real entre features. Começar com módulos em pastas, sem transformar cada um em pacote antecipadamente. Migração por fatias verticais, com adaptadores de transição; não mover tudo de uma vez. Testes de arquitetura devem impedir novas dependências indevidas.

## Estado, navegação e persistência — decisões de arquitetura

- **Drift + SQLite:** escolha de direção para dados relacionais locais. Provar abertura e migração de cópia do banco legado, transações que incluam revisão global e integridade de valores e relações. No Web, avaliar modo de armazenamento efetivo, concorrência entre abas, fallback, erros, workers/WASM, segurança de headers e interação com login social. Não confundir persistência do navegador com backup.
- **Riverpod:** usar providers para compor dependências, repositórios e ViewModels; `Notifier`/`AsyncNotifier` ou providers de stream conforme o caso, com estados imutáveis de carregamento, sucesso e erro. Drift é a fonte dos dados locais e suas consultas reativas alimentam providers, sem duplicar estado permanentemente. Definir ciclos de vida, descarte, invalidação por alteração e limpeza de dados de sessão no logout/troca de conta; testes usam overrides. Gerar código é decisão posterior. Migração gradual de `BehaviorSubject`/singletons por feature, sem coexistência indefinida ou múltiplas fontes de verdade.
- **GoRouter:** compor configuração raiz e rotas por feature, com shell compartilhado para retrato/paisagem e URLs estáveis. Tratar parâmetros inválidos, recurso não encontrado localmente, rota inexistente, voltar/avançar/reload Web e deep link em abertura fria/quente. Rotas devem recuperar dados por identificador, sem depender de objeto transitório em memória; IDs locais não garantem que um link compartilhado exista em outro dispositivo ou conta. Links externos não carregam dados sensíveis.
- **Guardas de acesso:** modelar sessão e assinatura como estados explícitos: inicializando, autenticado, não autenticado, validação indisponível/offline e assinatura válida/inválida/indeterminada. Redirecionamento observa estado sem recriar o router nem perder pilha; evitar loops e preservar destino interno validado para retorno após login. Comportamento offline e acesso a backup após vencimento permanecem decisões de produto. Guards são navegação/UX, não autorização de segurança: backend valida credenciais e direitos em cada operação remota; controles locais seguem modelo de ameaças próprio.
- **Deep links nativos/Web:** configurar domínio e arquivos de associação para Android App Links e iOS Universal Links, além de fallback Web e hospedagem SPA com rewrite seguro. Testar verificação de domínio, inicialização fria/quente, parâmetros, links inválidos e retorno após login em dispositivos reais; deep linking não é entregue apenas por adicionar GoRouter.

## Plataforma, dados e segurança

1. Levantar fluxo atual e criar cópias de bancos representativos, incluindo relacionamentos, valores financeiros e caracteres especiais. Criar plano de backup, migração versionada, validação e restauração; testar falhas e rollback antes de executar sobre dados reais.
2. Provar um repositório com implementação nativa e Web, verificando persistência, concorrência, limites e migração; escolher tecnologia após prova. Banco local no navegador está sujeito a política de armazenamento/remoção e não é backup. Definir exportação/importação verificável e tratamento de arquivos por plataforma.
3. A direção é dados locais por dispositivo e autenticação/assinatura remotas, sem sincronização automática de dados de negócio. O backend de identidade ainda tratará dados de conta e cobrança; definir seus contratos e política de retenção. Transferência entre dispositivos ocorre por backup explícito, sem prometer mesclagem automática. Inventariar dados pessoais e financeiros, modelar ameaças, migrar credenciais existentes sem perda e redesenhar recuperação. Não guardar senhas reversíveis nem recriar a senha fixa; escolher mecanismos apropriados ao modelo final e avaliar com especialista antes de publicar.
4. Web: inicialização sem APIs exclusivas de `dart:io`, adaptação de download e armazenamento, navegação por URL e recarregamento. PWA exige HTTPS, manifest correto, estratégia explícita de cache/atualização e experiência offline testada; instalação e recursos variam por navegador. Validar Chrome/Edge em desktop, Safari no macOS e navegadores móveis definidos. Instalações de navegadores distintos podem ter dados separados. Ver [Flutter Web deployment](https://docs.flutter.dev/deployment/web), [instalação de PWA](https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps/Guides/Installing) e [limites de armazenamento](https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria).
5. Priorizar distribuição Android/iOS e Web/PWA; suspender suporte e CI de desktop nativo apenas após inventário e confirmação de paridade dos fluxos necessários. Não remover pastas nem dados nesta fase. Avaliar acesso a arquivos, impressão/exportação, offline e atalhos antes de concluir que PWA substitui aplicativos nativos.

## Direção de identidade, dados e backup — refinamento

Detalhamento e tarefas de implementação: [planejamento de backup](../docs/specs/backup/README.md).

- **Fronteira:** dados de clientes, projetos, fluxos e finanças permanecem no dispositivo. Serviço remoto autentica e verifica assinatura; necessariamente trata dados de conta e cobrança, mas não recebe dados de negócio por padrão. Login e autorização de acesso ao provedor de backup são consentimentos separados; entrar no app com uma conta social não concede automaticamente acesso ao armazenamento. Definir o destino dos dados locais ao sair da conta ou trocar de usuário, sem apagamento automático.
- **Offline:** propor sessão e comprovação de assinatura com validade limitada e verificável, última verificação e prazo de tolerância configurados no produto; primeiro acesso, revogação, expiração, relógio incorreto e indisponibilidade precisam de decisões explícitas. Não prometer operação ilimitada sem validação remota. Definir também acesso a exportação e recuperação de dados quando assinatura expirar.
- **Formato:** recomendar snapshot lógico em JSON versionado, opcionalmente empacotado/comprimido e criptografado, com extensão própria e especificação publicada; SQL é específico do banco e pode executar comandos perigosos se importado, XML adiciona complexidade sem benefício identificado. Limitar tamanho e profundidade, validar schema, referências e valores antes de importar; nunca executar SQL de arquivo. Não incluir tokens, senhas ou segredos no backup.
- **Metadados separados:** `backup_format_version` define o contrato do arquivo; `schema_version` acompanha migrations da base; `app_version` é diagnóstico. Incluir identificador estável do conjunto de dados e conta associada, ID único do snapshot, identificador do snapshot ancestral/base, data de criação UTC, `updated_at` global informativo, revisão local monotônica, integridade e metadados de criptografia. Revisão local não é relógio global: duas instalações podem divergir partindo da mesma base.
- **Detecção de alterações:** toda transação de negócio bem-sucedida, inclusive exclusões e alterações em lote, atualiza atomicamente revisão local e `updated_at`. A revisão identifica mudanças desde o último snapshot reconhecido no próprio dispositivo. Relógios podem estar errados e horários iguais não provam equivalência; timestamp indica recência aparente, não decide sobrescrita nem causalidade.
- **Conflitos:** comparar ID do conjunto, snapshot ancestral e estado local. Se o local não mudou desde a base e o backup é descendente comprovado, restauração pode ser oferecida; se o backup é a base e o local mudou, oferecer exportação. Se ambos mudaram, forem de origens diferentes, ou a ancestralidade não puder ser comprovada, sinalizar conflito e preservar ambos; não escolher automaticamente pelo horário. Exibir datas como orientação, dispositivo/origem quando disponíveis, e opções explícitas para salvar cópia e restaurar. Sem mesclagem por registro nesta fase.
- **Restauração segura:** inspecionar e validar arquivo em área temporária, verificar formato, integridade, conta, compatibilidade e capacidade; testar migrations em cópia, mostrar resumo e exigir confirmação para substituir dados locais. Criar ponto de restauração local antes da troca atômica; falha mantém base anterior. Arquivos futuros incompatíveis são recusados sem modificação. Testar interrupção, backup corrompido, versão antiga e divergência entre dispositivos.
- **Privacidade:** recomendar criptografia autenticada no cliente com biblioteca consolidada e frase secreta própria; chave não vai no arquivo e recuperação de frase é decisão explícita — sem chave, backup cifrado não é recuperável. Definir tratamento de metadados visíveis, integridade autenticada, rotação e mensagens de recuperação. Evitar dados de negócio em logs e telemetria. Checar implicações de distribuição e privacidade antes do lançamento.
- **Entrega em etapas:** o usuário prefere suas próprias contas Google/iCloud a armazenamento de backup hospedado pelo ProjectX. Começar com exportar/importar arquivo pelo seletor do sistema ou navegador, permitindo ao usuário escolher pasta sincronizada por Drive/iCloud quando disponível. Integrações diretas são incrementos separados e opcionais: Google Drive requer OAuth e menor escopo adequado; `drive.file` facilita arquivos acessíveis ao usuário, enquanto `appDataFolder` é oculto e pode ser apagado ao desconectar o app. iCloud Drive via seletor não equivale a uma API Web de arquivos; CloudKit é produto e integração distintos. Provar disponibilidade em Android, iOS e Web, incluindo permissão revogada, cota, conexão e conflitos antes de prometer paridade. Fontes: [escopos Drive](https://developers.google.com/workspace/drive/api/guides/api-specific-auth), [appDataFolder](https://developers.google.com/workspace/drive/api/guides/appdata), [CloudKit JS](https://developer.apple.com/documentation/CloudKitJS).

## Experiência e identidade visual

A referência mostra uma interface escura de trabalho: navegação lateral estreita e arredondada, painéis em camadas, bordas suaves, botões com relevo discreto e transparência controlada. Aplicar essa linguagem a dados reais de projetos e finanças, com hierarquia legível e ações evidentes; não reproduzir estrutura ou textos da biblioteca de jogos.

- Duas composições: retrato e paisagem, decididas pelo viewport disponível, sem uma terceira interface de tablet. Em paisagem, o tablet usa a mesma composição do desktop, com menos colunas conforme a largura útil (por exemplo, três cards tornam-se dois); em retrato, priorizar fluxo vertical e drawer aberto por ícone no topo, tanto na Web quanto no mobile, sem barra inferior de navegação. O drawer começa recolhido por padrão em paisagem com espaço horizontal limitado e pode ser expandido ou recolhido; em espaço amplo, começa expandido. Persistir preferência explícita quando viável e definir sua precedência sobre o padrão automático. Painéis se reorganizam quando não couberem, sem reduzir conteúdo ou alvos de toque proporcionalmente.
- **Wrapper responsivo:** o `AppLayout` atual recebe duas árvores, mas decide com estado global (`AppResponsive`) e ignora as constraints do `LayoutBuilder`; o limiar de proporção 1,7 classifica como retrato algumas janelas mais largas que altas. O bootstrap também restringe orientação por plataforma, e o dimensionamento global escala valores proporcionalmente. Isso conflita com redimensionamento de janela e com Web. Planejar migração gradual para um shell compartilhado que lê constraints locais, safe areas e tamanho de texto, com duas composições e componentes reutilizados. Definir o critério retrato/paisagem pelo viewport (incluindo caso quadrado), e usar largura útil independente da orientação para colunas, drawer e painéis; não inferir pelo tipo de dispositivo. Reavaliar bloqueios de orientação móvel e estado global sem alterá-los até implementação. Limiares resultam da largura mínima dos componentes e validação visual, não de modelos de aparelho.
- **Grades e navegação:** calcular quantidade de colunas pela largura disponível após drawer, margens e espaçamento, preservando largura mínima legível dos cards; 3→2→1 é exemplo, não promessa de breakpoint fixo. Drawer por ícones deve ter rótulos semânticos, tooltip em ponteiro, foco visível e alvos adequados. Ao redimensionar ou girar, preservar rota, formulário, rolagem e seleção sempre que possível; testar transições com teclado, toque e escala de texto.
- Criar tokens semânticos para superfície, texto, borda, estados, profundidade, transparência e tipografia; expor por `Theme.of(context)`/extensões tipadas e `context.textTheme`, sem cores fixas nas features. Avaliar tema claro/escuro conforme preferência do usuário, com contraste e estados acessíveis em ambos; aparência escura é a referência inicial, não decisão de exclusividade.
- Liquid glass é tratamento pontual em navegação e sobreposições, com alternativa opaca e controle de custo de blur. Botões devem ter estados normal, hover, foco, pressionado e desabilitado; evitar que transparência prejudique leitura ou desempenho.
- Textos de interface por localização contextual (`context.l10n` ou equivalente gerado), em português e inglês desde a primeira versão; revisar rótulos, moeda, datas, mensagens de erro, vazios e termos de domínio. Declarar idiomas somente quando traduzidos e testados. Dados inseridos pelo usuário não são strings de localização.
- Acessibilidade: respeitar escala de fonte do sistema, contraste, leitor de tela, navegação por teclado, foco visível, alvos de toque, redução de movimento e safe areas. Validar tabelas e formulários com conteúdo extenso e janelas redimensionadas.
- Criar protótipo do dashboard e uma jornada completa de projeto/cliente com dados representativos; validar primeiro carregamento, vazio, falha, sucesso e carregamento antes de disseminar componentes.

## Documentação inspirada em mletras/mobile-app

A referência usa README para operação, AGENTS.md para regras, `docs/README.md` como mapa e camadas `architecture/`, `journey/`, `modules/`, `infra/`, `specs/` e `api-reference/`; módulos têm regras identificadas de forma estável e specs preservam decisões por mudança. Adaptar a estrutura, não copiar regras de um projeto corporativo ou inventar endpoints.

- `README.md`: produto, requisitos, setup FVM, execução/testes/builds por plataforma, status e links.
- `AGENTS.md`: convenções concisas e verificáveis, limites de camadas, contexto de tema/textos, testes e obrigação de atualizar documentação na mesma mudança.
- `docs/README.md`: mapa, responsabilidade e momento de atualização.
- `docs/architecture/`: arquitetura, estado/DI, persistência, navegação, tema/localização e qualidade; descrever estado vigente e distinguir proposta de implementação.
- `docs/journey/`: navegação e principais fluxos; `docs/modules/`: contrato, regras com IDs estáveis e lacunas por domínio; `docs/infra/`: setup, builds, deploy Web e suporte por plataforma.
- `docs/specs/modernizacao/`: spec, plano e tarefas evolutivas; `api-reference/` apenas quando existir contrato de serviço. `CHANGELOG.md` registra mudanças por versão. Evitar documentar como fato o que ainda precisa ser confirmado.

## Sequência e critérios de saída

As tarefas detalhadas estão em [todo.md](todo.md). Marcas de aceite são evidências, não autorização para iniciar implementação.

1. **Inventário e baseline:** mapear jornadas, regras, schema, dependências e dados; registrar analyze/test/build e falhas sem mascará-las.
2. **Decisões de produto e proteção dos dados:** retomar política offline e backup, autenticação e migrações quando essas capacidades entrarem em implementação; usar dados fictícios na fundação e preservar eventuais dados de desenvolvimento que o usuário queira manter.
3. **Toolchain e fundação:** validar e fixar Flutter 3.47.4 no projeto, atualizar dependências em incrementos, preparar CI e os contratos de arquitetura, localização e tema.
4. **Prova vertical:** inicializar Android, iOS e Web; entregar um fluxo real de cliente com persistência e teste de restauração; validar UI e navegação.
5. **Migração progressiva:** projetos, fluxos, finanças, dashboard e configurações em fatias independentes, com equivalência de regras e dados financeiros.
6. **PWA e lançamento:** instalação, cache, atualização e offline de acordo com decisão; testar matriz real, segurança, performance e acessibilidade; documentar limitações e plano de retorno.

Cada etapa mantém uma versão executável quando tecnicamente possível. Antes de migrar dados reais: backup restaurável, ensaio com cópias e critério explícito de rollback. Antes de lançar: testes unitários de regras financeiras e migração, widget e integração para jornadas críticas; análise estática; builds Android/iOS/Web; testes manuais em dispositivos/navegadores reais, com evidências e limitações registradas. Sem métricas de desempenho arbitrárias: medir baseline e definir orçamento por tela/dispositivo antes de otimizar.

## Riscos e decisões pendentes

| Ponto | Consequência | Resolução |
|---|---|---|
| Política offline e backup | Define validade da assinatura, conflitos e acesso aos dados | Definir prazos e comportamento antes da arquitetura definitiva |
| Dados antigos e esquema | Perda ou alteração de valores | Backup, migrações transacionais e restauração ensaiada |
| Senhas e recuperação atuais | Exposição de dados e acesso indevido | Redesenho de identidade e migração segura antes de publicação |
| Web/PWA e plugins | Builds ou recursos incompatíveis | Prova por plataforma e substituição gradual |
| Blur e tabelas densas | Queda de desempenho e legibilidade | Medir em hardware real; fallback opaco |
| Temas e política de idiomas | Mudam conteúdo e priorização | Validar variantes visuais; português e inglês são requisitos iniciais |
| Desktop nativo | Integrações podem não ter equivalentes Web | Só descontinuar após validar capacidades e usuários |

## Build e distribuição — referência mobile-app

Adotar scripts locais pequenos e documentados, builds Android/iOS/Web, FVM consistente, verificação e rastreabilidade de artefatos conforme [plano de build](../docs/infra/build-and-release.md). CI e serviços externos serão escolhidos oportunamente. Shorebird é opção futura para Android/iOS, não solução de atualização Web/PWA. Seguir o [Gitflow adotado](../docs/infra/git-workflow.md); não copiar flavors, credenciais ou configuração de produtos terceiros.
