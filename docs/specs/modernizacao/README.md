# Modernização — guia de implementação e revisão

**Spec:** `PX-001` · **Estado:** implementação incremental em andamento; tarefas continuam parciais até seus critérios serem verificados. Prioridades e checklist canônicos: [plano geral](../../../tasks/plan.md) e [tarefas](../../../tasks/todo.md). O usuário quer execução pelo GPT-6 Luna em nível médio, com revisão em chat separado. Use o [handoff](handoff.md) para iniciar uma fatia; não marque nenhuma etapa como concluída apenas por produzir código.

## Contexto e decisões adiadas

O projeto nunca foi para produção, conforme informado pelo usuário. Não pressupor usuários ou bancos de produção. Conta e assinatura, funcionamento offline, criptografia/backup, necessidade de dados antigos e detalhes de publicação foram adiados; não bloqueiam o trabalho de fundação, interface ou protótipos com dados fictícios. Antes de modificar ou excluir banco de desenvolvimento, verificar se há conteúdo que o usuário deseja preservar; antes de implementar ou publicar acesso, migração ou backup, resolver as respectivas políticas e validações.

## Critérios de todas as fatias

- Preservar jornadas e dados em uso, reconhecer comportamento legado e relatar diferenças; não substituir regras por informações dos mockups.
- Nomear caminhos alterados, registrar comandos e seus resultados, falhas anteriores e limitações do ambiente. Rodar análise e testes relevantes; verificar comportamento manual e builds quando a mudança exigir. Sem pular testes existentes ou silenciar alertas para obter verde.
- Em tarefas de interface, seguir o [fluxo de design](../../design/README.md): `impeccable` como referência principal e `design-taste-frontend` para apoio à crítica visual, quando disponíveis; adaptar ao Flutter e à direção aprovada.
- Novos textos aparecem em português e inglês por contexto; cores e tipografia usam tokens; responsividade atende retrato/paisagem e escala de fonte. Não criar `Shared` sem uso comum real.
- Cada mudança funcional atualiza `docs/architecture`, `docs/journey` ou `docs/modules` quando aplicável; planejamento e decisões ficam em `docs/specs` e `docs/decisions`. Versões lançadas entram no changelog. Atualizar checklist canônico somente com evidências.
- Nunca expor credenciais em fixtures, logs ou backup; não migrar base real sem cópia restaurável e ensaio.

## Sequência de trabalho

1. **Levantamento e baseline** — tarefas gerais 1–2. Inventariar telas, fluxos e regras; registrar estado de análise, builds e testes no ambiente atual. Identificar dependências de persistência sem exigir ainda inventário de dados antigos ou teste de backup. Não executar migração de dados reais.
2. **Flutter 3.47.4** — tarefa 7. Validar SDK e dependências incrementais, Gradle/Xcode conforme necessário; fixar `.fvmrc` somente quando a configuração e comandos estiverem comprovados. Registrar diferenças de plataforma e manter dados. Não atualizar instalações globais.
3. **Composição e contratos** — tarefas 8, 10 e 22. Criar app shell mínimo, tema claro/escuro semântico por contexto, l10n pt/en e componentes compartilhados efetivamente necessários. Duas composições responsivas, navegação recolhível e grids pela largura disponível; manter jornada legada enquanto migra. Testar contraste em fundos efetivos, foco e escala de texto.
4. **Prova de dados e navegação** — tarefas 9, 23–25. Provar Drift em cópia de base legada, operações e transações/revisão; Riverpod em uma feature e GoRouter com URLs/deep link, estados de sessão simulados e shell. No Web avaliar armazenamento, concorrência e headers com login. Não declarar login remoto pronto por usar mock.
5. **Piloto visual de projetos** — tarefa 11. Entregar listagem e detalhe com dados fictícios, temas, textos localizados e responsividade; não aguardar login remoto ou migração de dados. Depois, conectar gradualmente à persistência e às regras reais na tarefa 12, com viewmodel/repositório e testes de equivalência.
6. **Demais módulos** — tarefas 12–15. Migrar clientes, projetos, workflow, finanças e configurações em fatias independentes, priorizando jornada combinada de projeto e verificando cálculos e relações. Só remover pontes legadas quando não houver consumidores e testes confirmarem equivalência.
7. **Web/PWA e release** — tarefas 16–17. Configurar instalação, hospedagem, atualização e política offline; validar navegadores, segurança e desempenho reais, sem prometer dados compartilhados entre navegadores. Manter suporte desktop nativo enquanto não for tomada decisão informada.
8. **Identidade e backup** — tarefas 5, 18–21 e [backup](../backup/README.md). Fechar política de autenticação, assinatura e offline, com backend que valida direitos. Implementar exportação/importação versionada e segura antes de avaliar provedores diretos. Não considerar guard de rota autorização.

Etapas podem se intercalar por dependência; o produto prioriza layout e plataformas. As fases 1–4 são fundações para evitar retrabalho e perda de dados. Decisões pendentes de segurança e dados não devem bloquear protótipos isolados sem dados reais.

## Pacote inicial já realizado

O inventário estático e o diagnóstico em cópia estão registrados na [baseline](baseline-2026-11-28.md); permanecem pendentes validação manual e builds completos. `.fvmrc` já aponta Flutter 3.47.4, mas a validação completa por plataforma prevista no [plano específico](flutter-3.47.4-plan.md) continua aberta. Uma composição isolada de Riverpod/GoRouter para projetos foi iniciada; consulte [estado/rotas](../../architecture/state-routing-data.md) e os avanços parciais nas tarefas 24–25.

## Pacote original de inventário ao Luna

Executar **somente levantamento e baseline** das tarefas 1–2: inventário de telas e fluxos; verificação superficial de dependências de persistência; versão SDK e comandos disponíveis; relatório de riscos e falhas pré-existentes. É aceitável documentar resultados e criar fixtures anônimas se apropriado; não atualizar Flutter, instalar pacotes globais, trocar banco ou mudar comportamento nessa fatia. Verificar o que conseguir e indicar o que depende de dispositivo, credenciais ou rede. A entrega deve permitir que o revisor decida a próxima fatia sem reler todo o repositório.
