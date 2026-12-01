# ProjectX

Aplicativo Flutter de gestão de projetos, clientes, fluxos de trabalho e finanças, originalmente desenvolvido como trabalho de conclusão de Engenharia da Computação na UNIFEI. Autor: Lucas Daves de Melo Gonçalves.

## Situação

O aplicativo está em planejamento de modernização. O código atual contém telas e serviços legados; capacidades descritas em planos e imagens são propostas, não garantia de funcionamento. O alvo é Android, iOS e Web/PWA, preservando dados locais e oferecendo backup sob controle do usuário.

- [Mapa da documentação](docs/README.md)
- [Plano de modernização](tasks/plan.md) e [tarefas](tasks/todo.md)
- [Guia de implementação e handoff](docs/specs/modernizacao/README.md)
- [Planejamento de backup](docs/specs/backup/README.md)
- [Diretivas para agentes e colaboradores](AGENTS.md)

## Desenvolvimento

O projeto usa FVM e [.fvmrc](.fvmrc) fixa Flutter 3.47.4. A versão foi validada nesta máquina; consulte [infraestrutura](docs/infra/README.md) e a [baseline](docs/specs/modernizacao/baseline-2026-11-28.md) para os comandos executados, resultados e bloqueios por plataforma. Instale FVM e os toolchains necessários para Android/iOS/Web antes de executar builds locais.

## Direção arquitetural

A arquitetura-alvo é MVVM por feature, com Riverpod, GoRouter e Drift + SQLite, tema claro/escuro e português/inglês. Isso é uma decisão de migração, não descrição do código já implementado. Veja [arquitetura](docs/architecture/README.md) e [ADR](docs/decisions/0001-arquitetura-alvo.md).

Todos os direitos reservados.
