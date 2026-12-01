# Documentação do ProjectX

Este diretório registra o estado do projeto e as decisões de sua modernização. **Estado atual** significa evidência no código; **alvo/proposta** não significa que a funcionalidade já existe. O [índice de identificadores de specs](infra/git-workflow.md#identificadores-de-specs) associa cada iniciativa ao seu prefixo Git. O plano de execução e checklist continuam em [`tasks/`](../tasks/plan.md).

| Área | Pergunta respondida | Atualizar quando |
|---|---|---|
| [Arquitetura](architecture/README.md) | Como é construído e como será migrado? | Mudar dependência, limite de módulo, navegação, dados, tema ou plataforma |
| [Jornadas](journey/README.md) | Como o usuário navega? | Mudar acesso, rota ou fluxo |
| [Módulos](modules/README.md) | Quais regras cada domínio oferece? | Mudar regra ou comportamento |
| [Infraestrutura](infra/README.md) | Como executar, testar e distribuir? | Mudar setup, versão, build ou publicação |
| [Decisões](decisions/0001-arquitetura-alvo.md) | Por que escolhemos a arquitetura? | Registrar nova decisão quando uma anterior mudar |
| [Modernização](specs/modernizacao/README.md) | Como implementar em fatias verificáveis? | Reordenar entregas, riscos ou critérios |
| [Backup](specs/backup/README.md) | Como preservar e restaurar dados? | Mudar contrato, segurança, migração ou suporte |
| [Design](design/README.md) | Quais referências visuais orientam o trabalho? | Aprovar nova direção ou validar tokens |

A documentação de arquitetura, jornadas e módulos deve descrever o comportamento entregue; planos e hipóteses ficam identificados. Regras de domínio receberão IDs estáveis quando forem inventariadas: não reutilizar IDs removidos. Não inventar endpoints, capacidades nem versões. [AGENTS.md](../AGENTS.md) contém diretivas para alterações.
