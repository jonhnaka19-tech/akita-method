#!/usr/bin/env bash
# akita-doctor-quick.sh
# Hook: SessionStart (toda nova sessão Claude Code)
# Princípios: T6, T7, SU6
# Comportamento: Verificação rápida de setup; sugere ação se faltam pré-requisitos críticos

set -euo pipefail

LOG_DIR="${HOME}/.claude/akita-method/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/doctor-quick-$(date +%Y%m%d).log"

EVENT_DATA=$(cat 2>/dev/null || echo "{}")

# Variáveis para coletar issues
ISSUES=()
SUGGESTIONS=()

# Detectar se estamos em projeto Git (caso contrário não aplicar checks per-project)
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "{\"decision\":\"continue\"}"
  exit 0
fi

# Check 1: Akita Method instalado?
if [[ ! -f "${HOME}/.claude/akita-method/VERSION" ]]; then
  ISSUES+=("Akita Method não detectado em ~/.claude/")
  SUGGESTIONS+=("rode o installer: bash <repo>/install/install.sh")
  # Se nem instalado, não tem sentido continuar
  cat <<EOF
{"decision":"continue","additionalContext":"⚠️  Akita Method não instalado em ~/.claude/. Os princípios não estarão ativos."}
EOF
  exit 0
fi

# Check 2: Rules carregadas?
RULES_DIR="${HOME}/.claude/rules"
EXPECTED_RULES=("akita-core-tdd.md" "akita-core-security.md" "akita-core-scalability.md" "akita-core-debt.md" "akita-support-operations.md" "akita-philosophy.md")
MISSING_RULES=()
for rule in "${EXPECTED_RULES[@]}"; do
  if [[ ! -f "${RULES_DIR}/${rule}" ]]; then
    MISSING_RULES+=("${rule}")
  fi
done

if [[ ${#MISSING_RULES[@]} -gt 0 ]]; then
  ISSUES+=("${#MISSING_RULES[@]} rules ausentes")
  SUGGESTIONS+=("/akita:doctor --fix")
fi

# Check 3: T7 Suite configurada neste projeto?
HAS_TEST_DIR=false
for dir in "tests" "test" "__tests__" "spec"; do
  if [[ -d "${dir}" ]]; then HAS_TEST_DIR=true; break; fi
done

# Também aceitar testes co-localizados (Go, JS com *.test.*)
if [[ "${HAS_TEST_DIR}" == "false" ]]; then
  if find . -maxdepth 5 -type f \( -name "*_test.go" -o -name "*.test.ts" -o -name "*.test.js" -o -name "*.spec.ts" -o -name "*.spec.js" \) -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null | head -1 | grep -q .; then
    HAS_TEST_DIR=true
  fi
fi

if [[ "${HAS_TEST_DIR}" == "false" ]]; then
  ISSUES+=("T7: estrutura de testes não detectada")
  SUGGESTIONS+=("/akita:setup-suite")
fi

# Check 4: T6 Audit feito? (só relevante se T7 ausente OU projeto tem código)
HAS_AUDIT=false
if [[ -f "./.claude/akita/audits/COMPONENT_MAP.md" ]]; then
  HAS_AUDIT=true
fi

# Sugerir audit se: não tem T7 setup E tem código de produção
if [[ "${HAS_TEST_DIR}" == "false" ]]; then
  HAS_PROD_CODE=false
  for dir in "src" "lib" "app" "internal"; do
    if [[ -d "${dir}" ]] && [[ -n "$(find "${dir}" -maxdepth 3 -type f -name '*.*' 2>/dev/null | head -1)" ]]; then
      HAS_PROD_CODE=true
      break
    fi
  done

  if [[ "${HAS_PROD_CODE}" == "true" ]] && [[ "${HAS_AUDIT}" == "false" ]]; then
    ISSUES+=("T6: brownfield sem audit (código existe, sem testes nem audit)")
    SUGGESTIONS+=("/akita:audit")
  fi
fi

# Check 5: CLAUDE.md existe? (SU6)
if [[ ! -f "CLAUDE.md" ]] && [[ ! -f ".claude/CLAUDE.md" ]]; then
  ISSUES+=("SU6: CLAUDE.md ausente neste projeto")
  SUGGESTIONS+=("criar CLAUDE.md com: stack, comandos, convenções, anti-patterns")
fi

# Check 6: SEC debt ALTA pendente?
if [[ -f "./.claude/akita/debt-ledger.md" ]]; then
  SEC_HIGH=$(grep -c "^- \[ \] \[SEC-.*ALTA" "./.claude/akita/debt-ledger.md" 2>/dev/null || echo "0")
  if [[ "${SEC_HIGH}" -gt 0 ]]; then
    ISSUES+=("🔴 ${SEC_HIGH} item(s) SEC ALTA pendente(s)")
    SUGGESTIONS+=("priorizar fix de SEC antes de novas features")
  fi
fi

# Se não há issues, sair silenciosamente
if [[ ${#ISSUES[@]} -eq 0 ]]; then
  echo "Doctor quick: all clear" >> "${LOG_FILE}"
  echo "{\"decision\":\"continue\"}"
  exit 0
fi

# Construir mensagem
MESSAGE="

═══════════════════════════════════════════════════════
🩺 AKITA DOCTOR — quick check (SessionStart)
═══════════════════════════════════════════════════════

⚠️  ${#ISSUES[@]} issue(s) detectado(s):
"

for i in "${!ISSUES[@]}"; do
  MESSAGE="${MESSAGE}
  ${i}. ${ISSUES[$i]}
     → ${SUGGESTIONS[$i]}"
done

MESSAGE="${MESSAGE}

Para diagnóstico completo: /akita:doctor
═══════════════════════════════════════════════════════
"

# Log
echo "Issues: ${#ISSUES[@]}" >> "${LOG_FILE}"
for issue in "${ISSUES[@]}"; do
  echo "  - ${issue}" >> "${LOG_FILE}"
done

cat <<EOF
{
  "decision": "continue",
  "additionalContext": "${MESSAGE}"
}
EOF

exit 0
