// Testa as regras do fluxo localmente:  node --test scripts/testar-regras.js
const test = require("node:test");
const assert = require("node:assert");
const fs = require("node:fs");
const path = require("node:path");
const R = require("../.github/scripts/regras.js");

const corpoDemanda = `### Origem

Demanda (Clarity)

### Identificador na origem

DEM-2026-0412

### Produto

seamp

### Necessidade

Reabrir competências em lote.

### O que é a solução?

Transacional

### O que será feito?

Modernização

### Em que fase está o produto?

Legado

### Compromisso ou prazo (se houver)

_No response_`;

test("lê o formulário da issue", () => {
  const f = R.lerFormulario(corpoDemanda);
  assert.strictEqual(f["O que será feito?"], "Modernização");
  assert.strictEqual(f["Compromisso ou prazo (se houver)"], "");
});

test("caracterização: modernização de legado -> completo + preparar", () => {
  const f = R.lerFormulario(corpoDemanda);
  const c = R.caracterizar({ solucao: f["O que é a solução?"], intervencao: f["O que será feito?"], fase: f["Em que fase está o produto?"] });
  assert.strictEqual(c.caminho, "completo");
  assert.ok(c.rotulos.includes("preparar-produto"));
  assert.ok(c.rotulos.includes("intervencao:modernizacao"));
  assert.ok(c.rotulos.includes("solucao:transacional"));
});

test("caracterização: correção em evolução -> curto, sem preparar", () => {
  const c = R.caracterizar({ solucao: "Serviço ou API", intervencao: "Correção", fase: "Em evolução" });
  assert.strictEqual(c.caminho, "curto");
  assert.ok(!c.rotulos.includes("preparar-produto"));
  assert.ok(c.rotulos.includes("solucao:servico-ou-api"));
});

test("caracterização: sustentação recorrente -> esteira", () => {
  assert.strictEqual(R.caracterizar({ solucao: "Transacional", intervencao: "Sustentação recorrente", fase: "Em sustentação" }).caminho, "esteira");
});

test("grava o caminho da especificação no corpo do item", () => {
  const corpo = "### Épico (nº, opcional)\n\n#3\n\n### Especificação\n\n_No response_";
  const novo = R.gravarCampo(corpo, "Especificação", "docs/especificacao/mudancas/7-x/");
  assert.strictEqual(R.lerFormulario(novo)["Especificação"], "docs/especificacao/mudancas/7-x/");
  assert.strictEqual(R.lerFormulario(novo)["Épico (nº, opcional)"], "#3");
});

test("modelo vazio é barrado", () => {
  const md = fs.readFileSync(path.join(__dirname, "../docs/especificacao/_modelos/mudanca/especificacao.md"), "utf8")
    .replaceAll("{{ISSUE}}", "7").replaceAll("{{TITULO}}", "X").replaceAll("{{PRODUTO}}", "seamp")
    .replaceAll("{{TIPO_ITEM}}", "comportamento").replaceAll("{{CAMINHO}}", "completo");
  const { erros } = R.conferirEspecificacao("docs/especificacao/mudancas/7-x/especificacao.md", md, { prPronto: true });
  assert.ok(erros.some((e) => /critério/i.test(e)), erros.join("\n"));
  assert.ok(erros.some((e) => /Cenário/.test(e)), erros.join("\n"));
  assert.ok(erros.some((e) => /em-revisao/.test(e)), erros.join("\n"));
});

test("exemplo 549660 preenchido passa (com nº certo)", () => {
  const md = fs.readFileSync(path.join(__dirname, "../docs/especificacao/_exemplos/549660-reabrir-competencias-lote/especificacao.md"), "utf8")
    .replace(/^issue: 0.*$/m, "issue: 7");
  const { erros } = R.conferirEspecificacao("docs/especificacao/mudancas/7-reabrir-competencias-em-lote/especificacao.md", md, { prPronto: true });
  assert.deepStrictEqual(erros, []);
});

test("nº da pasta diferente do cabeçalho é barrado", () => {
  const md = fs.readFileSync(path.join(__dirname, "../docs/especificacao/_exemplos/549660-reabrir-competencias-lote/especificacao.md"), "utf8")
    .replace(/^issue: 0.*$/m, "issue: 8");
  const { erros } = R.conferirEspecificacao("docs/especificacao/mudancas/7-reabrir/especificacao.md", md);
  assert.ok(erros.some((e) => /não bate/.test(e)));
});

test("gates Preparado e Pronto", () => {
  const base = { origem: 1, admitido: 1, specNaMain: 1, specErros: [], aprovador: { login: "a" }, precisaPreparar: true, produtoApto: true };
  assert.ok(R.checarPreparado(base).every(([, v]) => v));
  assert.ok(!R.checarPreparado({ ...base, produtoApto: false }).every(([, v]) => v));
  assert.ok(!R.checarPreparado({ ...base, admitido: false }).every(([, v]) => v));
  // iteração só é exigida quando o Project está configurado
  assert.strictEqual(R.checarPreparado(base).length, 8);
  assert.ok(!R.checarPreparado({ ...base, iteracao: "" }).every(([, v]) => v));
  assert.ok(R.checarPreparado({ ...base, iteracao: "Iteração 3" }).every(([, v]) => v));
  const bot = R.checarPronto({ porBot: true, passouPreparado: 1, prMergeado: 1, aceito: 1, evidencia: 1 });
  assert.ok(!bot.every(([, v]) => v));
  const ok = R.checarPronto({ porBot: false, autorizado: true, passouPreparado: 1, prMergeado: 1, aceito: 1, evidencia: 1 });
  assert.ok(ok.every(([, v]) => v));
});

test("tarefas padrão por caminho e tipo", () => {
  assert.strictEqual(R.tarefasPadrao("completo", "comportamento").length, 5);
  assert.ok(R.tarefasPadrao("completo", "comportamento").some(([k, , , , depois]) => k === "homologar" && depois));
  assert.ok(!R.tarefasPadrao("completo", "capacidade").some(([k]) => k === "homologar" || k === "prototipo"));
  // toda tarefa padrão tem um evento que a conclui
  const chaves = new Set(Object.values(R.EVENTO_CONCLUI));
  for (const c of ["completo", "curto", "esteira"]) for (const [k] of R.tarefasPadrao(c, "comportamento")) assert.ok(chaves.has(k), k);
  assert.strictEqual(R.tarefasPadrao("esteira", "comportamento").length, 1);
});

test("Pronto barra tarefas abertas", () => {
  const f = { porBot: false, autorizado: true, passouPreparado: 1, prMergeado: 1, aceito: 1, evidencia: 1 };
  assert.ok(!R.checarPronto({ ...f, tarefasAbertas: 2 }).every(([, v]) => v));
  assert.ok(R.checarPronto({ ...f, tarefasAbertas: 0 }).every(([, v]) => v));
});

test("commits precisam citar o item", () => {
  const cs = [
    { sha: "a", commit: { message: "feat(#12): reabertura" }, parents: [1] },
    { sha: "b", commit: { message: "ajustes" }, parents: [1] },
    { sha: "c", commit: { message: "Merge branch main" }, parents: [1, 2] },
    { sha: "d", commit: { message: "fix #123" }, parents: [1] },
  ];
  assert.deepStrictEqual(R.commitsSemItem(cs, [12]).map((c) => c.sha), ["b", "d"]);
});

test("comando de bloqueio", () => {
  assert.deepStrictEqual(R.lerComandoBloqueio("/bloquear aguardando acesso ao banco #45 e #46").refs, [45, 46]);
  assert.strictEqual(R.lerComandoBloqueio("/bloquear").motivo, "");
  assert.strictEqual(R.lerComandoBloqueio("/desbloquear acesso liberado").acao, "desbloquear");
  assert.strictEqual(R.lerComandoBloqueio("vou /bloquear depois"), null);
});

test("bloqueio barra os gates", () => {
  const p = { origem: 1, admitido: 1, specNaMain: 1, specErros: [], aprovador: { login: "a" } };
  assert.ok(!R.checarPreparado({ ...p, bloqueado: true }).every(([, v]) => v));
  const f = { porBot: false, autorizado: true, passouPreparado: 1, prMergeado: 1, aceito: 1, evidencia: 1, tarefasAbertas: 0 };
  assert.ok(!R.checarPronto({ ...f, bloqueado: true }).every(([, v]) => v));
});

test("medição obrigatória", () => {
  const ok = R.lerMedicao({ "Medição — unidade": "HH (horas-homem)", "Medição — valor": "16" });
  assert.ok(ok.ok); assert.strictEqual(ok.unidade, "HH");
  assert.deepStrictEqual(R.lerMedicao({ "Medição — unidade": "PH (Pontos de História)" }).faltas, ["valor"]);
  assert.deepStrictEqual(R.lerMedicao({ "Medição — unidade": "Outra", "Medição — valor": "2,5" }).faltas, ["qual é a outra unidade"]);
  assert.ok(R.lerMedicao({ "Medição — unidade": "Outra", "Medição — valor": "40", "Medição — outra unidade": "UST" }).ok);
  const base = { origem: 1, admitido: 1, specNaMain: 1, specErros: [], aprovador: { login: "a" } };
  assert.ok(!R.checarPreparado({ ...base, medicaoFaltas: ["valor"] }).every(([, v]) => v));
});

test("comandos de exceção", () => {
  assert.strictEqual(R.lerComando("/suspender aguardando o cliente").acao, "suspender");
  assert.strictEqual(R.lerComando("/cancelar duplicado de #12").refs[0], 12);
  assert.strictEqual(R.lerComando("/retomar").acao, "retomar");
  assert.strictEqual(R.lerComandoBloqueio("/cancelar x"), null);
});
