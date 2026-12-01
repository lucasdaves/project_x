# Backup e restauração do ProjectX

**Spec:** `PX-002` · **Estado:** planejamento proposto em 28/11/2026; não implementado. Complementa o [plano geral](../../../tasks/plan.md) e suas [tarefas](../../../tasks/todo.md). As decisões marcadas como propostas precisam ser confirmadas antes de virarem contrato definitivo.

## Objetivo e escopo

Permitir que uma pessoa faça uma cópia portátil dos dados de negócio mantidos localmente e os restaure em Android, iOS ou Web, inclusive após troca de aparelho, sem hospedar esses dados no backend do ProjectX. A primeira entrega usa arquivo escolhido pela pessoa; Google Drive e iCloud são destinos possíveis pelo seletor do sistema quando disponíveis. Integrações diretas são evolução separada e dependem de prova de viabilidade.

O app autentica e valida assinatura remotamente; login social não autoriza por si só acesso ao armazenamento. Português e inglês são requisitos. Não há sincronização automática nem mesclagem de alterações nesta versão. Backup não garante atualização entre aparelhos até que o usuário exporte e importe.

## Inventário e premissas

O schema atual em `lib/services/database/utils/database_scripts.dart` tem endereço, dados pessoais, cliente, projeto, fluxo, etapas/subetapas, finanças, operações, associações, configurações e usuário. Os valores de operações e de progresso são armazenados como texto; preservar representação e significado, sem converter dinheiro para ponto flutuante. IDs são inteiros locais e há chaves estrangeiras. A tabela de usuário contém senha e a de recuperação contém resposta/código: **nenhuma credencial ou resposta de recuperação deve integrar o backup**. Será necessário um mapeamento explícito dos dados do usuário e sua associação à identidade remota, sem perder relações.

O banco declarado é versão 1, mas isso não comprova que toda instalação tem schema idêntico. `DatabaseMethods` tem operações comuns e SQL direto, com datas de criação/atualização por registro e sem revisão global. Investigar também comandos diretos fora desse serviço, operações em cascata, schema efetivo de bancos existentes, anexos e arquivos antes de congelar o escopo. Não supor que todas as tabelas atualmente declaradas são criadas corretamente: demonstrar com banco real ou fixture reproduzível.

## Contratos funcionais

| ID | Regra |
|---|---|
| BAK-01 | Exportar captura um snapshot coerente, incluindo relacionamentos, alterações em lote e exclusões concluídas antes da captura; gravações posteriores não aparecem parcialmente nele. |
| BAK-02 | O conteúdo de negócio é definido por lista explícita de campos e entidades, não por cópia indiscriminada de tabelas. Nunca incluir senhas, respostas de recuperação, tokens ou segredos. |
| BAK-03 | O arquivo tem versão de formato independente da versão do schema e da versão do app. Arquivos de formato ou schema futuros não suportados são rejeitados sem alterar dados. |
| BAK-04 | O estado do backup mostra última cópia confirmada e se houve alterações locais depois dela. Uma tentativa, cancelamento, falha ou transferência incompleta não representa sucesso. |
| BAK-05 | Importar valida estrutura, integridade, limites, referências e compatibilidade antes de oferecer substituição; mostra origem, data, resumo e aviso claro de que os dados locais serão substituídos. |
| BAK-06 | Nenhuma divergência entre dispositivos é resolvida somente pelo horário. Se não houver ancestralidade comprovada, marcar como desconhecida ou divergente; preservar os dois lados. |
| BAK-07 | Restauração só ocorre após confirmação explícita, com cópia recuperável da base local e mecanismo de troca/recuperação comprovado para cada plataforma. Falha ou interrupção não pode deixar uma base parcialmente importada. |
| BAK-08 | Arquivo recebido é dado não confiável: nunca executar SQL dele; validar permissões, limites e tipos, inclusive em dados autenticados e decifrados. |
| BAK-09 | O backup exclui credenciais; dados pessoais/financeiros exigem proteção do arquivo e mensagens claras sobre chave e recuperação. Definir política de criptografia antes de liberar. |
| BAK-10 | A existência de conta ou assinatura não pressupõe acesso ao Drive/iCloud. Usuário escolhe origem e destino; revogação ou indisponibilidade não apaga dados locais. |
| BAK-11 | Uma atualização do aplicativo migra dados locais por etapas versionadas. Falha interrompe abertura normal e oferece recuperação; nunca recria a base silenciosamente. |
| BAK-12 | O uso dos dados e a exportação após expiração da assinatura serão definidos explicitamente; recuperação não pode depender silenciosamente de um serviço indisponível. |

## Formato proposto

Snapshot lógico em JSON, empacotado em contêiner próprio quando necessário, sem prometer extensão definitiva antes da prova. O contrato final incluirá schema legível por máquina, limites e fixtures em português neutro quanto a idioma. Não é dump SQL. Datas normalizadas têm fuso explícito; números monetários usam representação decimal exata e moeda quando aplicável. Definir política de datas legadas sem fuso sem inventar UTC.

Envelope conceitual (não é formato criptográfico definitivo):

```json
{
  "format_version": 1,
  "schema_version": 1,
  "app_version": "exemplo",
  "dataset_id": "identificador-aleatorio",
  "snapshot_id": "identificador-unico",
  "parent_snapshot_id": null,
  "created_at": "2026-11-28T12:00:00Z",
  "data_updated_at": "2026-11-28T11:59:00Z",
  "source_revision": 42,
  "payload": {"clients": [], "projects": []}
}
```

Os nomes e valores são ilustrativos; o exemplo não contém esquema completo nem parâmetros de criptografia. Um identificador aleatório de conjunto evita expor nome/e-mail; decidir se e como relacioná-lo à conta remota. Revisão é local e não comparável como relógio global entre instalações. O cabeçalho mínimo necessário para abrir o arquivo e todos os metadados relevantes devem ser autenticados pela solução criptográfica; minimizar informações visíveis. Identificador, contagem e data também podem ser dados sensíveis. Definir parâmetros de formato, codificação, proteção de integridade e evolução antes de produzir arquivos de produção.

## Alterações e histórico

Cada transação de negócio que modifica o conjunto incrementa uma revisão monotônica local e atualiza `data_updated_at` na mesma transação; exclusões em cascata, SQL direto, importações e operações em lote devem seguir regra específica e testada. Não incrementar em falhas ou operações sem alteração. A migração técnica que não altera o significado dos dados não precisa ser apresentada como edição de usuário; definir distinção no contrato e testes.

Snapshot recebe ID único e identifica sua base reconhecida. Salvar um backup registra o ID e a revisão capturada **somente depois da confirmação de gravação disponível no destino**. O seletor/navegador pode apenas confirmar início de download, não persistência efetiva: nesses casos comunicar essa limitação, não afirmar que o provedor concluiu o upload; preservar estado pendente/desconhecido. Mudanças durante exportação permanecem marcadas como pendentes. Importar um snapshot estabelece nova base local após restauração integral. Manter histórico suficiente para provar ancestralidade; `parent_snapshot_id` isolado não prova relação transitiva se snapshots intermediários não estiverem disponíveis. Se faltar prova ou um elo não for confiável, classificar como desconhecido e não sobrescrever automaticamente.

| Situação reconhecida | Indicação e ação |
|---|---|
| Mesmo snapshot e nenhuma mudança local | Cópias equivalentes conforme metadados verificados; nenhuma restauração necessária. |
| Backup descendente comprovado e local inalterado desde a base | Oferecer restauração após prévia e confirmação; não substituir silenciosamente. |
| Backup é base comprovada e local mudou | Indicar alterações locais; oferecer exportar nova cópia. |
| Ambos alterados a partir de base comum | Divergência: oferecer salvar cópia local e escolher restauração ou cancelar; sem mesclagem automática. |
| Conjunto diferente, histórico insuficiente, conta diferente ou origem desconhecida | Alertar; proteger dados e solicitar decisão explícita conforme política de vínculo de conta. |

Datas ajudam a pessoa a reconhecer cópias; não definem causalidade. Não considerar IDs fornecidos pelo arquivo como prova de autenticidade, autorização ou origem por si só. Definir como validar autenticidade da linhagem e suas limitações; sem prova suficiente usar estado desconhecido.

## Segurança e recuperação

Ativos: dados pessoais, financeiros, relações, backup e acesso à conta. Fronteiras: banco local, seletor de arquivo/navegador, arquivo importado, provedor externo e serviço de identidade. Ameaças principais: arquivo adulterado ou malicioso; backup exposto em conta compartilhada; substituição acidental; dispositivo comprometido; senha esquecida; conta de nuvem indisponível; consumo excessivo de memória; revogação de autorização.

Proposta: criptografia autenticada no cliente com implementação consolidada, frase secreta fornecida pela pessoa e derivação de chave resistente a ataques com parâmetros calibrados para os dispositivos suportados. Escolher algoritmo, biblioteca, nonce, sal, parâmetros, versionamento e testes vetoriais após prova técnica e revisão de segurança; nunca criar algoritmo próprio. Chave e frase não entram no arquivo, logs ou backend. Informar antes da exportação que sem a frase e sem mecanismo de recuperação escolhido não será possível restaurar; confirmar escolha de política para backup sem criptografia antes de implementá-lo. A criptografia do backup não protege dados já abertos em aparelho comprometido.

Definir limites de arquivo, descompressão, campos, registros e profundidade a partir de dados representativos; interromper processamento excedente sem alterar dados. Validar unicidade, tipos, referências, enums e valores financeiros. Aplicar migrações somente em base temporária. Não registrar payload, credenciais ou dados pessoais em logs; eventos contêm somente categoria de falha e correlação sem dados sensíveis. Remover arquivos temporários com cuidado, sem prometer apagamento seguro em armazenamento de navegador/flash. Revisar tratamento de backups antigos e chave antes de excluir qualquer cópia.

## Fluxos e falhas

**Exportar:** escolher arquivo/destino → informar proteção e confirmar → capturar snapshot consistente → validar serialização e cifrar → gravar → informar resultado e nível de confirmação do destino. Se dados mudaram durante a operação, informar que há alterações posteriores. Cancelamento, falta de espaço, erro de permissão, conexão ou app fechado não marca sucesso.

**Importar:** escolher arquivo → verificar limite/formato → solicitar frase se necessário → autenticar/decifrar → validar dados e migrações em staging → comparar identidade e histórico → mostrar resumo e risco de substituição → usuário confirma → criar ponto de recuperação → trocar de modo transacional ou por mecanismo comprovado → verificar integridade e reinicializar estado → informar sucesso. Ao falhar em qualquer etapa, preservar ou recuperar a base anterior e oferecer instrução clara. Arquivo incorreto, senha errada e arquivo adulterado devem ter mensagens que não revelem dados.

**Migração ao atualizar:** detectar schema real → backup/cópia recuperável → migrar incrementalmente em transações suportadas → verificar schema e integridade → registrar versão após sucesso. Após interrupção, retomar ou reverter de acordo com mecanismo testado. Não assumir que downgrade é suportado; documentar como voltar usando cópia anterior. Em Web, investigar disponibilidade e atomicidade do armazenamento escolhido antes de prometer troca equivalente à do nativo.

## Matriz de plataformas e provedores

| Capacidade | Android | iOS | Web/PWA |
|---|---|---|---|
| Exportar/importar arquivo | Seletor do sistema a provar | Seletor Arquivos a provar | Download e seleção de arquivo a provar; conclusão do download pode ser desconhecida |
| Drive/iCloud pelo seletor | Depende de apps/provedores instalados | Depende de provedores e configuração | Upload/download manual; acesso a pasta sincronizada depende do navegador e SO |
| Integração direta Google | Prova posterior de OAuth, permissões e retomada | Idem | Idem, incluindo restrições de navegador |
| Integração direta Apple | Avaliar disponibilidade e alternativa | Avaliar iCloud Drive nativo | CloudKit e iCloud Drive são serviços distintos; não presumir equivalência |
| Troca segura da base | Provar mecanismo da implementação | Provar mecanismo da implementação | Provar transação/staging e recuperação no armazenamento escolhido |

Não afirmar que arquivo foi enviado à nuvem só porque foi escrito em pasta local: sincronização pertence ao provedor. Armazenamento Web pode ser removido pelo navegador; recomendar cópia externa verificável. A seleção de biblioteca e API depende de prova em dispositivos reais e da política de suporte efetiva.

## Tarefas executáveis e checkpoints

As tarefas abaixo detalham as tarefas 18–20 do plano geral; não substituem nem duplicam seu controle de conclusão. Cada entrega deve ter PR pequeno, testes e documentação. Caminhos são indicativos porque a arquitetura está em migração.

1. **Inventário do schema e dos dados** — mapear tabelas, chaves, campos sensíveis, caminhos de escrita, anexos, valores e bancos legados. Aceite: matriz de inclusão/exclusão e fixtures anônimas abrangem relações e valores extremos. Verificar com inspeção de schema efetivo e reconciliação de contagens. Dependências: tarefas gerais 1–3.
2. **Definir contrato e decisões abertas** — congelar v1 de campos, versões, proteção, identidade e políticas de limites. Aceite: schema, exemplos válidos/inválidos e regras de compatibilidade revisados. Verificar validação dos exemplos e revisão de segurança. Dep.: 1.
3. **Provar atomicidade por plataforma** — testar staging, isolamento de leitura, restauração após interrupção e restrições do seletor. Aceite: solução documentada por plataforma com limitações. Verificar falhas injetadas e reinício real. Dep.: 1; persistência multiplataforma da tarefa geral 9.
4. **Criar fixtures e baseline de migração** — bancos anônimos representativos e snapshots com relações, exclusões e moeda precisa. Aceite: dados recuperáveis sem segredos e com resultados esperados. Verificar integridade e comparação campo a campo. Dep.: 1–2.
5. **Rastrear mudanças** — introduzir metadados e revisão transacional em todas as escritas. Aceite: alteração, exclusão, cascata e lote atualizam a revisão; rollback e operação sem alteração não atualizam. Verificar testes de concorrência/falha e auditoria dos pontos de escrita. Dep.: 3–4.
6. **Serializar snapshot** — obter leitura consistente e mapear entidades autorizadas. Aceite: round-trip preserva campos e relacionamentos sem segredos; alteração concorrente não cria mistura de versões. Verificar testes com fixtures e gravação concorrente. Dep.: 2, 4–5.
7. **Proteger o arquivo** — implementar contrato criptográfico revisado. Aceite: autenticação detecta alterações, frase incorreta não expõe payload e segredos não são persistidos. Verificar vetores, corrupção e interoperabilidade entre plataformas. Dep.: 2, 6.
8. **Exportar arquivo** — adaptar seletor e resultado por plataforma. Aceite: sucesso só no nível comprovado; alterações posteriores continuam pendentes. Verificar cancelamento, falta de espaço e interrupção em dispositivos reais. Dep.: 3, 6–7.
9. **Validar e preparar importação** — impor limites, decifrar, validar schema/referências e migrar staging. Aceite: arquivo malformado ou futuro não altera base ativa. Verificar corpus inválido, limites e versões. Dep.: 3–4, 7.
10. **Comparar estado e apresentar prévia** — implementar comparação conservadora e telas em português/inglês. Aceite: estados da matriz e substituição ficam compreensíveis; sem classificação por horário. Verificar cenários de divergência, histórico ausente, acessibilidade e escala. Dep.: 5, 8–9.
11. **Restaurar e recuperar** — criar cópia anterior e troca com recuperação por plataforma. Aceite: falha em qualquer ponto preserva base anterior ou permite recuperação documentada. Verificar interrupção em cada etapa, reinício e integridade. Dep.: 3, 9–10.
12. **Validar ciclo completo** — exportar em cada plataforma e importar nas demais. Aceite: dados e relações equivalentes, migrações funcionam e não há vazamento de credenciais. Verificar matriz cruzada, dados extremos e testes em dispositivos reais. Dep.: 8–11.
13. **Avaliar provedores diretos** — provar Google e Apple separadamente, escopo mínimo, custos, revogação, cotas e experiência de conflito; decidir se cada integração entra no roadmap. Aceite: matriz e decisão documentadas sem prometer paridade. Verificar contas de teste em plataformas suportadas. Dep.: 12.

**Checkpoints:** após 1–4, contrato e estratégia de recuperação revisados; após 5–8, arquivo exportado e verificado sem dados sensíveis; após 9–12, restauração cruzada e recuperação de falhas demonstradas. A integração direta não é pré-requisito para o primeiro backup por arquivo.

## Estratégia de testes e aceite de lançamento

- Unitários: serialização, versões, inclusão/exclusão, validação, regras de comparação, datas e moeda sem perda de precisão; vetores criptográficos.
- Banco: transações, múltiplas escritas, cascatas, migrações a partir de versões anteriores, falhas injetadas, integridade e cópia recuperável.
- Integração: exportar/importar em Android, iOS e Web; matriz cruzada, janelas/abas simultâneas, limites do navegador, reinício e interrupção durante cada fase.
- Segurança: arquivos truncados, forjados, sobredimensionados, campos inesperados, referências inválidas, senha incorreta e ausência de dados sensíveis no arquivo/logs.
- Experiência: cancelamento, destino inacessível, cota, offline, versão futura, conta divergente, conflito, frase perdida; leitores de tela, teclado e textos em pt/en.
- Antes da liberação: registrar comandos reais de análise, testes e builds conforme toolchain validada; nenhum foi executado neste planejamento. Testar dados de versões lançadas e restaurar cópias geradas em plataforma diferente. Definir métricas e limites de tamanho/tempo com dados representativos.

## Decisões pendentes

1. Criptografia obrigatória ou também opção sem criptografia com aviso? Como recuperar acesso se a frase for esquecida?
2. A restauração em outra conta ProjectX será permitida? Qual fluxo quando a identidade remota mudou ou foi excluída?
3. Qual a política para exportar/restaurar quando assinatura expirar ou o serviço remoto estiver fora do ar?
4. Quais versões de Android, iOS e navegadores formarão a matriz oficial? Há anexos fora do banco que devem ser incluídos?
5. Quantos backups e pontos de recuperação locais manter, por quanto tempo, e como lidar com falta de espaço?
6. Integrações diretas com quais provedores e em qual ordem, após a entrega por arquivo? Como o usuário escolhe conta e destino?
