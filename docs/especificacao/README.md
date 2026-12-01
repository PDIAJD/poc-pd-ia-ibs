# Especificação: estrutura padronizada

A especificação é escrita **no Git**. Ela vale como aprovada quando o PR que a alterou foi
**mergeado com aprovação de uma pessoa que não é o autor** (exigida via CODEOWNERS).
A aprovação fica registrada no próprio PR e é repetida como comentário na issue pelo gate Preparado.

```
docs/especificacao/
├── corporativa/                 # Nível 1 — padrões do PD, segurança, regras dos agentes (mantido centralmente)
│   └── padroes.md
├── produto/                     # Nível 2 — preparado uma vez por produto, mantido no ciclo de vida
│   └── <produto>/
│       ├── contexto.md          # o que é o produto, usuários, glossário
│       ├── arquitetura.md       # componentes, integrações, banco
│       └── convencoes.md        # padrões de código, UI e testes do produto
├── mudancas/                    # Nível 3 — uma pasta por Item de Backlog
│   └── <nº da issue>-<slug>/
│       ├── especificacao.md     # OBRIGATÓRIO — critérios de aceite e cenários (Gherkin)
│       ├── visao.md             # caminho completo: Visão da Solução
│       ├── plano.md             # plano técnico / tarefas por camada
│       └── decisoes.md          # decisões técnicas e divergências devolvidas pelo desenvolvimento
└── _modelos/                    # modelos usados pela automação para criar a pasta de cada item
```

## Regras que a automação confere

| Regra | Onde é conferida |
|---|---|
| Pasta da mudança se chama `<nº da issue>-<slug>` | PR de especificação |
| `especificacao.md` tem cabeçalho com `issue`, `produto`, `tipo_item`, `caminho`, `status` | PR de especificação |
| PR pronto para revisão não pode ter `status: rascunho` | PR de especificação |
| Há seção `## Critérios de aceite` e pelo menos um `Cenário:` | PR de especificação |
| A issue citada em `issue:` existe | PR de especificação |
| Item só fica **Preparado** se a especificação está na `main`, veio de PR aprovado por outra pessoa e o IB (ou seu Épico) foi admitido | Gate Preparado |
| PR de código só passa se o item estiver **Preparado** | PR de código |
| Item só fica **Pronto** se tiver PR de código mergeado, evidência comentada e foi uma pessoa que fechou | Gate Pronto |

## Ligação item ↔ requisito

- A issue tem o campo **Especificação** com o caminho da pasta (preenchido pela automação).
- O `especificacao.md` tem `issue: <nº>` no cabeçalho.
- O PR de código cita `Closes #<nº>` e o caminho da especificação.
