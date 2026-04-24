# Akita Adapter — AIOX (Synkra)

> Modo: AIOX-aware (`.aiox-core/` detectado)

**Repo:** https://github.com/SynkraAI/aiox-core

## Princípio de coexistência

Akita e AIOX **não competem**. Akita é disciplina de engenharia (29 princípios universais). AIOX é orquestração de agentes (workflows estruturados).

```
AIOX  → DEFINE quem faz e quando (orquestração)
Akita → ENFORCE como o trabalho deve ser feito (qualidade)

→ Naturalmente complementares
```

## Read-only sobre AIOX

- Akita NUNCA modifica `.aiox-core/`
- Akita NUNCA toca em `.claude/rules/aiox-*.md`, `.claude/commands/AIOX:*`, ou outros artefatos AIOX
- Akita coexiste em namespace próprio (`akita-*`)

Você pode desinstalar Akita sem afetar AIOX, e vice-versa.

## Mapa de fusão — AIOX SDC × Akita

```
┌──────────────────────────────────────────────────────────────────────┐
│ FASE AIOX            │ AGENTE  │ AKITA AUTO-INJETADO                 │
├──────────────────────────────────────────────────────────────────────┤
│ 1. Criar Epic/Story  │ @sm/@po │ Rules akita-core-tdd carregadas     │
│                      │         │ → Story template inclui sessão      │
│                      │         │   "Test Plan" (T2)                  │
│                      │         │ → SessionStart hook detecta         │
│                      │         │   brownfield → sugere /akita:audit  │
├──────────────────────────────────────────────────────────────────────┤
│ 2. Validar story     │ @po     │ Validation checklist incorpora:     │
│                      │         │ - T6 audit existe? (brownfield)     │
│                      │         │ - T7 suite configurada?             │
│                      │         │ - data-inventory atualizado se PII? │
├──────────────────────────────────────────────────────────────────────┤
│ 3. Desenvolver       │ @dev    │ Rules tdd+security+scal já lá       │
│                      │         │ Hook PostEdit(src/): T2 alerta      │
│                      │         │ Hook PreCommit: T1 enforce          │
│                      │         │ → @dev segue T1-T5 naturalmente     │
├──────────────────────────────────────────────────────────────────────┤
│ 4. QA Gate           │ @qa     │ Rule SU1 carregada                  │
│                      │         │ Hook PR open → cross-review LLM     │
│                      │         │ @qa valida T7 (CI verde?)           │
│                      │         │ @qa verifica T3 se bug fix          │
├──────────────────────────────────────────────────────────────────────┤
│ 5. Deploy            │ @devops │ Hook PrePush: T7 nível 2            │
│                      │         │ Hook PreDeploy: T7 nível 3          │
│                      │         │ Block se suíte não 100% verde       │
├──────────────────────────────────────────────────────────────────────┤
│ 6. Fechar story      │ @po     │ Rule D1 carregada                   │
│                      │         │ Hook detecta "fechar story":        │
│                      │         │ checklist D1 (débito documentado?)  │
└──────────────────────────────────────────────────────────────────────┘
```

**Você não invoca Akita manualmente em momento nenhum.** Os hooks disparam nos eventos certos. As rules carregadas garantem que cada agente AIOX (@sm, @po, @dev, @qa, @devops) já comporta-se conforme princípios Akita.

## Outros workflows AIOX × Akita

### QA Loop × Akita
QA Loop AIOX (review → fix → re-review, max 5 iterações) já é alinhado com filosofia Akita. Akita adiciona:
- **SU1** (cross-review LLM) na etapa de review
- **T3** enforcement em fixes
- Documentação automática em `./.claude/akita/audits/qa-loop-history.md`

### Spec Pipeline × Akita Quick Path

Coexistência via **SU5**:

| Situação | Caminho recomendado |
|----------|---------------------|
| Projeto pessoal / spike / protótipo | `/akita:plan` (ideia.md) |
| Feature pequena dentro de produto | story AIOX direto (sem novo spec) |
| Feature complexa em produto | **Spec Pipeline AIOX** completo (6 fases) |
| Sistema novo de cliente | **Spec Pipeline AIOX** completo |

**Importante:** Akita reconhece que o podcast critica "Spec Driven Development como bullshit", mas a posição prática adotada é coexistência — para projetos comerciais, Spec Pipeline traz rastreabilidade e validação que `ideia.md` não fornece.

### Brownfield Discovery (10 fases) × Akita T6

Akita T6 pode rodar como **Phase 11 especializada** após o Brownfield Discovery do AIOX:
- Phases 1-10 AIOX produzem `technical-debt-assessment.md` (arquitetural)
- T6 produz `audits/TEST_BACKLOG.md` (cobertura de testes)
- **Outputs complementares**, não competitivos

## Mapeamento de comandos AIOX × hooks Akita

| Operação AIOX | Hook Akita disparado | Princípio enforcado |
|---------------|---------------------|---------------------|
| `*develop-story` (@dev) | PostEdit(src/) watching | T2 |
| `*qa-gate` (@qa) | Cross-review automática | SU1 |
| `*push` (@devops) | PrePush gate | T7 N2 |
| `*create-story` (@sm) | SessionStart doctor | T6, T7 |

## Configuração específica para AIOX (opcional)

### Constitution awareness

A AIOX Constitution tem o Article IV — No Invention. Akita reforça via:
- Rule `akita-philosophy.md` (F4 — comunicação meta) — exige justificativa
- Hook bug-protocol exige incident-id real (não inventado)

### Agent Authority delegation

AIOX tem matriz de delegação (@devops para git push, @architect para design, etc.). Akita respeita:
- Hook akita-prepush-gate apenas adiciona checks, não impede o @devops
- Hook akita-predeploy-gate sugere consulta a @qa antes de prosseguir
- Em conflito: `AKITA_SKIP_<HOOK>` permite override (loga em skip-log.md para auditoria)

### Memory imports

AIOX usa memory imports per-agent. Akita complementa:
- Rules globais (carregadas para TODOS os agentes)
- SU3 skills (extraídas via `/akita:extract-skill` viram contexto reusável)

## O que vai pra `.claude/akita/` neste projeto AIOX

```
./.claude/akita/                          [NOVO — NÃO toca .aiox-core/]
├── CONFIG.yaml                           [overrides locais]
├── audits/                               [outputs T6 + cross-reviews]
│   ├── COMPONENT_MAP.md
│   ├── RISK_MATRIX.md
│   ├── TEST_PLAN.md
│   ├── TEST_BACKLOG.md
│   └── cross-reviews/
├── inventory/
│   └── data-inventory.md                 [S4]
├── workflows/                            [workflows YAML opcionais]
└── debt-ledger.md                        [D1]
```

Adicione `./.claude/akita/` ao `.gitignore` se trata como local-only, OU versione (recomendado para outputs de auditoria).

## Verificação de saúde da integração

```bash
/akita:doctor
```

Output esperado em projeto AIOX:
```
✅ Modo: AIOX-aware
✅ Adapter aplicado
✅ Sem conflitos detectados
```

## Edge cases

### Conflito de hooks

Se AIOX tem hook próprio em `git push` que conflita com `akita-prepush-gate.sh`, o installer detecta e:
- Tenta encadear (chain): primeiro AIOX, depois Akita
- Se encadeamento falha: avisa e pede decisão manual

### Override de princípios

Em `./.claude/akita/CONFIG.yaml` per-project:
```yaml
# Override SU5 (Quick Path) para forçar Spec Pipeline em todo trabalho
disabled_principles:
  - SU5

# Customizar severidade T4 para SHOULD em projeto interno
severity_overrides:
  T4: SHOULD
```

### Compatibilidade com AIOX agents

Cada agente AIOX (@sm, @po, @dev, @qa, @architect, @data-engineer, @ux-design-expert, @devops) **automaticamente** comporta-se conforme Akita porque rules estão sempre no contexto. Nenhuma modificação aos arquivos `.aiox-core/agents/*.md` é necessária.

## Próximos passos

1. Após install: `/akita:doctor` para confirmar
2. Para brownfield AIOX sem cobertura: `/akita:audit`
3. Para greenfield AIOX: `/akita:setup-suite` no início do projeto
4. Trabalho do dia-a-dia via AIOX: **nada a fazer** — Akita roda no background

---

**Princípio chave:** Akita não substitui AIOX. Akita garante que o trabalho feito via AIOX seja feito com disciplina de engenharia.
