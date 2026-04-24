#!/usr/bin/env bash
# Akita Method v2.0 — Installer (Bash)
# Compatível com: Linux, macOS, Git Bash (Windows), WSL
#
# Usage:
#   bash install.sh                # interactive
#   bash install.sh --update       # update existing installation
#   bash install.sh --uninstall    # remove installation
#   bash install.sh --check        # verify installation
#   bash install.sh --force        # skip confirmations (dangerous)

set -euo pipefail

# ═══════════════════════════════════════════════════════
# Configuration
# ═══════════════════════════════════════════════════════

VERSION="2.0.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
CONTENT_DIR="${PACKAGE_DIR}/content"

CLAUDE_HOME="${HOME}/.claude"
AKITA_HOME="${CLAUDE_HOME}/akita-method"
BACKUP_DIR="${CLAUDE_HOME}/.akita-backups/$(date +%Y%m%d-%H%M%S)"

MODE="install"
FORCE=false

# Colors (with fallback for non-color terminals)
if [[ -t 1 ]]; then
  C_RED='\033[0;31m'
  C_GREEN='\033[0;32m'
  C_YELLOW='\033[0;33m'
  C_BLUE='\033[0;34m'
  C_CYAN='\033[0;36m'
  C_RESET='\033[0m'
else
  C_RED=''; C_GREEN=''; C_YELLOW=''; C_BLUE=''; C_CYAN=''; C_RESET=''
fi

# ═══════════════════════════════════════════════════════
# Parse args
# ═══════════════════════════════════════════════════════

for arg in "$@"; do
  case "${arg}" in
    --update) MODE="update" ;;
    --uninstall) MODE="uninstall" ;;
    --check) MODE="check" ;;
    --force) FORCE=true ;;
    -h|--help)
      cat <<EOF
Akita Method v${VERSION} — Installer

USAGE:
  bash install.sh [OPTIONS]

OPTIONS:
  (none)         Install (interactive)
  --update       Update existing installation
  --uninstall    Remove installation
  --check        Verify installation
  --force        Skip confirmations
  -h, --help     Show this help

EOF
      exit 0
      ;;
    *)
      echo "Unknown option: ${arg}" >&2
      exit 1
      ;;
  esac
done

# ═══════════════════════════════════════════════════════
# Helper functions
# ═══════════════════════════════════════════════════════

log()      { echo -e "${C_CYAN}▶${C_RESET} $*"; }
ok()       { echo -e "${C_GREEN}✓${C_RESET} $*"; }
warn()     { echo -e "${C_YELLOW}⚠${C_RESET} $*"; }
err()      { echo -e "${C_RED}✗${C_RESET} $*" >&2; }
section()  { echo; echo -e "${C_BLUE}═══ $* ═══${C_RESET}"; }

confirm() {
  if [[ "${FORCE}" == "true" ]]; then return 0; fi
  read -p "$1 [y/N] " -n 1 -r
  echo
  [[ ${REPLY} =~ ^[Yy]$ ]]
}

# ═══════════════════════════════════════════════════════
# Detect host framework
# ═══════════════════════════════════════════════════════

detect_framework() {
  local detected=()

  if [[ -d ".aiox-core" ]] || [[ -d "${HOME}/.aiox-core" ]]; then
    detected+=("AIOX")
  fi
  if [[ -d ".bmad" ]] || [[ -d "${HOME}/.bmad" ]]; then
    detected+=("BMAD")
  fi
  if [[ -d ".gsd" ]] || [[ -d "${HOME}/.gsd" ]]; then
    detected+=("GSD")
  fi

  if [[ ${#detected[@]} -eq 0 ]]; then
    echo "standalone"
  else
    echo "${detected[*]}"
  fi
}

# ═══════════════════════════════════════════════════════
# Check existing installation
# ═══════════════════════════════════════════════════════

check_existing() {
  if [[ -f "${AKITA_HOME}/VERSION" ]]; then
    cat "${AKITA_HOME}/VERSION"
  else
    echo "none"
  fi
}

# ═══════════════════════════════════════════════════════
# Backup
# ═══════════════════════════════════════════════════════

do_backup() {
  log "Creating backup at ${BACKUP_DIR}"
  mkdir -p "${BACKUP_DIR}"

  for item in CLAUDE.md settings.json rules commands skills akita-method; do
    if [[ -e "${CLAUDE_HOME}/${item}" ]]; then
      cp -r "${CLAUDE_HOME}/${item}" "${BACKUP_DIR}/" 2>/dev/null || true
    fi
  done

  ok "Backup complete"
}

# ═══════════════════════════════════════════════════════
# Install global layer
# ═══════════════════════════════════════════════════════

install_global() {
  section "Installing global layer (~/.claude/)"

  # Create base directories
  mkdir -p "${CLAUDE_HOME}/rules"
  mkdir -p "${CLAUDE_HOME}/commands/akita"
  mkdir -p "${CLAUDE_HOME}/skills/akita-method/reference"
  mkdir -p "${CLAUDE_HOME}/skills/akita-method/templates"
  mkdir -p "${AKITA_HOME}/hooks"
  mkdir -p "${AKITA_HOME}/logs"
  mkdir -p "${AKITA_HOME}/adapters"

  # Copy rules
  log "Installing 6 rules..."
  cp -v "${CONTENT_DIR}/global/rules/"akita-*.md "${CLAUDE_HOME}/rules/"
  ok "Rules installed"

  # Copy commands
  log "Installing 9 slash commands..."
  cp -v "${CONTENT_DIR}/global/commands/akita/"*.md "${CLAUDE_HOME}/commands/akita/"
  ok "Commands installed"

  # Copy skill
  log "Installing skill..."
  cp -v "${CONTENT_DIR}/global/skills/akita-method/SKILL.md" "${CLAUDE_HOME}/skills/akita-method/"
  cp -v "${CONTENT_DIR}/global/skills/akita-method/reference/"*.md "${CLAUDE_HOME}/skills/akita-method/reference/"
  cp -v "${CONTENT_DIR}/global/skills/akita-method/templates/"*.md "${CLAUDE_HOME}/skills/akita-method/templates/"
  ok "Skill installed"

  # Copy hooks
  log "Installing 7 hooks..."
  cp -v "${CONTENT_DIR}/global/akita-method/hooks/"*.sh "${AKITA_HOME}/hooks/"
  chmod +x "${AKITA_HOME}/hooks/"*.sh
  ok "Hooks installed (executable)"

  # Copy master guide
  log "Installing master guide..."
  cp -v "${PACKAGE_DIR}/AKITA-INTEGRATION-GUIDE-v2.md" "${AKITA_HOME}/"
  ok "Master guide installed"

  # Copy adapters
  log "Installing adapters..."
  if [[ -d "${PACKAGE_DIR}/adapters" ]]; then
    cp -v "${PACKAGE_DIR}/adapters/"*.md "${AKITA_HOME}/adapters/" 2>/dev/null || true
  fi

  # Write metadata
  echo "${VERSION}" > "${AKITA_HOME}/VERSION"
  cat > "${AKITA_HOME}/INSTALLED_AT" <<EOF
date=$(date -u +%Y-%m-%dT%H:%M:%SZ)
mode=$(detect_framework)
script=${SCRIPT_DIR}
user=$(whoami)
hostname=$(hostname)
EOF
  ok "Metadata written"
}

# ═══════════════════════════════════════════════════════
# Merge settings.json (preserve existing hooks)
# ═══════════════════════════════════════════════════════

merge_settings() {
  section "Merging hook configuration"

  local source="${CONTENT_DIR}/global/akita-method/settings.akita.json"
  local target="${CLAUDE_HOME}/settings.json"

  if [[ ! -f "${target}" ]]; then
    log "No existing settings.json — copying Akita template directly"
    cp "${source}" "${target}"
    # Expand HOME variable
    sed -i.bak "s|\${HOME}|${HOME}|g" "${target}" && rm "${target}.bak"
    ok "settings.json created"
    return
  fi

  log "Existing settings.json detected — merging Akita hooks"

  # Use python to merge JSON safely (avoid jq dependency)
  if command -v python3 >/dev/null; then
    python3 - <<EOF
import json
import os

with open("${source}") as f:
    akita = json.load(f)
with open("${target}") as f:
    existing = json.load(f)

# Expand HOME in akita hooks
home = os.path.expanduser("~")
def expand(obj):
    if isinstance(obj, dict):
        return {k: expand(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [expand(x) for x in obj]
    if isinstance(obj, str):
        return obj.replace("\${HOME}", home)
    return obj
akita = expand(akita)

# Merge hooks (chain Akita after existing)
if "hooks" not in existing:
    existing["hooks"] = {}

for event_type, akita_hooks in akita.get("hooks", {}).items():
    if event_type not in existing["hooks"]:
        existing["hooks"][event_type] = []
    if not isinstance(existing["hooks"][event_type], list):
        existing["hooks"][event_type] = [existing["hooks"][event_type]]
    # Append Akita hooks (don't duplicate)
    for ah in akita_hooks:
        if ah not in existing["hooks"][event_type]:
            existing["hooks"][event_type].append(ah)

with open("${target}", "w") as f:
    json.dump(existing, f, indent=2)

print("Merged successfully")
EOF
    ok "Hooks merged into existing settings.json"
  else
    warn "Python3 not available — manual merge required"
    cp "${source}" "${target}.akita-pending"
    warn "Akita config saved at: ${target}.akita-pending"
    warn "Please manually merge hooks into ${target}"
  fi
}

# ═══════════════════════════════════════════════════════
# Append CLAUDE.md
# ═══════════════════════════════════════════════════════

append_claude_md() {
  section "Updating ~/.claude/CLAUDE.md"

  local target="${CLAUDE_HOME}/CLAUDE.md"
  local marker="# AKITA METHOD v${VERSION}"

  if [[ -f "${target}" ]] && grep -q "${marker}" "${target}"; then
    log "Akita marker already present in CLAUDE.md — skipping append"
    return
  fi

  cat >> "${target}" <<EOF

${marker}

The Akita Method is installed and active. Rules in \`~/.claude/rules/akita-*.md\`
are auto-loaded for all code work. Hooks in \`~/.claude/settings.json\` enforce
discipline at git/edit/prompt events.

For full reference: \`${AKITA_HOME}/AKITA-INTEGRATION-GUIDE-v2.md\`
For diagnostics: \`/akita:doctor\`
For decision tree: \`~/.claude/skills/akita-method/reference/decision-tree.md\`

EOF

  ok "CLAUDE.md updated"
}

# ═══════════════════════════════════════════════════════
# Print final report
# ═══════════════════════════════════════════════════════

print_report() {
  local framework="$1"

  section "Installation complete"

  cat <<EOF

  ${C_GREEN}✓${C_RESET} Akita Method v${VERSION} installed

  Detected framework: ${C_CYAN}${framework}${C_RESET}

  Installed in:
    - ${CLAUDE_HOME}/rules/akita-*.md     (6 rules)
    - ${CLAUDE_HOME}/commands/akita/      (9 slash commands)
    - ${CLAUDE_HOME}/skills/akita-method/ (skill + 4 references + 5 templates)
    - ${AKITA_HOME}/hooks/                (7 hooks, executable)
    - ${AKITA_HOME}/AKITA-INTEGRATION-GUIDE-v2.md
    - ${AKITA_HOME}/adapters/             (framework integration docs)

  Backup at: ${BACKUP_DIR}

  ${C_YELLOW}Next steps:${C_RESET}

    1. Restart Claude Code session for changes to take effect
       (or open a new terminal)

    2. Verify installation:
       ${C_CYAN}/akita:doctor${C_RESET}

    3. For new project (greenfield):
       ${C_CYAN}/akita:setup-suite${C_RESET}

    4. For existing project (brownfield without tests):
       ${C_CYAN}/akita:audit${C_RESET}

    5. For framework-specific integration tips:
       ${C_CYAN}cat ${AKITA_HOME}/adapters/${framework,,}.adapter.md${C_RESET}

  Documentation:
    - Master guide: ${AKITA_HOME}/AKITA-INTEGRATION-GUIDE-v2.md
    - Decision trees: ~/.claude/skills/akita-method/reference/decision-tree.md
    - Source quotes: ~/.claude/skills/akita-method/reference/source-quotes.md

  ${C_GREEN}A IA reflete quem você é. Use com disciplina.${C_RESET}

EOF
}

# ═══════════════════════════════════════════════════════
# Uninstall
# ═══════════════════════════════════════════════════════

do_uninstall() {
  section "Uninstalling Akita Method"

  if ! confirm "This will remove ALL Akita-namespaced files. Continue?"; then
    log "Aborted by user"
    exit 0
  fi

  do_backup

  # Remove rules
  rm -f "${CLAUDE_HOME}/rules/"akita-*.md
  ok "Rules removed"

  # Remove commands
  rm -rf "${CLAUDE_HOME}/commands/akita/"
  ok "Commands removed"

  # Remove skill
  rm -rf "${CLAUDE_HOME}/skills/akita-method/"
  ok "Skill removed"

  # Remove akita-method directory
  rm -rf "${AKITA_HOME}"
  ok "akita-method directory removed"

  # Remove from settings.json (best-effort via python)
  if [[ -f "${CLAUDE_HOME}/settings.json" ]] && command -v python3 >/dev/null; then
    python3 - <<EOF
import json
with open("${CLAUDE_HOME}/settings.json") as f:
    s = json.load(f)
if "hooks" in s:
    for event in list(s["hooks"].keys()):
        s["hooks"][event] = [h for h in s["hooks"][event] if not h.get("_akita")]
        if not s["hooks"][event]:
            del s["hooks"][event]
with open("${CLAUDE_HOME}/settings.json", "w") as f:
    json.dump(s, f, indent=2)
EOF
    ok "settings.json cleaned of Akita hooks"
  fi

  # Remove from CLAUDE.md
  if [[ -f "${CLAUDE_HOME}/CLAUDE.md" ]]; then
    sed -i.bak '/# AKITA METHOD v/,/For decision tree:/d' "${CLAUDE_HOME}/CLAUDE.md" && rm "${CLAUDE_HOME}/CLAUDE.md.bak"
    ok "CLAUDE.md cleaned"
  fi

  cat <<EOF

  ${C_GREEN}✓${C_RESET} Akita Method uninstalled.

  Backup preserved at: ${BACKUP_DIR}
  To restore: cp -r ${BACKUP_DIR}/* ${CLAUDE_HOME}/

EOF
}

# ═══════════════════════════════════════════════════════
# Check installation
# ═══════════════════════════════════════════════════════

do_check() {
  section "Checking Akita Method installation"

  local issues=0

  if [[ ! -f "${AKITA_HOME}/VERSION" ]]; then
    err "Akita Method not installed"
    exit 1
  fi

  ok "Version: $(cat ${AKITA_HOME}/VERSION)"

  # Check rules
  for rule in akita-core-tdd akita-core-security akita-core-scalability akita-core-debt akita-support-operations akita-philosophy; do
    if [[ -f "${CLAUDE_HOME}/rules/${rule}.md" ]]; then
      ok "Rule: ${rule}"
    else
      err "Rule MISSING: ${rule}"
      ((issues++))
    fi
  done

  # Check commands
  for cmd in plan audit setup-suite check pay-debt cross-review extract-skill status doctor; do
    if [[ -f "${CLAUDE_HOME}/commands/akita/${cmd}.md" ]]; then
      ok "Command: /akita:${cmd}"
    else
      err "Command MISSING: /akita:${cmd}"
      ((issues++))
    fi
  done

  # Check hooks
  for hook in akita-precommit-gate akita-prepush-gate akita-predeploy-gate akita-coverage-watch akita-bug-protocol akita-predeploy-checklist akita-doctor-quick; do
    if [[ -x "${AKITA_HOME}/hooks/${hook}.sh" ]]; then
      ok "Hook: ${hook}"
    elif [[ -f "${AKITA_HOME}/hooks/${hook}.sh" ]]; then
      warn "Hook NOT executable: ${hook} (run: chmod +x)"
      ((issues++))
    else
      err "Hook MISSING: ${hook}"
      ((issues++))
    fi
  done

  # Check skill
  if [[ -f "${CLAUDE_HOME}/skills/akita-method/SKILL.md" ]]; then
    ok "Skill: akita-method"
  else
    err "Skill MISSING"
    ((issues++))
  fi

  # Check framework
  local fw=$(detect_framework)
  ok "Detected framework(s): ${fw}"

  echo
  if [[ ${issues} -eq 0 ]]; then
    echo -e "${C_GREEN}✓ All checks passed${C_RESET}"
  else
    echo -e "${C_RED}✗ ${issues} issue(s) found${C_RESET}"
    echo "Run: bash install.sh --update"
    exit 1
  fi
}

# ═══════════════════════════════════════════════════════
# Main
# ═══════════════════════════════════════════════════════

main() {
  section "Akita Method v${VERSION} — Installer"

  case "${MODE}" in
    check)
      do_check
      exit 0
      ;;
    uninstall)
      do_uninstall
      exit 0
      ;;
  esac

  # Detect environment
  local framework=$(detect_framework)
  local existing=$(check_existing)

  log "Mode: ${MODE}"
  log "Framework detected: ${framework}"
  log "Existing installation: ${existing}"
  log "Source: ${PACKAGE_DIR}"
  log "Target: ${CLAUDE_HOME}"

  if [[ "${existing}" != "none" ]] && [[ "${MODE}" == "install" ]]; then
    warn "Akita Method already installed (v${existing})."
    if confirm "Continue with reinstall (will backup current)?"; then
      MODE="update"
    else
      log "Aborted"
      exit 0
    fi
  fi

  # Confirm
  if [[ "${MODE}" != "update" ]] || [[ "${FORCE}" == "false" ]]; then
    if ! confirm "Proceed with installation?"; then
      log "Aborted by user"
      exit 0
    fi
  fi

  # Backup
  if [[ -d "${CLAUDE_HOME}" ]]; then
    do_backup
  fi

  # Install
  install_global
  merge_settings
  append_claude_md

  # Report
  print_report "${framework}"
}

main "$@"
