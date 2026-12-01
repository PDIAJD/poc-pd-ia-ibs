---
issue: {{ISSUE}}
titulo: "{{TITULO}}"
produto: {{PRODUTO}}
tipo_item: {{TIPO_ITEM}}        # comportamento | capacidade | investigacao | analise | experimento
caminho: {{CAMINHO}}            # completo | curto | esteira
status: rascunho                # rascunho -> em-revisao (PR pronto para revisão)
---

# {{TITULO}}

## Resultado verificável

<!-- O que o usuário ou outro sistema percebe quando o item estiver pronto. Uma frase. -->

## Regras

<!-- Regras de negócio que valem para este item. Referencie regras do produto quando existirem. -->

## Critérios de aceite

- [ ] <!-- critério 1 -->

## Cenários

```gherkin
Cenário: <!-- nome -->
  Dado <!-- contexto -->
  Quando <!-- ação -->
  Então <!-- resultado -->
```

## Dados de teste e dependências

<!-- Massas de dados, acessos, sistemas vizinhos. -->

## Fora do escopo

<!-- O que este item NÃO faz. -->
