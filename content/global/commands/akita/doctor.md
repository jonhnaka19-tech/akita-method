---
description: Diagnostica setup Akita — rules, hooks, CI, integrações
argument-hint: [--fix - tentar consertar automaticamente o que puder]
---

# Akita Doctor — `/akita:doctor`

Diagnóstico completo do setup Akita. Verifica que **rules estão carregadas, hooks ativos, integrações funcionando**. Identifica problemas e sugere correções.

## Argumentos
$ARGUMENTS (`--fix` tenta corrigir automaticamente o que for seguro)

## Protocolo

### 1. Diagnóstico Global Layer (`~/.claude/`)

```
[1.1] Versão Akita Method
  → Ler ~/.claude/akita-method/VERSION
  → Comparar com latest disponível (se installer fez --check)
  → Status: ✅ atual / ⚠️ desatualizado / ❌ não instalado

[1.2] Rules carregadas (~/.claude/rules/)
  → akita-core-tdd.md            ✅/❌
  → akita-core-security.md       ✅/❌
  → akita-core-scalability.md    ✅/❌
  → akita-core-debt.md           ✅/❌
  → akita-support-operations.md  ✅/❌
  → akita-philosophy.md          ✅/❌
  → CLAUDE.md global tem referência? ✅/❌

[1.3] Slash commands (~/.claude/commands/akita/)
  → Listar arquivos vs esperado (9 commands)
  → Permissões de leitura OK?

[1.4] Hooks (~/.claude/akita-method/hooks/)
  → Listar scripts esperados (7)
  → Permissão de execução? (chmod +x)
  → Settings.json registra hooks corretamente?

[1.5] Skill (~/.claude/skills/akita-method/)
  → SKILL.md existe?
  → Templates presentes?
  → Reference docs presentes?
```

### 2. Diagnóstico Per-Project (`./.claude/akita/`)

```
[2.1] Estrutura criada?
  → ./.claude/akita/CONFIG.yaml      ✅/❌
  → ./.claude/akita/audits/          ✅/❌
  → ./.claude/akita/inventory/       ✅/❌
  → ./.claude/akita/workflows/       ✅/❌
  → ./.claude/akita/ideias/          (opcional para SU5)

[2.2] T6 Audit
  → COMPONENT_MAP.md existe?
  → RISK_MATRIX.md existe?
  → TEST_PLAN.md existe?
  → TEST_BACKLOG.md existe?
  → Quando atualizado pela última vez?
  → Recomendação: re-rodar /akita:audit se >30 dias

[2.3] T7 Suite
  → Pasta de testes detectada?
  → Runner identificável?
  → CI workflow existe?
  → Pre-commit hook configurado?
  → Suíte roda verde no momento?

[2.4] Débito documentado (D1)
  → debt-ledger.md existe?
  → Items SEC ALTA pendentes? → ALERT

[2.5] Inventory (S4)
  → data-inventory.md existe?
  → PII listado?
```

### 3. Diagnóstico de framework hospedeiro

```
[3.1] Detectar framework
  → .aiox-core/ existe? → AIOX-aware
  → .bmad/ existe?      → BMAD-aware
  → outros indicadores  → custom
  → nenhum              → standalone

[3.2] Conflitos detectáveis
  → Hooks Akita conflitam com hooks do framework?
  → Rules duplicam algo do framework?
  → Slash commands com namespace duplicado?

[3.3] Adapter aplicado?
  → Para AIOX: integração com Brownfield Discovery sugerida?
  → Para BMAD: pontos de integração documentados?
```

### 4. Diagnóstico de comportamento

```
[4.1] Hooks disparando?
  → Verificar último log de hook em ~/.claude/akita-method/logs/
  → Hook precommit foi chamado nas últimas execuções de git commit?
  → Se não → hook não está registrado ou shell não respeita

[4.2] Cobertura agendada?
  → Cross-reviews regulares? (último run >30 dias = ⚠️)
  → Audit refresh? (>90 dias = ⚠️)
  → Pay-debt sessions? (Nunca ou >60 dias = ⚠️)
```

### 5. Output do diagnóstico

```
═══════════════════════════════════════════════════════
  Akita Method — Doctor Report
  <data> | <projeto>
═══════════════════════════════════════════════════════

🌐 GLOBAL LAYER (~/.claude/)
  ✅ Versão 2.0.0 instalada
  ✅ 6/6 rules carregadas
  ✅ 9/9 slash commands disponíveis
  ✅ 7/7 hooks executáveis
  ✅ Skill akita-method carregável

📁 PER-PROJECT (./.claude/akita/)
  ✅ Estrutura criada
  ⚠️  T6 Audit: COMPONENT_MAP desatualizado (45 dias)
      → Recomendação: /akita:audit
  ✅ T7 Suite: configurada, CI verde
  🟡 D1 Debt: 12 TEST + 0 SEC + 3 PERF
      → Recomendação: /akita:pay-debt 3
  ✅ S4 Inventory: atualizado

🔌 FRAMEWORK INTEGRATION
  ✅ Modo: AIOX-aware
  ✅ Adapter aplicado
  ✅ Sem conflitos detectados

🎯 BEHAVIOR
  ✅ Hooks disparando (último: 2h atrás)
  ⚠️  Cross-review: último run 35 dias atrás
      → Recomendação: /akita:cross-review --branch <atual>

═══════════════════════════════════════════════════════
  RESUMO
  Health: 🟢 SAUDÁVEL (com 3 recomendações)

  Top 3 ações sugeridas:
  1. /akita:audit              (T6 desatualizado)
  2. /akita:pay-debt 3         (12 items pending)
  3. /akita:cross-review       (35 dias sem review)
═══════════════════════════════════════════════════════
```

### 6. Modo --fix

Para problemas seguros de auto-corrigir:

| Problema | Ação automática |
|----------|----------------|
| Hooks sem permissão de execução | `chmod +x ~/.claude/akita-method/hooks/*.sh` |
| Pasta `./.claude/akita/` ausente | Criar estrutura |
| CONFIG.yaml ausente | Criar do template |
| settings.json sem hooks Akita | Mergear (com backup) |
| Rules ausentes | Re-copiar do `content/global/rules/` |

Para problemas que precisam decisão humana:
| Problema | Ação |
|----------|------|
| Rules conflitantes com framework | Reportar, aguardar decisão |
| CI inexistente | Sugerir `/akita:setup-suite` |
| Audit desatualizado | Sugerir `/akita:audit` |
| Débito SEC ALTA pendente | Reportar, NÃO auto-fixar |

### 7. Logs e troubleshooting

Sempre incluir no output:
- Caminho dos logs: `~/.claude/akita-method/logs/`
- Comando para verbose: `claude --debug ...`
- Link para troubleshooting: `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md` Parte 7.6

## Output esperado
1. Diagnóstico completo das 4 camadas (global / per-project / framework / behavior)
2. Health score e status visual
3. Top 3 recomendações de ação
4. Em modo --fix: ações automáticas + relatório do que foi feito
5. Logs de problemas para investigação posterior
