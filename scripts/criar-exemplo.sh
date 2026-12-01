#!/usr/bin/env bash
# Cria os exemplos do roteiro de teste:
#   1) Épico-demanda "Nova Reabertura em Lote" (caminho completo, com origem e caracterização)
#   2) IB direto "Corrigir mensagem de competência inexistente" (caminho curto, sem Épico)
# Uso:  ./scripts/criar-exemplo.sh <organizacao> <repositorio>
set -euo pipefail
ORG="${1:?organização}"; REPO="${2:?repositório}"

criar() { # título, corpo, tipo, rótulos(csv)
  local args=(-X POST "repos/$ORG/$REPO/issues" -f title="$1" -f body="$2")
  IFS=, read -ra RS <<< "$4"; for r in "${RS[@]}"; do args+=(-f "labels[]=$r"); done
  gh api "${args[@]}" -f type="$3" --jq .number 2>/dev/null || gh api "${args[@]}" --jq .number
}

read -r -d '' EPICO <<'MD' || true
### Objetivo

Permitir ao gestor reabrir, de uma só vez, as competências fechadas de uma abrangência e acompanhar o processamento.
Hoje a reabertura é feita unidade por unidade no legado.

### Produto

seamp

### Origem

Demanda (Clarity)

### Identificador na origem

DEM-2026-0412

### O que é a solução?

Transacional

### O que será feito?

Modernização

### Em que fase está o produto?

Legado

### Compromisso ou prazo (se houver)

_No response_
MD

read -r -d '' IB <<'MD' || true
### Resultado verificável

Ao consultar uma competência que não existe, o usuário vê "Competência não encontrada" em vez de erro 500.

### Medição — unidade

SPF (Story Points, padrão SISP 3.0)

### Medição — valor

3

### Medição — outra unidade

_No response_

### Produto

seamp

### Épico (nº, opcional)

_No response_

### Origem

Chamado (ServiceNow)

### Identificador na origem

INC-2026-88231

### O que é a solução?

Transacional

### O que será feito?

Correção

### Em que fase está o produto?

Em evolução

### Especificação

_No response_
MD

E=$(criar "[Épico] Nova Reabertura em Lote (SEAMP)" "$EPICO" "Épico" "status:novo")
echo "Épico-demanda (caminho completo): https://github.com/$ORG/$REPO/issues/$E"
I=$(criar "Corrigir mensagem de competência inexistente" "$IB" "Comportamento" "status:novo,item:comportamento")
echo "IB direto (caminho curto):        https://github.com/$ORG/$REPO/issues/$I"
echo "Aguarde ~30 s: a automação comenta a caracterização proposta e aplica os rótulos nos dois."
