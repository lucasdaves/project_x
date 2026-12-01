# ADR-0001 — Arquitetura-alvo do ProjectX

**Estado:** aceita como direção; dependências e execução sujeitas à prova técnica. 28/11/2026.

## Contexto

O projeto organiza código por tipo global e precisa evoluir para Android, iOS e Web/PWA, com dados relacionais locais, interface responsiva e funcionalidades com limites claros. A arquitetura do `mletras/mobile-app` inspira divisão por feature, núcleo comum e componentes Shared, mas seus requisitos e bibliotecas não são copiados automaticamente.

## Decisão

Usar MVVM por feature; Riverpod para estado/composição, GoRouter para navegação e Drift + SQLite para persistência. Tema e textos são acessados por contexto na apresentação; l10n português/inglês. Interface tem duas composições pelo viewport. Sessão e assinatura são remotas; dados de negócio permanecem locais com backup controlado pelo usuário.

## Alternativas e consequências

MVC continuaria possível, mas o ViewModel ajuda a isolar estado e coordenação por tela. `sqflite` manteria API familiar, porém o Drift oferece consultas tipadas e ferramentas de migration; comprovar integração Web e migração antes de substituir. Cubit/Bloc é viável, mas o usuário prefere Riverpod; não adicionar gerenciador redundante. `Navigator` atual não atende sozinho os objetivos declarativos de URLs e deep links com a mesma conveniência. A escolha traz custo de migração, geração de código potencial, infraestrutura Web e testes de banco; não garante preservação de dados automaticamente.

## Limites

Matriz de plataformas, versões das bibliotecas, formato de backup, política de criptografia, autorização, recuperação e tolerância offline permanecem sujeitos a validação. Mudanças de decisão ganham novo ADR referenciando este; não apagar histórico.
