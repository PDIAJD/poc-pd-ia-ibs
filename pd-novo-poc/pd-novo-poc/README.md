# POC — Novo fluxo PD no GitHub Enterprise

Prova de conceito para testar, no GitHub, o novo fluxo de desenvolvimento com IA:
**Épico → Item de Backlog (IB) → Tarefa**, caracterização pelas três perguntas, status com gates
(Preparado e Pronto), decisões humanas, iterações, versão no item e ligação de cada IB à especificação
em Markdown numa estrutura de pastas padronizada.

> Use uma **organização de teste**. O setup cria rótulos, tipos de issue, um Project e uma regra de proteção na `main`.

## O que tem aqui

| Peça | Onde | O que faz |
|---|---|---|
| Estrutura de especificação | `docs/especificacao/` | Três níveis: corporativa, produto e mudança (uma pasta por IB). Veja o [README da pasta](docs/especificacao/README.md) |
| Formulários | `.github/ISSUE_TEMPLATE/` | Épico, os cinco tipos de IB e Tarefa |
| Automação ("agente") | `.github/scripts/fluxo.js` + `.github/workflows/` | Caracteriza, cria a pasta de especificação e as tarefas, confere spec e commits, aplica os gates, fecha tarefas com as aprovações, marca a versão |
| Regras | `.github/scripts/regras.js` | Caminho por tipo de demanda, tarefas padrão, listas de Preparado e Pronto. Testes: `node --test scripts/testar-regras.js` |
| Código de exemplo | `app/` e `exemplos/codigo/` | Para demonstrar teste antes do código (vermelho → verde) |
| Setup e exemplos | `scripts/setup.sh`, `scripts/criar-exemplo.sh` | Configuração da organização e issues de exemplo |

## Hierarquia

```
Épico (opcional)        projeto, iniciativa ou demanda grande — para ver progresso
└── IB                  Comportamento · Capacidade · Investigação · Análise · Experimento
    └── Tarefa          trabalho de uma pessoa, com horas
```

### E a "Entrada" do deck?

No deck, **Entrada** é um **passo**: registrar a origem, caracterizar (três perguntas) e admitir. Aqui ela não é uma issue separada; o passo acontece no **primeiro nível que existir**:

| Situação | Onde fica a entrada | Exemplo |
|---|---|---|
| Correção, melhoria, achado, esteira | **No próprio IB**, que nasce direto (origem + três perguntas no formulário) | Chamado INC-88231 → IB "Corrigir mensagem…" |
| Demanda grande (caminho completo), projeto ou iniciativa | **No Épico**; os IBs filhos **herdam** a caracterização | Demanda DEM-0412 → Épico "Nova Reabertura em Lote" → IBs |
| Épico só para agrupar e ver progresso | Épico sem as perguntas; cada IB traz a sua | "Modernização do Portal da Perícia" |

A admissão (`decisao:admitido`) vale onde a caracterização está: no IB direto, ela já abre a especificação; no Épico, cobre todos os IBs filhos.

## Como o fluxo vira GitHub

| Novo fluxo | No GitHub |
|---|---|
| Registrar com a origem | Campos **Origem** e **Identificador na origem** no IB ou no Épico |
| Caracterizar (3 perguntas) | Campos do formulário → rótulos `solucao:*`, `intervencao:*`, `fase:*`, `caminho:*` + comentário do agente |
| Admissão (pessoa decide) | Rótulo `decisao:admitido` — só pessoa; bot é barrado |
| Item de Backlog e seu tipo | Issue com **issue type**; sub-issue do Épico quando houver |
| Tarefas humanas com horas | Issues do tipo **Tarefa**, sub-issues do IB, com papel, responsável e horas |
| Status | Rótulos `status:*` (um por vez), sincronizados com o campo **Status** do Project |
| Iteração | Campo **Iteração** do Project; o gate Preparado exige o IB planejado numa iteração |
| Especificação no Git | `docs/especificacao/mudancas/<nº>-<slug>/especificacao.md`, criada em **Em Análise** |
| Aprovação da especificação | PR aprovado por **outra pessoa** (CODEOWNERS) |
| Preparado | Gate: origem, admissão, produto apto, iteração, spec na `main` aprovada e bem formada |
| Código ligado à issue | PR com `Closes #<nº>` **e todo commit citando `#<nº>`** — senão o check `conferir` falha |
| Teste antes do código | CI `Testes`: o PR mostra o run vermelho e depois o verde |
| Merge aprovado por revisor | Ruleset: 1 aprovação, CODEOWNERS, checks `testes` e `conferir` |
| Pronto (só pessoa) | Gate: pessoa autorizada, passou por Preparado, PR mergeado, aceite, evidência, tarefas fechadas |
| Liberado em (versão) | Ao publicar uma **release**, cada IB com PR nela recebe `versao:<tag>`, o campo **Liberado em** e um comentário |

## Tarefas que se concluem sozinhas

Quando o IB entra em **Em Análise**, a automação cria as tarefas humanas do caminho. Cada uma **fecha sozinha** quando a aprovação ou a decisão correspondente acontece, e fica atribuída a quem aprovou:

| Tarefa | Papel · horas (completo) | Fecha quando |
|---|---|---|
| Validar o protótipo com o cliente | Analista · 2 h | Alguém aplica `decisao:prototipo-validado` no IB |
| Revisar e aprovar a especificação | Resp. Produto · 3 h | O **PR de especificação** é aprovado por quem não é o autor |
| Revisar o PR e aprovar o merge | Revisor · 1,5 h | O **PR de código** é aprovado por quem não é o autor |
| Demonstrar critérios e aceitar | Resp. Produto · 1 h | Alguém aplica `decisao:aceito` no IB |
| Homologar *(depois do Pronto)* | Cliente · 4 h | Alguém aplica `decisao:homologado` no IB |

No caminho curto são três tarefas (revisar spec, revisar PR, aceitar); na esteira, só revisar o PR. IBs que não são Comportamento não recebem protótipo nem homologação.
O trabalho do agente **não vira tarefa**: fica como comentário com evidência, sem horas.
Para mudar tarefas ou horas, edite `TAREFAS_PADRAO` em `.github/scripts/regras.js`.

## Iterações

As iterações são um campo do Project (não do repositório):

1. O `setup.sh` tenta criar o campo **Iteração** com períodos de 2 semanas. Se a sua versão não permitir, crie pela interface: Project → **+** → *New field* → **Iteration**, nome exatamente `Iteração`.
2. Em **Project → Settings → Iteração** você define a duração, adiciona iterações e intervalos (feriados, recesso).
3. Para planejar, abra a visão **Backlog**, selecione os IBs e preencha a coluna Iteração (ou arraste no Roadmap). As tarefas podem herdar a iteração do IB.
4. **Compromisso da iteração** é decisão humana: o gate Preparado só passa se o IB estiver numa iteração (quando o `PROJECT_TOKEN` estiver configurado).

## Versão no item

- O Pronto **não pede** a versão: no deck, a liberação vem depois do Pronto. O comentário do gate avisa que a versão será preenchida na release.
- Ao **publicar uma release** (`git tag v1.4.0` + *Draft a new release*, ou `gh release create v1.4.0 --generate-notes`), o workflow `Fluxo · release` encontra os PRs mergeados desde a release anterior, chega aos IBs pelo `Closes #<nº>` e marca cada um com:
  - rótulo `versao:v1.4.0` (dá para filtrar: `label:versao:v1.4.0`);
  - campo **Liberado em** no corpo da issue e no Project;
  - comentário com o link da release.

## Visões do Project

Crie pela interface do Project (*New view*). Para um quadro único de vários produtos, adicione ao mesmo Project os repositórios de todos os produtos: o campo **Repository** passa a indicar o produto.

| Visão | Layout | Filtro | Agrupar / ordenar | Para quê |
|---|---|---|---|---|
| Quadro | Board | `-type:Tarefa -type:Épico` | Colunas: Status | Andamento dos IBs |
| Iteração atual | Board | `iteration:@current -type:Tarefa` | Colunas: Status | Compromisso da iteração |
| Backlog | Table | `-type:Tarefa -status:Pronto` | Agrupar: Iteração | Planejar iterações |
| Plano | Roadmap | `-type:Tarefa` | Datas: Iteração | Plano e datas |
| Hierarquia | Table | `type:Épico` | Mostrar sub-issues | Progresso Épico → IB → Tarefa |
| Minhas tarefas | Table | `assignee:@me is:open` | Agrupar: Repository | O que é meu, em qualquer produto |
| Capacidade | Table | `type:Tarefa iteration:@current` | Agrupar: Assignees; soma de Horas | Horas por pessoa na iteração |
| Esperando decisão | Table | `status:"Em Validação"` | Agrupar: Repository | O que depende de uma pessoa decidir |
| Liberados | Table | `has:"Liberado em"` | Agrupar: Liberado em | O que saiu em cada versão |

Se o filtro por tipo (`type:`) não funcionar na sua versão, use os rótulos `tarefa` e `item:*`, que a automação também aplica.
Fora do Project, cada pessoa pode criar visões salvas no painel de Issues (ícone no topo), por exemplo `is:open assignee:@me label:tarefa`.

## 1. Preparar (15 min)

1. Crie uma organização de teste e um repositório vazio, por exemplo `pd-novo-poc`.
2. Envie este conteúdo para a `main`:
   ```bash
   cd pd-novo-poc
   git init -b main && git add . && git commit -m "POC novo fluxo"
   git remote add origin https://github.com/<org>/pd-novo-poc.git
   git push -u origin main
   ```
3. Em `.github/CODEOWNERS`, troque `@ORG/...` por times reais da organização (ou logins `@pessoa`). Commit e push.
4. Rode o setup (precisa do `gh` autenticado como owner da organização):
   ```bash
   ./scripts/setup.sh <org> pd-novo-poc
   ```
5. Confira o campo **Iteração** no Project, adicione 2 ou 3 iterações e crie as [visões](#visões-do-project).
6. Recomendado: crie o segredo `PROJECT_TOKEN` (token com acesso a Projects) para Status, Horas, Iteração e Liberado em funcionarem no Project. Opcional: variável `RESPONSAVEIS` com os logins que podem tomar decisões.

> **GitHub Enterprise Server:** sub-issues, issue types e issue fields dependem da versão. Se algum não existir,
> a automação continua funcionando com os campos dos formulários e os rótulos `item:*` e `tarefa`.
> Se a versão não tiver issue types, apague a linha `type:` dos formulários em `.github/ISSUE_TEMPLATE/` (senão o formulário dá erro).

## 2. Roteiro de teste

Use **três contas** se puder: analista/dev, Responsável pela Solução e Responsável pelo Produto (revisor). A automação faz o papel do agente.

```bash
./scripts/criar-exemplo.sh <org> pd-novo-poc
```

Isso cria os dois cenários:

### A. Demanda grande, caminho completo — Épico "Nova Reabertura em Lote"

| # | Quem | Faça | Deve acontecer |
|---|---|---|---|
| A1 | — | (criado pelo script) | Épico com `caminho:completo`, `intervencao:modernizacao`, `fase:legado`, `preparar-produto` + comentário com as decisões do caminho |
| A2 | Resp. Solução | `decisao:admitido` no Épico | Decisão registrada; Épico em Em Análise |
| A2b | (negativo) | `decisao:admitido` com conta fora de `RESPONSAVEIS` | Rótulo removido |
| A3 | Analista | *New issue → IB · Comportamento* "Reabrir competências em lote por abrangência", Épico = nº do Épico, perguntas em branco | Sub-issue do Épico; herda a caracterização |
| A4 | Analista | `status:em-analise` no IB | Pasta e PR de especificação; **5 tarefas** criadas como sub-issues |
| A5 | Analista | Na branch do PR, cole o exemplo de `docs/especificacao/_exemplos/549660-…/especificacao.md` (troque `issue: 0`), marque *Ready for review* | Check `conferir` verde |
| A6 | Resp. Produto | **Aprove** o PR de especificação; faça merge | Tarefa "Revisar e aprovar a especificação" **fecha sozinha**, atribuída a quem aprovou |
| A7 | Analista | `decisao:prototipo-validado` no IB | Tarefa "Validar o protótipo" fecha |
| A8 | Resp. Solução | Tente `status:preparado` | Gate recusa: falta `decisao:produto-apto` (no Épico) e a Iteração |
| A9 | Resp. Solução | `decisao:produto-apto` no Épico; coloque o IB na **Iteração 1** no Project; `status:preparado` | ✅ Preparado |
| A10 | Dev | Branch nova; commit `test(#<nº>): cenários` com `exemplos/codigo/reabertura.test.js` em `app/`; faça também um commit **sem** `#<nº>`; abra PR com `Closes #<nº>` | IB em Em Desenvolvimento; check `conferir` **falha** listando o commit sem item; **Testes vermelho** |
| A11 | Dev | Reescreva a mensagem do commit (`git commit --amend` ou `rebase -i`) e adicione `exemplos/codigo/reabertura.js` em `app/` com `feat(#<nº>): …` | `conferir` e **Testes verdes** |
| A12 | Revisor | Aprove o PR; merge | Tarefa "Revisar o PR" fecha; IB em Em Validação |
| A13 | Resp. Solução | `status:pronto` | Gate recusa: falta aceite, evidência e 1 tarefa |
| A14 | Dev / Resp. Produto | Comente "Evidência: …" no IB; Resp. Produto aplica `decisao:aceito` (fecha a tarefa de aceite); Resp. Solução aplica `status:pronto` | ✅ Pronto; IB fechado. Homologar segue aberta |
| A15 | Dev | `gh release create v1.0.0 --generate-notes` | IB recebe `versao:v1.0.0`, **Liberado em: v1.0.0** e comentário com a release |
| A16 | Cliente | `decisao:homologado` no IB | Tarefa Homologar fecha; barra do Épico mostra o progresso |

### B. Correção pequena, IB direto — "Corrigir mensagem de competência inexistente"

| # | Quem | Faça | Deve acontecer |
|---|---|---|---|
| B1 | — | (criado pelo script) | IB sem Épico, com `caminho:curto` e caracterização própria |
| B2 | Resp. Solução | `decisao:admitido` no IB | Já vai para Em Análise: pasta, PR de especificação e **3 tarefas** do caminho curto |
| B3 | Todos | Siga A5 → A15 | Mesmo fluxo, com menos tarefas e sem protótipo/homologação |

## O que observar na avaliação

- **Hierarquia e progresso:** a barra do Épico sobe conforme IBs e tarefas fecham.
- **Rastreabilidade:** origem → IB → pasta de especificação → PR de spec (quem aprovou) → commits `#<nº>` → PR de código (testes) → evidência → Pronto → versão.
- **Decisões humanas:** cada uma é um rótulo aplicado por pessoa, com autor e data no histórico, e fecha a tarefa correspondente.
- **O script confere; a pessoa decide:** os gates nunca aprovam; só recusam ou confirmam com a lista.
- **Lacunas em relação ao ELM:** baseline formal de requisitos, matriz de cobertura e relatórios de teste prontos. Aqui eles existiriam como scripts ou apps do Marketplace.

## Limitações da POC

- O status vive em rótulos (para os gates reagirem a eventos). O Status do Project acompanha via `PROJECT_TOKEN`.
- Sem `PROJECT_TOKEN`, o gate Preparado não confere a iteração e as horas não vão para o Project.
- PRs criados pela automação não disparam workflows até alguém enviar um commit (comportamento do `GITHUB_TOKEN`).
- A conferência da especificação contra o banco real (MCP só leitura) não está incluída: o lugar dela é o check `conferir`.
- O Épico não fecha sozinho quando todos os IBs ficam prontos; feche-o manualmente.
