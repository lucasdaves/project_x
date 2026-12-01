# Handoff para implementação e revisão

O usuário seleciona GPT-6 Luna em nível médio no chat de implementação. Este documento não cria chat, não muda modelo e não autoriza execução fora do escopo da tarefa escolhida. Outro chat revisa o diff e os resultados.

## Mensagem inicial para o chat de implementação

```text
Trabalhe no repositório project_x. Leia AGENTS.md, docs/README.md,
docs/specs/modernizacao/README.md e tasks/todo.md. Faça somente o primeiro
pacote recomendado: inventário de telas e baseline técnica das tarefas 1–2, sem alterar a
versão do Flutter, comportamento, banco de dados real ou dependências globais.
Preserve alterações existentes. Documente fatos versus hipóteses, comandos,
resultados, falhas preexistentes e bloqueios. Conta, assinatura, política offline, backup, dados antigos e publicação foram adiados; não os trate como pré-requisito para esta fatia. Não inclua dados
pessoais ou credenciais. Entregue relatório e arquivos alterados para revisão.
```

## Mensagem para revisão neste chat

```text
Revise o diff e o relatório da fatia implementada, comparando com AGENTS.md,
docs/specs/modernizacao/README.md e tasks/todo.md. Priorize correção, segurança,
integridade de dados, acessibilidade e regressões. Relate problemas acionáveis
com arquivo/linha, testes executados e lacunas; não assuma que o código foi
validado sem evidência.
```

Ao passar para outra fatia, indique objetivo, arquivos/módulos de responsabilidade, dependências, critérios de aceite, comandos de verificação e o que fica fora. Se houver mais de um agente, atribua arquivos distintos e comunique que existem outras alterações no repositório. Não execute deploy ou publicação por inferência.
