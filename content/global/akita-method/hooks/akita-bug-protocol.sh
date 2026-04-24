#!/usr/bin/env bash
# akita-bug-protocol.sh
# Hook: UserPromptSubmit on keywords (fix|conserta|bug|erro em produção)
# Princípio: T3 (regression test referenciando incidente)
# Comportamento: Injeta lembrete obrigatório no contexto

set -euo pipefail

LOG_DIR="${HOME}/.claude/akita-method/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/bug-protocol-$(date +%Y%m%d).log"

EVENT_DATA=$(cat)

# Extrair prompt do usuário
USER_PROMPT=$(echo "${EVENT_DATA}" | grep -oE '"prompt":"[^"]+"' | sed 's/"prompt":"//' | sed 's/"$//' || echo "")

# Detectar keywords de bug fix
KEYWORDS_BUG="(fix|conserta|consertar|bug|erro em produção|bugfix|hotfix|patch|incidente|incident|broken|quebrou|não está funcionando)"

if ! echo "${USER_PROMPT}" | grep -qiE "${KEYWORDS_BUG}"; then
  # Não é bug fix — passar adiante
  echo "{\"decision\":\"continue\"}"
  exit 0
fi

echo "Bug fix detected: $(echo "${USER_PROMPT}" | head -c 100)..." >> "${LOG_FILE}"

# Detectar débito de cortar escopo
KEYWORDS_DEBT="(vou cortar|deixar pra depois|MVP first|simplificar agora|TODO depois)"
HAS_DEBT_INTENT=false
if echo "${USER_PROMPT}" | grep -qiE "${KEYWORDS_DEBT}"; then
  HAS_DEBT_INTENT=true
fi

# Construir lembrete a ser injetado no contexto
REMINDER=$(cat <<'EOF'

═══════════════════════════════════════════════════════
🔔 AKITA T3 — BUG FIX PROTOCOL (lembrete automático)
═══════════════════════════════════════════════════════

Você está prestes a fazer bug fix. Princípio T3 EXIGE:

  1. IDENTIFIQUE o incidente (ticket, issue, log, descrição)
  2. ANTES do fix: criar teste que REPRODUZ o bug
  3. Nome do teste: regression_<incident-id>_<short-desc>
  4. Comentário no teste cita o incidente literalmente
  5. Verificar que teste FALHA (reproduz)
  6. Implementar o fix
  7. Verificar que teste PASSA
  8. Commit conjunto: teste de regressão + fix

ANTI-PATTERN BLOQUEADO:
  ❌ Conserta sem teste de regressão
  ❌ Comentário só no source, não no teste
  ❌ "Já testei manualmente, está OK"

Ver: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md (Parte 2, T3)
═══════════════════════════════════════════════════════
EOF
)

if [[ "${HAS_DEBT_INTENT}" == "true" ]]; then
  REMINDER="${REMINDER}

═══════════════════════════════════════════════════════
🔔 AKITA D1 — TECH DEBT REGISTRATION (adicional)
═══════════════════════════════════════════════════════

Detectei intenção de cortar escopo / deixar para depois.

Princípio D1 EXIGE: registre no debt-ledger.md ANTES de cortar.

  → ./.claude/akita/debt-ledger.md
  → Categoria: TEST | SEC | PERF
  → Criticidade: ALTA | MÉDIA | BAIXA
  → Plano de pagamento (sprint X / quando)

Débito invisível = débito que nunca paga.
═══════════════════════════════════════════════════════
"
fi

# Output JSON com modificação do contexto
# Claude Code suporta injeção de mensagem adicional via additionalContext
cat <<EOF
{
  "decision": "continue",
  "additionalContext": "${REMINDER}"
}
EOF

exit 0
