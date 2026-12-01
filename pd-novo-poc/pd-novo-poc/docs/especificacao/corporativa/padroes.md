# Padrões corporativos (nível 1)

> Mantido centralmente pelo Processo de Desenvolvimento. Os agentes carregam este arquivo em toda tarefa.

## Regras para agentes

- O agente nunca move um item para **Pronto** e nunca fecha uma decisão humana.
- O agente não altera o teste que está falhando para fazê-lo passar.
- O agente não revisa o que ele mesmo escreveu.
- Todo artefato produzido por agente nasce com `status: rascunho`.
- Código e especificação não saem da rede.

## Teste antes do código

1. O teste é escrito a partir dos cenários da especificação.
2. O teste roda e **falha**.
3. A implementação é feita até o teste passar, com a regressão verde.
