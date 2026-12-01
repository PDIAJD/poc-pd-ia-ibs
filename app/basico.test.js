// Teste de regressão mínimo, para a suíte nunca ficar vazia.
const test = require("node:test");
const assert = require("node:assert");
const app = require("./reabertura.js");

test("módulo de reabertura existe", () => {
  assert.strictEqual(typeof app.reabrirPorAbrangencia, "function");
});
