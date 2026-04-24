#!/usr/bin/env bash
# akita-precommit-gate.sh
# Hook: PreToolUse(Bash) on `git commit`
# Princípios: T1 (suíte completa), T2 (test exists for changes)
# Comportamento: BLOCK commit se suíte vermelha OU se há código modificado sem teste correspondente

set -euo pipefail

# Configuração
LOG_DIR="${HOME}/.claude/akita-method/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/precommit-$(date +%Y%m%d).log"

# Override / skip mechanism
SKIP_REASON="${AKITA_SKIP_PRECOMMIT:-}"
if [[ -n "${SKIP_REASON}" ]]; then
  echo "⚠️  Akita precommit skipped: ${SKIP_REASON}" | tee -a "${LOG_FILE}"
  echo "⚠️  Logged to ${LOG_FILE}"
  echo "{\"decision\":\"continue\",\"reason\":\"akita_skip:${SKIP_REASON}\"}"
  exit 0
fi

# Read event data from stdin (JSON do Claude Code)
EVENT_DATA=$(cat)

# Detectar runner do projeto
detect_runner() {
  if [[ -f "package.json" ]]; then
    if grep -q '"test"' package.json; then echo "npm test"; return; fi
  fi
  if [[ -f "pyproject.toml" ]] || [[ -f "pytest.ini" ]] || [[ -f "setup.py" ]]; then
    if command -v pytest >/dev/null; then echo "pytest"; return; fi
  fi
  if [[ -f "Gemfile" ]]; then
    if [[ -f ".rspec" ]]; then echo "bundle exec rspec"; return; fi
    if [[ -d "test" ]]; then echo "rake test"; return; fi
  fi
  if [[ -f "go.mod" ]]; then
    echo "go test ./..."; return
  fi
  if [[ -f "Cargo.toml" ]]; then
    echo "cargo test"; return
  fi
  if [[ -f "build.gradle" ]] || [[ -f "build.gradle.kts" ]]; then
    echo "./gradlew test"; return
  fi
  echo ""  # não detectado
}

RUNNER=$(detect_runner)

# Se não detectou runner, alertar mas não bloquear (T7 setup pendente)
if [[ -z "${RUNNER}" ]]; then
  echo "⚠️  Akita T1: runner de testes não detectado neste projeto." | tee -a "${LOG_FILE}"
  echo "⚠️  Sugestão: rode /akita:setup-suite para configurar T7"
  echo "⚠️  Commit liberado (mas sem garantia de regressão)"
  echo "{\"decision\":\"continue\",\"reason\":\"no_test_runner_detected\"}"
  exit 0
fi

# T1: Rodar suíte completa
echo "🧪 Akita T1: rodando suíte completa (${RUNNER})..." | tee -a "${LOG_FILE}"

if ! ${RUNNER} > /tmp/akita-precommit-output.log 2>&1; then
  echo "" | tee -a "${LOG_FILE}"
  echo "❌ Akita T1 BLOCK: suíte de testes vermelha." | tee -a "${LOG_FILE}"
  echo "" | tee -a "${LOG_FILE}"
  echo "Falhas:" | tee -a "${LOG_FILE}"
  tail -50 /tmp/akita-precommit-output.log | tee -a "${LOG_FILE}"
  echo "" | tee -a "${LOG_FILE}"
  echo "🚫 Commit bloqueado." | tee -a "${LOG_FILE}"
  echo "" | tee -a "${LOG_FILE}"
  echo "Opções:"
  echo "  1. Corrigir os testes (recomendado)"
  echo "  2. Override (NÃO recomendado): export AKITA_SKIP_PRECOMMIT='razão'"
  echo ""
  echo "Princípio: T1 — Suíte completa antes de declarar terminado."
  echo "Ver: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md (Parte 2, T1)"

  # Bloquear via JSON response
  echo "{\"decision\":\"block\",\"reason\":\"T1: test suite red\"}"
  exit 1
fi

echo "✅ Akita T1: suíte verde." | tee -a "${LOG_FILE}"

# T2: Verificar que mudanças em src/ têm teste correspondente
# (Best-effort — não bloqueia, apenas avisa)
STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null || true)

if [[ -n "${STAGED_FILES}" ]]; then
  MISSING_TESTS=()
  while IFS= read -r file; do
    # Heurística: arquivo em src/ ou lib/ que não é teste
    if echo "${file}" | grep -qE '^(src|lib|app|internal)/' && ! echo "${file}" | grep -qE '(test|spec|__tests__)'; then
      # Procurar teste correspondente
      basename=$(basename "${file}")
      stem="${basename%.*}"
      if ! find . -type f \( -name "${stem}.test.*" -o -name "${stem}_test.*" -o -name "test_${stem}.*" -o -name "${stem}.spec.*" \) | grep -q .; then
        MISSING_TESTS+=("${file}")
      fi
    fi
  done <<< "${STAGED_FILES}"

  if [[ ${#MISSING_TESTS[@]} -gt 0 ]]; then
    echo "" | tee -a "${LOG_FILE}"
    echo "⚠️  Akita T2 WARN: arquivos modificados sem teste correspondente:" | tee -a "${LOG_FILE}"
    for f in "${MISSING_TESTS[@]}"; do
      echo "    - ${f}" | tee -a "${LOG_FILE}"
    done
    echo "" | tee -a "${LOG_FILE}"
    echo "📋 Princípio T2: feature + teste como unidade atômica."
    echo "📋 Considere adicionar testes ANTES de commit."
    echo ""
    # NÃO bloquear — apenas alertar (T2 é warn, T1 é block)
  fi
fi

echo "✅ Akita precommit gate passed." | tee -a "${LOG_FILE}"
echo "{\"decision\":\"continue\",\"reason\":\"T1_passed\"}"
exit 0
