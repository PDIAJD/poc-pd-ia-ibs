// PASSO "implementa": copie para app/reabertura.js. O CI deve ficar VERDE.
function reabrirPorAbrangencia(competencias, abrangencia, justificativa) {
  if (!justificativa || !String(justificativa).trim()) throw new Error("Informe a justificativa da reabertura.");
  let reabertas = 0;
  let ignoradas = 0;
  const resultado = competencias.map((c) => {
    if (c.abrangencia !== abrangencia) return c;
    if (c.situacao === "aberta") { ignoradas++; return c; }
    reabertas++;
    return { ...c, situacao: "aberta" };
  });
  return {
    competencias: resultado,
    reabertas,
    ignoradas,
    mensagem: `${reabertas} reaberta(s), ${ignoradas} ignorada(s)`,
  };
}

module.exports = { reabrirPorAbrangencia };
