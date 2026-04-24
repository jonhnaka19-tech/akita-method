#!/usr/bin/env bash
# akita-predeploy-checklist.sh
# Hook: UserPromptSubmit on keywords (deploy|sobe pra prod|publica|release)
# Princípios: T7, S5
# Comportamento: Apresenta checklist obrigatório antes de iniciar deploy

set -euo pipefail

LOG_DIR="${HOME}/.claude/akita-method/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/predeploy-checklist-$(date +%Y%m%d).log"

EVENT_DATA=$(cat)

USER_PROMPT=$(echo "${EVENT_DATA}" | grep -oE '"prompt":"[^"]+"' | sed 's/"prompt":"//' | sed 's/"$//' || echo "")

# Detectar keywords de deploy
KEYWORDS_DEPLOY="(deploy|sobe pra prod|sobe para prod|publica|publicar|release|lançar pra prod|push.*prod|kubectl apply|terraform apply)"

if ! echo "${USER_PROMPT}" | grep -qiE "${KEYWORDS_DEPLOY}"; then
  echo "{\"decision\":\"continue\"}"
  exit 0
fi

echo "Deploy intent detected" >> "${LOG_FILE}"

# Construir checklist contextual
CHECKLIST=$(cat <<'EOF'

═══════════════════════════════════════════════════════
🚀 AKITA — PRE-DEPLOY CHECKLIST (lembrete automático)
═══════════════════════════════════════════════════════

ANTES de iniciar deploy, confirme:

🔴 CRÍTICOS (T7, S5)
  [ ] Suíte de testes 100% verde (T1)
       → Rode: /akita:check
  [ ] CI passou em todos os checks
       → Verifique: gh pr checks (se PR) ou GH Actions tab
  [ ] SEC debt ALTA pendente: ZERO
       → Verifique: cat ./.claude/akita/debt-ledger.md | grep "SEC.*ALTA"
  [ ] Cross-review feita nos últimos 7 dias (SU1)
       → Se não: /akita:cross-review --branch <atual>

🟡 IMPORTANTES (E2, S4)
  [ ] Migration de DB testada com volume realista (E2)
       → Rollback testado?
  [ ] data-inventory.md atualizado se PII novo (S4)
  [ ] Logs sem PII verificado
  [ ] Variáveis de ambiente confirmadas em prod (não localhost!)
  [ ] Rate limits configurados em endpoints novos (S3)

🟢 BOAS PRÁTICAS
  [ ] Smoke tests pós-deploy preparados
  [ ] Plano de rollback documentado
  [ ] Comunicação a stakeholders se feature visível
  [ ] Window de baixo tráfego (se possível)
  [ ] Monitoring/alertas funcionais

═══════════════════════════════════════════════════════

⚠️  Hook NÃO bloqueia, mas RECOMENDA fortemente que você
    confirme cada item ANTES de prosseguir.

⚠️  Se algo está vermelho, considere postergar e corrigir.
    Deploy quebrado custa muito mais que adiar um dia.

Ver: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md
     (Parte 2, T7 + S5)
═══════════════════════════════════════════════════════
EOF
)

cat <<EOF
{
  "decision": "continue",
  "additionalContext": "${CHECKLIST}"
}
EOF

exit 0
