---
description: Estado geral Akita do projeto — cobertura, débito, próximos passos
argument-hint: [--brief | --detailed | --json]
---

# Akita Status — `/akita:status`

Visão geral do estado de saúde Akita do projeto atual: cobertura de testes, débito acumulado, próximos passos sugeridos.

## Argumentos
$ARGUMENTS (`--brief` resumo curto; `--detailed` completo; `--json` machine-readable)

## Protocolo

### 1. Coletar dados

#### Setup
- Akita Method instalado? (`~/.claude/akita-method/VERSION`)
- Rules carregadas? (verificar `~/.claude/rules/akita-*.md`)
- Hooks ativos? (verificar `~/.claude/settings.json`)
- Modo detectado: AIOX-aware / BMAD-aware / standalone

#### Audit (T6)
- `./.claude/akita/audits/COMPONENT_MAP.md` existe? Quando atualizado?
- `./.claude/akita/audits/RISK_MATRIX.md` existe?
- `./.claude/akita/audits/TEST_PLAN.md` existe?
- `./.claude/akita/audits/TEST_BACKLOG.md` existe?
  - Items totais? Items resolvidos? Items pendentes?
  - Top 5 pendentes por score

#### Suite (T7)
- Pasta de testes existe?
- Runner configurado?
- Pre-commit hook ativo?
- CI workflow existe?
- Branch protection (manual — perguntar/verificar via API)
- Última execução verde/vermelha?
- Cobertura atual (lines / branches)

#### Débito (D1)
- `./.claude/akita/debt-ledger.md` existe?
- TEST debt: count, top item, item urgente
- SEC debt: count, top item, item urgente
- PERF debt: count, top item, item urgente

#### Inventory (S4)
- `./.claude/akita/inventory/data-inventory.md` existe?
- Última atualização?
- Tem PII listado?

#### Cross-reviews (SU1)
- `./.claude/akita/audits/cross-reviews/` tem entries?
- Última cross-review quando?

#### Skills extraídas (SU3)
- Skills locais ao projeto (se versionadas no repo)
- Skills globais (`~/.claude/skills/`) — count

### 2. Calcular health score

```
Akita Health Score = média ponderada de:
  - T7 setup: 25%
  - Cobertura de testes: 20%
  - Débito SEC zerado: 20%
  - Audit T6 atualizado: 15%
  - Data inventory atualizado: 10%
  - Cross-reviews regulares: 10%

Range: 0-100
- 80-100: SAUDÁVEL
- 60-79: ATENÇÃO
- 40-59: PROBLEMA
- 0-39: CRÍTICO
```

### 3. Output (modo --brief)

```
┌─────────────────────────────────────────────────┐
│ Akita Method — Project Status                   │
├─────────────────────────────────────────────────┤
│ Health: 🟢 SAUDÁVEL (87/100)                    │
│ Modo: AIOX-aware                                 │
│                                                  │
│ T7 Suite:        ✅ configurada (CI verde)      │
│ Cobertura:       ✅ 84% lines / 76% branches    │
│ T6 Audit:        ✅ atualizado (3 dias atrás)   │
│ TEST Backlog:    🟡 12 pendentes (top: TB-005)  │
│ SEC Debt:        ✅ 0 pendentes                  │
│ PERF Debt:       🟡 3 pendentes (1 ALTA)        │
│ PII Inventory:   ✅ atualizado                   │
│ Cross-reviews:   ⚪ último: 2 sprints atrás      │
│                                                  │
│ Próxima ação: /akita:pay-debt 3                  │
└─────────────────────────────────────────────────┘
```

### 4. Output (modo --detailed)

Expandir cada seção com:
- Lista completa de items pendentes
- Tendências (ex: "cobertura subiu 5% nos últimos 30 dias")
- Comparação com benchmarks (ex: "abaixo da média Akita de 90% para projetos auth")
- Histórico recente (últimas 5 execuções da suíte, últimos 3 deploys)

### 5. Output (modo --json)

Emitir em JSON estruturado para automação:

```json
{
  "version": "2.0.0",
  "timestamp": "2026-04-23T22:30:00Z",
  "mode": "aiox-aware",
  "health_score": 87,
  "health_label": "SAUDÁVEL",
  "components": {
    "t7_suite": { "configured": true, "ci_status": "green", "coverage_lines": 0.84, "coverage_branches": 0.76 },
    "t6_audit": { "exists": true, "last_updated": "2026-04-20T10:00:00Z", "backlog_pending": 12 },
    "debt": { "test": 12, "security": 0, "performance": 3 },
    "inventory": { "data_inventory_exists": true, "last_updated": "2026-04-22T15:00:00Z" },
    "cross_reviews": { "last_run": "2026-04-08T09:00:00Z", "count_last_30d": 2 }
  },
  "recommendations": [
    { "priority": "high", "action": "/akita:pay-debt 3", "reason": "12 test debt items pending" },
    { "priority": "medium", "action": "/akita:cross-review --branch main", "reason": "no cross-review in 2 sprints" }
  ]
}
```

### 6. Recommendations (sempre incluir)

Sugerir próxima ação baseada no estado:

| Sintoma | Recomendação |
|---------|--------------|
| Sem T7 setup | `/akita:setup-suite` |
| Sem T6 audit | `/akita:audit` |
| Backlog grande | `/akita:pay-debt N` |
| SEC debt ALTO | parar features, priorizar fixes |
| Cobertura baixa | `/akita:audit` para identificar buracos |
| Sem cross-review há tempo | `/akita:cross-review --last-commit` |
| Inventory desatualizado | revisar PII handling do último mês |

## Output esperado
1. Health score visual
2. Status de cada componente Akita
3. Top 3 recomendações de próxima ação (com comando exato)
4. Em modo --json: estrutura para automation
