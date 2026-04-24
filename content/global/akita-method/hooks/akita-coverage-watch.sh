#!/usr/bin/env bash
# akita-coverage-watch.sh
# Hook: PostToolUse(Edit|Write) on src/**/*
# Princípio: T2 (alerta se modificou produção sem teste correspondente)
# Comportamento: WARN (não bloqueia)

set -euo pipefail

LOG_DIR="${HOME}/.claude/akita-method/logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/coverage-watch-$(date +%Y%m%d).log"

EVENT_DATA=$(cat)

# Extrair caminho do arquivo modificado
FILE_PATH=$(echo "${EVENT_DATA}" | grep -oE '"file_path":"[^"]+"' | sed 's/"file_path":"//' | sed 's/"$//' || echo "")

if [[ -z "${FILE_PATH}" ]]; then
  echo "{\"decision\":\"continue\"}"
  exit 0
fi

# Filtrar: só interessa código de produção (não teste, não config)
case "${FILE_PATH}" in
  *test*|*spec*|*__tests__*|*.test.*|*.spec.*)
    # É teste — não verificar
    echo "{\"decision\":\"continue\"}"
    exit 0
    ;;
esac

# Filtrar: só código fonte
if ! echo "${FILE_PATH}" | grep -qE '^(src|lib|app|internal|pkg)/'; then
  echo "{\"decision\":\"continue\"}"
  exit 0
fi

# Filtrar: extensões de código
if ! echo "${FILE_PATH}" | grep -qE '\.(js|jsx|ts|tsx|py|rb|go|java|cs|rs|kt|swift)$'; then
  echo "{\"decision\":\"continue\"}"
  exit 0
fi

# Procurar teste correspondente
basename=$(basename "${FILE_PATH}")
stem="${basename%.*}"
ext="${basename##*.}"

HAS_TEST=false

# Padrões comuns de teste correspondente
PATTERNS=(
  "${stem}.test.${ext}"
  "${stem}.spec.${ext}"
  "${stem}_test.${ext}"
  "test_${stem}.${ext}"
  "${stem}Test.${ext}"
  "${stem}Tests.${ext}"
)

for pattern in "${PATTERNS[@]}"; do
  if find . -type f -name "${pattern}" -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null | grep -q .; then
    HAS_TEST=true
    break
  fi
done

# Verificar também em pastas de teste paralelas
if [[ "${HAS_TEST}" == "false" ]]; then
  TEST_DIRS=("tests" "test" "__tests__" "spec")
  for dir in "${TEST_DIRS[@]}"; do
    if [[ -d "${dir}" ]]; then
      if find "${dir}" -type f -name "*${stem}*" 2>/dev/null | grep -q .; then
        HAS_TEST=true
        break
      fi
    fi
  done
fi

if [[ "${HAS_TEST}" == "false" ]]; then
  echo "" >&2
  echo "⚠️  Akita T2 WARN: ${FILE_PATH} modificado, mas não encontrei teste correspondente." >&2
  echo "" >&2
  echo "Princípio T2: feature + teste como unidade atômica." >&2
  echo "Sugestão: criar teste antes de commitar este arquivo." >&2
  echo "" >&2
  echo "Padrões procurados:" >&2
  for p in "${PATTERNS[@]}"; do
    echo "  - ${p}" >&2
  done
  echo "" >&2

  echo "${FILE_PATH} modificado sem teste — $(date)" >> "${LOG_FILE}"
fi

# Não bloqueia — apenas alerta
echo "{\"decision\":\"continue\"}"
exit 0
