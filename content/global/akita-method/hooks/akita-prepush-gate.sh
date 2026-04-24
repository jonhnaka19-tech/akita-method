#!/usr/bin/env bash
# akita-prepush-gate.sh
# Hook: PreToolUse(Bash) on `git push`
# Princípio: T7 nível 2 (CI configurado, branch protection)
# Comportamento: WARN se CI ausente, BLOCK push em main/master sem PR

set -euo pipefail

LOG_DIR="${HOME}/.claude/akita-method/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/prepush-$(date +%Y%m%d).log"

SKIP_REASON="${AKITA_SKIP_PREPUSH:-}"
if [[ -n "${SKIP_REASON}" ]]; then
  echo "⚠️  Akita prepush skipped: ${SKIP_REASON}" | tee -a "${LOG_FILE}"
  echo "{\"decision\":\"continue\",\"reason\":\"akita_skip:${SKIP_REASON}\"}"
  exit 0
fi

EVENT_DATA=$(cat)

# Verificar branch atual
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")

# Verificar se CI está configurado
CI_CONFIGURED=false
if [[ -d ".github/workflows" ]] && [[ -n "$(ls -A .github/workflows/*.yml 2>/dev/null)" ]]; then
  CI_CONFIGURED=true
elif [[ -f ".gitlab-ci.yml" ]]; then
  CI_CONFIGURED=true
elif [[ -f ".circleci/config.yml" ]]; then
  CI_CONFIGURED=true
elif [[ -f "Jenkinsfile" ]]; then
  CI_CONFIGURED=true
fi

if [[ "${CI_CONFIGURED}" == "false" ]]; then
  echo "" | tee -a "${LOG_FILE}"
  echo "⚠️  Akita T7 WARN: CI workflow não detectado." | tee -a "${LOG_FILE}"
  echo "" | tee -a "${LOG_FILE}"
  echo "Princípio T7 nível 2 exige CI rodando suíte completa em PRs."
  echo "Sem CI, há risco real de quebra entrar em main."
  echo ""
  echo "📋 Sugestão: rode /akita:setup-suite para configurar CI."
  echo ""
fi

# BLOCK push direto em main/master (sem PR)
if [[ "${CURRENT_BRANCH}" == "main" || "${CURRENT_BRANCH}" == "master" ]]; then
  echo "" | tee -a "${LOG_FILE}"
  echo "❌ Akita T7 BLOCK: push direto em ${CURRENT_BRANCH}." | tee -a "${LOG_FILE}"
  echo "" | tee -a "${LOG_FILE}"
  echo "Princípio: mudanças em ${CURRENT_BRANCH} DEVEM passar por PR (com CI + cross-review)."
  echo ""
  echo "Opções:"
  echo "  1. Criar branch + PR (recomendado):"
  echo "     git checkout -b <feature-branch>"
  echo "     git push -u origin <feature-branch>"
  echo "     gh pr create"
  echo ""
  echo "  2. Override (NÃO recomendado): export AKITA_SKIP_PREPUSH='razão'"
  echo ""
  echo "Ver: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md (Parte 2, T7)"

  echo "{\"decision\":\"block\",\"reason\":\"T7: direct push to ${CURRENT_BRANCH}\"}"
  exit 1
fi

# Verificar se branch tem upstream e está atualizada
if git rev-parse --abbrev-ref @{upstream} >/dev/null 2>&1; then
  BEHIND=$(git rev-list --count HEAD..@{upstream} 2>/dev/null || echo "0")
  if [[ "${BEHIND}" -gt 0 ]]; then
    echo "⚠️  Branch atrás do upstream em ${BEHIND} commits." | tee -a "${LOG_FILE}"
    echo "📋 Sugestão: git pull --rebase antes de push."
  fi
fi

echo "✅ Akita prepush gate passed." | tee -a "${LOG_FILE}"
echo "{\"decision\":\"continue\",\"reason\":\"T7_checks_passed\"}"
exit 0
