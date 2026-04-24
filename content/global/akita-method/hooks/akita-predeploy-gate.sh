#!/usr/bin/env bash
# akita-predeploy-gate.sh
# Hook: PreToolUse(Bash) on deploy commands
# Princípios: T7 nível 3 (suite 100% verde), S5 (camadas de defesa)
# Comportamento: BLOCK deploy se suite vermelha, alerta se SEC debt ALTA pendente

set -euo pipefail

LOG_DIR="${HOME}/.claude/akita-method/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/predeploy-$(date +%Y%m%d).log"

SKIP_REASON="${AKITA_SKIP_PREDEPLOY:-}"
if [[ -n "${SKIP_REASON}" ]]; then
  echo "⚠️  Akita predeploy skipped: ${SKIP_REASON}" | tee -a "${LOG_FILE}"
  echo "{\"decision\":\"continue\",\"reason\":\"akita_skip:${SKIP_REASON}\"}"
  exit 0
fi

EVENT_DATA=$(cat)

# Detectar comando de deploy
COMMAND=$(echo "${EVENT_DATA}" | grep -oE '"command":"[^"]+"' | sed 's/"command":"//' | sed 's/"$//' || echo "")
echo "🚀 Deploy detectado: ${COMMAND}" | tee -a "${LOG_FILE}"

# Verificar T7 nível 3: suíte verde
detect_runner() {
  if [[ -f "package.json" ]] && grep -q '"test"' package.json; then echo "npm test"; return; fi
  if [[ -f "pyproject.toml" ]] || [[ -f "pytest.ini" ]]; then
    command -v pytest >/dev/null && echo "pytest" && return
  fi
  if [[ -f "Gemfile" ]] && [[ -f ".rspec" ]]; then echo "bundle exec rspec"; return; fi
  if [[ -f "go.mod" ]]; then echo "go test ./..."; return; fi
  if [[ -f "Cargo.toml" ]]; then echo "cargo test"; return; fi
  echo ""
}

RUNNER=$(detect_runner)

if [[ -n "${RUNNER}" ]]; then
  echo "🧪 Akita T7 nível 3: rodando suíte completa antes de deploy..." | tee -a "${LOG_FILE}"

  if ! ${RUNNER} > /tmp/akita-predeploy-output.log 2>&1; then
    echo "" | tee -a "${LOG_FILE}"
    echo "❌ Akita T7 BLOCK: suíte vermelha — deploy bloqueado." | tee -a "${LOG_FILE}"
    echo "" | tee -a "${LOG_FILE}"
    tail -30 /tmp/akita-predeploy-output.log | tee -a "${LOG_FILE}"
    echo "" | tee -a "${LOG_FILE}"
    echo "🚫 NUNCA fazer deploy com suíte vermelha." | tee -a "${LOG_FILE}"
    echo ""
    echo "Opções:"
    echo "  1. Corrigir testes (obrigatório)"
    echo "  2. Override (somente em emergência documentada): export AKITA_SKIP_PREDEPLOY='incident-id:razão'"
    echo ""
    echo "Princípio: T7 nível 3 — pipeline NÃO sobe sem suíte 100% verde."

    echo "{\"decision\":\"block\",\"reason\":\"T7_L3: test suite red\"}"
    exit 1
  fi

  echo "✅ Akita T7: suíte verde — deploy autorizado." | tee -a "${LOG_FILE}"
fi

# Verificar SEC debt ALTA pendente
DEBT_LEDGER="./.claude/akita/debt-ledger.md"
if [[ -f "${DEBT_LEDGER}" ]]; then
  SEC_HIGH=$(grep -c "^- \[ \] \[SEC-.*ALTA" "${DEBT_LEDGER}" 2>/dev/null || echo "0")
  if [[ "${SEC_HIGH}" -gt 0 ]]; then
    echo "" | tee -a "${LOG_FILE}"
    echo "🔴 ALERTA: ${SEC_HIGH} item(s) de débito de segurança ALTA pendente(s)." | tee -a "${LOG_FILE}"
    echo "" | tee -a "${LOG_FILE}"
    grep "^- \[ \] \[SEC-.*ALTA" "${DEBT_LEDGER}" | head -5 | tee -a "${LOG_FILE}"
    echo "" | tee -a "${LOG_FILE}"
    echo "⚠️  Recomendação forte: NÃO fazer deploy com SEC ALTA pendente."
    echo "   Princípio S5: camadas de defesa documentadas."
    echo ""
    echo "Continuar mesmo assim? Hook avisou. Decisão é sua."
    # Não bloqueia — mas avisou
  fi
fi

# Verificar se há Cross-review recente (SU1)
CROSS_REVIEW_DIR="./.claude/akita/audits/cross-reviews"
if [[ -d "${CROSS_REVIEW_DIR}" ]]; then
  LATEST_REVIEW=$(find "${CROSS_REVIEW_DIR}" -type f -name "*.md" -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2)
  if [[ -n "${LATEST_REVIEW}" ]]; then
    AGE_DAYS=$(( ($(date +%s) - $(stat -c %Y "${LATEST_REVIEW}")) / 86400 ))
    if [[ "${AGE_DAYS}" -gt 30 ]]; then
      echo "⚠️  Última cross-review há ${AGE_DAYS} dias." | tee -a "${LOG_FILE}"
      echo "📋 Sugestão: /akita:cross-review --branch main antes de deploys críticos."
    fi
  else
    echo "⚠️  Nenhuma cross-review registrada." | tee -a "${LOG_FILE}"
    echo "📋 Sugestão: /akita:cross-review antes de deploy."
  fi
fi

echo "✅ Akita predeploy gate passed." | tee -a "${LOG_FILE}"
echo "{\"decision\":\"continue\",\"reason\":\"T7_L3_passed\"}"
exit 0
