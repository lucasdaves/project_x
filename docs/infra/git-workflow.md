# Gitflow e convenções de contribuição

**Decisão adotada:** seguir o Gitflow do `mletras/mobile-app`, substituindo tickets externos por identificadores de specs locais do ProjectX. As convenções abaixo ainda não implicam proteções de branch ou CI configuradas.

## Identificadores de specs

Cada iniciativa recebe um identificador estável `PX-###` (por exemplo, `PX-001`) e um nome descritivo, atribuídos sequencialmente ao criar sua spec. Esse identificador substitui o ticket no nome da branch, commit e PR. As specs existentes são:

| ID | Nome | Spec |
|---|---|---|
| `PX-001` | Modernização do aplicativo | [modernizacao](../specs/modernizacao/README.md) |
| `PX-002` | Backup e restauração | [backup](../specs/backup/README.md) |

Não renumerar ou reutilizar IDs; novos IDs usam o próximo número disponível após conferir esta tabela. Uma mudança pertence à spec cujo escopo entrega; subtarefas não precisam de IDs externos. Alteração que abrange specs distintas deve ser dividida quando viável. Este índice é a fonte de verdade para o vínculo entre ID e spec.

## Branches

| Tipo | Padrão | Destino de PR |
|---|---|---|
| Funcionalidade | `feature/PX-001-slug` | `develop` |
| Correção | `bugfix/PX-001-slug` | `develop` |
| Correção urgente | `hotfix/PX-001-slug` | `main` |
| Release | `release/X.Y.Z` ou `release/vX.Y.Z` | `main` |

`develop` e `main` são branches de integração/release; PRs entre elas incluem a volta de `main` para `develop` após release ou hotfix. Não fazer push direto em `main` ou `develop`. Verificar o estado real do remoto antes de operar; a existência e proteção dessas branches ainda não foram confirmadas.

## Commits

Formato `tipo(PX-001): descrição`, com até 120 caracteres no cabeçalho. Tipos adotados: `feat`, `fix`, `refactor`, `docs`, `test`, `build`, `chore`, `ci`. O escopo é o identificador da spec. Não adicionar trailer `Co-Authored-By`.

```text
feat(PX-001): adiciona listagem de projetos
fix(PX-002): valida integridade do backup
```

## Pull requests e integração

Título `[PX-001] Descrição`, com o ID da spec correspondente. Seguir destinos da tabela e descrever comportamento, impacto, validações e limitações. Releases e PRs entre branches de integração seguem o tratamento que vier a ser configurado para eles, sem ID artificial. Após release ou hotfix, reconciliar `main` com `develop` por PR, conforme estratégia de merge escolhida.

## Automação planejada

A referência usa validação de nome de branch, análise e testes em pipeline Bitbucket. Para ProjectX, configurar validações equivalentes na hospedagem escolhida, usando o padrão `PX-###`, com `flutter analyze`, testes e verificações de plataforma apropriadas; shards dependem do tamanho real da suíte. Configurar proteção de branches e obrigatoriedade dos checks separadamente: um arquivo de CI por si só não bloqueia merge ou push direto. Documentar gatilhos efetivos após implantação.
