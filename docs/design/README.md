# Referências visuais

Estudos conceituais aprovados pelo usuário quanto à direção geral; não representam funcionalidades implementadas nem contratos de produto. Valores, nomes, arquivos e ações apresentados nas imagens são ilustrativos.

- [Listagem de projetos — escuro](listagem-escura-conceito.png)
- [Detalhes de projeto — escuro](detalhe-escuro-conceito.png)
- [Detalhes — claro e navegação recolhida](detalhe-claro-conceito.png)
- [Listagem — retrato com drawer](listagem-retrato-drawer.png)
- [Detalhes — retrato com drawer](detalhe-retrato-drawer.png)

Estudos anteriores com navegação inferior foram substituídos pela decisão de usar drawer; os arquivos foram preservados como histórico. As novas imagens também são conceituais: o detalhe precisa conservar uma ação de voltar acessível, apesar de ela não aparecer no estudo gerado.

Linguagem: azul-marinho/ardósia, superfícies em camadas com transparência moderada e volume discreto, acento laranja, tags legíveis e drawer recolhível. Claro/escuro compartilham semântica, não necessariamente valores. Essas imagens não comprovam acessibilidade ou responsividade; medir contraste real e validar interface implementada conforme [tema e localização](../architecture/theme-and-localization.md). Em paisagem com menos largura, reduzir colunas e recolher navegação por padrão; não criar layout de tablet separado.

No retrato, usar como referência aprovada o cabeçalho da listagem: botão do drawer, marca e ações globais (como perfil e notificações quando existirem) reunidos na mesma região superior. Reorganizar ou recolher ações conforme largura e escala de texto, preservando rótulos acessíveis e alvos de toque. Em detalhes, manter também ação de voltar quando necessária. Os ícones no conceito não comprovam que as respectivas funcionalidades existam.

## Fluxo de design e revisão

Para trabalhos de interface, usar `impeccable` como referência principal para hierarquia, responsividade, acessibilidade e estados. Usar `design-taste-frontend` como apoio para crítica visual e refinamento. Consultar as instruções de cada skill disponível e adaptá-las ao Flutter, ao uso em telas nativas e à Web; não presumir que suas ferramentas de inspeção Web funcionem para aplicativos nativos. As escolhas aprovadas pelo usuário e os requisitos do projeto têm prioridade. Validar a implementação renderizada nos tamanhos e plataformas aplicáveis, incluindo contraste real e interação, e registrar o que não pôde ser verificado.
