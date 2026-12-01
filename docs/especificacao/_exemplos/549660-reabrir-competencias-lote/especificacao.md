---
issue: 0                         # trocar pelo nº da issue criada no teste
titulo: "Reabrir competências em lote por abrangência"
produto: seamp
tipo_item: comportamento
caminho: completo
status: em-revisao
---

# Reabrir competências em lote por abrangência

## Resultado verificável

O gestor reabre, de uma só vez, as competências fechadas de todas as unidades de uma abrangência
e acompanha o processamento na aba Processamento em Lote.

## Regras

- Só competências **fechadas** podem ser reabertas.
- A reabertura exige justificativa.
- O processamento é assíncrono; o status aparece na aba Processamento em Lote.

## Critérios de aceite

- [ ] Reabre todas as competências fechadas da abrangência informada.
- [ ] Ignora competências já abertas e informa quantas foram ignoradas.
- [ ] Não permite reabrir sem justificativa.

## Cenários

```gherkin
Cenário: reabrir por abrangência
  Dado um lote com competências fechadas na abrangência "Regional Nordeste"
  Quando o gestor reabre por abrangência com justificativa
  Então as competências ficam abertas
  E o processamento aparece na aba Processamento em Lote

Cenário: competência já aberta
  Dado uma competência já aberta na abrangência
  Quando o gestor reabre por abrangência
  Então a competência é ignorada
  E a mensagem informa quantas foram ignoradas

Cenário: sem justificativa
  Quando o gestor tenta reabrir sem justificativa
  Então o sistema impede e pede a justificativa
```

## Dados de teste e dependências

- Banco de homologação com competências fechadas em ao menos duas unidades.

## Fora do escopo

- Validação de SIAPE ao informar profissionais (item separado).
