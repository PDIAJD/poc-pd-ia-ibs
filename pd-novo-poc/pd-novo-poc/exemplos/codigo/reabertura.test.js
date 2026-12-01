// PASSO "teste antes": copie para app/reabertura.test.js e envie no PR. O CI deve ficar VERMELHO.
// Cada teste corresponde a um Cenário da especificação.
const test = require("node:test");
const assert = require("node:assert");
const { reabrirPorAbrangencia } = require("./reabertura.js");

const base = () => [
  { unidade: "Fortaleza", abrangencia: "Regional Nordeste", situacao: "fechada" },
  { unidade: "Recife", abrangencia: "Regional Nordeste", situacao: "fechada" },
  { unidade: "Natal", abrangencia: "Regional Nordeste", situacao: "aberta" },
  { unidade: "Curitiba", abrangencia: "Regional Sul", situacao: "fechada" },
];

test("Cenário: reabrir por abrangência", () => {
  const r = reabrirPorAbrangencia(base(), "Regional Nordeste", "ajuste de produção");
  assert.strictEqual(r.reabertas, 2);
  assert.ok(r.competencias.filter((c) => c.abrangencia === "Regional Nordeste").every((c) => c.situacao === "aberta"));
  assert.strictEqual(r.competencias.find((c) => c.unidade === "Curitiba").situacao, "fechada");
});

test("Cenário: competência já aberta", () => {
  const r = reabrirPorAbrangencia(base(), "Regional Nordeste", "ajuste de produção");
  assert.strictEqual(r.ignoradas, 1);
  assert.match(r.mensagem, /1 ignorada/);
});

test("Cenário: sem justificativa", () => {
  assert.throws(() => reabrirPorAbrangencia(base(), "Regional Nordeste", ""), /justificativa/i);
});
