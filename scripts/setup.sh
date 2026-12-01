#!/usr/bin/env bash
# Configura a POC do novo fluxo numa organização GitHub de TESTE.
# Uso:  ./scripts/setup.sh <organizacao> <repositorio>
# Requer: gh CLI autenticado como owner da organização (gh auth login; no GHES: gh auth login --hostname <seu-ghes>)
# Escopos do token: repo, admin:org, project, workflow
set -euo pipefail

ORG="${1:?informe a organização}"
REPO="${2:?informe o repositório}"
FULL="$ORG/$REPO"
ok()   { printf '  ✅ %s\n' "$*"; }
aviso(){ printf '  ⚠️  %s\n' "$*"; }

echo "1/6 Rótulos"
rotulo() { gh label create "$1" --repo "$FULL" --color "$2" --description "$3" --force >/dev/null && ok "$1"; }
rotulo "status:novo"               0786E3 "Status: Novo"
rotulo "status:em-analise"         0786E3 "Status: Em Análise (cria a pasta de especificação)"
rotulo "status:preparado"          0786E3 "Status: Preparado (gate confere)"
rotulo "status:em-desenvolvimento" 0786E3 "Status: Em Desenvolvimento"
rotulo "status:em-validacao"       0786E3 "Status: Em Validação"
rotulo "status:pronto"             0786E3 "Status: Pronto (só pessoa; gate confere)"
rotulo "status:suspenso"           8C9BAB "Status: Suspenso"
rotulo "status:cancelado"          8C9BAB "Status: Cancelado"
rotulo "decisao:admitido"          E8890C "Decisão humana: admissão (no IB direto ou no Épico)"
rotulo "decisao:prototipo-validado" E8890C "Decisão humana: protótipo validado com o cliente"
rotulo "decisao:solucao-aprovada"  E8890C "Decisão humana: Visão da Solução aprovada"
rotulo "decisao:plano-aprovado"    E8890C "Decisão humana: plano aprovado"
rotulo "decisao:produto-apto"      E8890C "Decisão humana: produto apto para IA"
rotulo "decisao:aceito"            E8890C "Decisão humana: aceite do item"
rotulo "decisao:homologado"         E8890C "Decisão humana: homologação pelo cliente"
rotulo "decisao:homologacao-reprovada" E8890C "Decisão humana: homologação reprovada"
rotulo "decisao:implantado"         E8890C "Decisão humana: implantado em produção (Especialista ou CAB)"
rotulo "decisao:revertido"          E8890C "Decisão humana: liberação revertida"
rotulo "bloqueado"                  B60205 "Item bloqueado — use /bloquear <motivo> [#issue]"
rotulo "caminho:completo"          0059A8 "Caminho completo"
rotulo "caminho:curto"             0059A8 "Caminho curto"
rotulo "caminho:esteira"           0059A8 "Esteira contínua"
rotulo "preparar-produto"          FEBE10 "Produto precisa de preparação antes de desenvolver"
for t in comportamento capacidade investigacao analise experimento; do rotulo "item:$t" 6EAE2A "Tipo de Item de Backlog"; done
rotulo "tarefa"                   FEBE10 "Tarefa humana (sub-issue de um item)"
rotulo "apos-pronto"              FEBE10 "Tarefa que acontece depois do Pronto (ex.: homologação)"
rotulo "pr:especificacao"          C9D3DD "PR só de especificação"
rotulo "pr:codigo"                 C9D3DD "PR de código"

echo "2/6 Tipos de issue (nível da organização)"
tipo() {
  if gh api -X POST "orgs/$ORG/issue-types" -f name="$1" -f description="$2" -f color="$3" -F is_enabled=true >/dev/null 2>&1; then ok "$1"
  else aviso "$1: não criado (já existe ou a API não está disponível nesta versão). Crie em Organization settings → Planning → Issue types."; fi
}
tipo "Épico"         "Projeto, iniciativa ou demanda grande; agrupa IBs" red
tipo "Comportamento" "Algo que o usuário ou outro sistema percebe"   blue
tipo "Capacidade"    "Condição técnica que habilita os próximos itens" green
tipo "Investigação"  "Pergunta técnica com prazo fechado"            yellow
tipo "Análise"       "Entendimento que orienta decisões"             purple
tipo "Experimento"   "Teste de hipótese com métrica"                 pink
tipo "Tarefa"        "Trabalho humano com horas dentro de um item"  orange

echo "3/6 Permissões do Actions no repositório"
if gh api -X PUT "repos/$FULL/actions/permissions/workflow" -f default_workflow_permissions=write -F can_approve_pull_request_reviews=true >/dev/null 2>&1; then
  ok "Actions pode criar PRs (necessário para abrir o PR de especificação)"
else aviso "Ative manualmente: Settings → Actions → General → Allow GitHub Actions to create and approve pull requests"; fi

echo "4/6 Regra de proteção da main (PR + 1 aprovação + CODEOWNERS + testes)"
cat > /tmp/ruleset.json <<JSON
{
  "name": "main protegida (novo fluxo)",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": 1,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": true,
        "require_last_push_approval": true,
        "required_review_thread_resolution": true } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [ { "context": "testes" }, { "context": "conferir" } ] } }
  ]
}
JSON
if gh api -X POST "repos/$FULL/rulesets" --input /tmp/ruleset.json >/dev/null 2>&1; then ok "ruleset criado"
else aviso "Ruleset não criado (já existe ou plano sem suporte). Configure em Settings → Rules."; fi

echo "5/6 Project com Status do novo fluxo"
NUM=$(gh project create --owner "$ORG" --title "Novo fluxo PD — POC" --format json --jq .number)
ok "Project nº $NUM"
gh project link "$NUM" --owner "$ORG" --repo "$FULL" >/dev/null 2>&1 && ok "ligado ao repositório" || aviso "ligue o project ao repositório manualmente"
PID=$(gh project view "$NUM" --owner "$ORG" --format json --jq .id)
FID=$(gh project field-list "$NUM" --owner "$ORG" --format json --jq '.fields[] | select(.name=="Status") | .id')
gh api graphql -f query='
mutation($f:ID!){ updateProjectV2Field(input:{fieldId:$f, singleSelectOptions:[
 {name:"Novo",color:GRAY,description:""},
 {name:"Em Análise",color:BLUE,description:"especificando"},
 {name:"Preparado",color:BLUE,description:"pode entrar na construção"},
 {name:"Em Desenvolvimento",color:GREEN,description:"teste antes, construir, revisar"},
 {name:"Em Validação",color:YELLOW,description:"aceite e homologação"},
 {name:"Pronto",color:ORANGE,description:"só pessoa"},
 {name:"Suspenso",color:GRAY,description:""},
 {name:"Cancelado",color:RED,description:""}]}){ projectV2Field{ ... on ProjectV2SingleSelectField { name } } } }' \
 -f f="$FID" >/dev/null 2>&1 && ok "opções de Status ajustadas" || aviso "ajuste as opções do campo Status manualmente (Novo, Em Análise, Preparado, Em Desenvolvimento, Em Validação, Pronto, Suspenso, Cancelado)"
gh project field-create "$NUM" --owner "$ORG" --name "Caminho" --data-type SINGLE_SELECT --single-select-options "Completo,Curto,Esteira" >/dev/null && ok "campo Caminho"
gh project field-create "$NUM" --owner "$ORG" --name "Horas (tarefas humanas)" --data-type NUMBER >/dev/null && ok "campo Horas"
gh project field-create "$NUM" --owner "$ORG" --name "Liberado em" --data-type TEXT >/dev/null && ok "campo Liberado em"
campo_lista() { gh project field-create "$NUM" --owner "$ORG" --name "$1" --data-type SINGLE_SELECT --single-select-options "$2" >/dev/null && ok "campo $1"; }
campo_num()   { gh project field-create "$NUM" --owner "$ORG" --name "$1" --data-type NUMBER >/dev/null && ok "campo $1"; }
# Priorização
campo_lista "Prioridade"         "Crítica,Alta,Média,Baixa"
campo_num   "Valor de negócio"
# Medição (tamanho) — obrigatória para o planejamento: HH, SPF (Story Points, padrão SISP 3.0), PH (Pontos de História) ou Outra
campo_lista "Medição (unidade)"  "HH,SPF,PH,Outra"
campo_num   "Medição (valor)"
gh project field-create "$NUM" --owner "$ORG" --name "Medição (outra unidade)" --data-type TEXT >/dev/null && ok "campo Medição (outra unidade)"
# Acompanhamento independente do workflow
campo_lista "Homologação"        "Não se aplica,Aguardando,Em homologação,Homologada,Reprovada"
campo_lista "Liberação"          "Aguardando,Liberado em versão,Implantado,Revertido"
# Bloqueio
gh project field-create "$NUM" --owner "$ORG" --name "Bloqueio" --data-type TEXT >/dev/null && ok "campo Bloqueio"
# Iteração: campo com iterações de 2 semanas a partir da próxima segunda-feira
INICIO=$(date -d "next monday" +%F 2>/dev/null || date -v+mon +%F)
if gh api graphql -f query='
mutation($p:ID!,$d:Date!){ createProjectV2Field(input:{projectId:$p, dataType:ITERATION, name:"Iteração",
  iterationConfiguration:{startDate:$d, duration:14, iterations:[
    {title:"Iteração 1",startDate:$d,duration:14}]}}){ projectV2Field{ ... on ProjectV2IterationField { id } } } }' \
  -f p="$PID" -f d="$INICIO" >/dev/null 2>&1; then
  ok "campo Iteração (2 semanas, começando $INICIO) — adicione mais iterações em Settings do Project"
else
  aviso "Crie o campo de Iteração pela interface: Project → + → New field → Iteration, nome EXATO \"Iteração\", duração 2 semanas."
fi

echo "6/6 Variáveis para a automação"
gh variable set PROJECT_OWNER  --repo "$FULL" --body "$ORG" >/dev/null && ok "PROJECT_OWNER"
gh variable set PROJECT_NUMBER --repo "$FULL" --body "$NUM" >/dev/null && ok "PROJECT_NUMBER"
aviso "Para sincronizar o Status do Project, crie um token (fine-grained, Projects: read/write) e rode:"
echo  "     gh secret set PROJECT_TOKEN --repo $FULL"
aviso "Opcional: limite quem pode aplicar decisões humanas:"
echo  "     gh variable set RESPONSAVEIS --repo $FULL --body 'login1,login2'"
echo
echo "Pronto. Próximo passo: ./scripts/criar-exemplo.sh $ORG $REPO"
