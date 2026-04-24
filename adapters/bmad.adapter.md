# Akita Adapter — BMAD

> Modo: BMAD-aware (`.bmad/` detectado)

## Princípio de coexistência

Mesmo padrão da integração com AIOX: Akita **complementa** BMAD, não compete.

```
BMAD  → Estrutura de fases de desenvolvimento
Akita → Disciplina de engenharia em cada fase
```

## Read-only sobre BMAD

- Akita NUNCA modifica `.bmad/`
- Akita coexiste em namespace próprio (`akita-*`)
- Você pode desinstalar Akita sem afetar BMAD

## Mapa de fusão — BMAD Phases × Akita

```
BMAD Phase            → Akita auto-trigger
────────────────────────────────────────────────────────────
Brief / Discovery     → Rules akita-philosophy carregadas (F1-F4)
                        → Akita Quick Path (SU5) disponível para spike

Architecture          → Rules security + scalability carregadas
                        → @architect aplica S5 e E1 sem invocar nada
                        → "Você não é a Netflix" naturalmente questiona over-engineering

Story Creation        → Mesma fusão da AIOX
                        → Story template inclui Test Plan
                        → SessionStart sugere /akita:audit se brownfield

Implementation        → Hook git commit roda T1 (suíte completa)
                        → Hook PostEdit alerta T2 (test missing)
                        → Hook bug-protocol injeta T3 reminder

Validation            → Hook PR aberto → cross-review SU1
                        → Validation incorpora T7 check (CI verde?)
                        → Cross-review LLM diferente

Release               → Hooks pre-push e pre-deploy idênticos AIOX
                        → T7 N3 bloqueia deploy se suíte vermelha
                        → Checklist S5 (camadas defesa) reminder
```

## Estrutura per-project

```
./.claude/akita/                          [NOVO — NÃO toca .bmad/]
├── CONFIG.yaml
├── audits/
│   ├── COMPONENT_MAP.md
│   ├── RISK_MATRIX.md
│   ├── TEST_PLAN.md
│   ├── TEST_BACKLOG.md
│   └── cross-reviews/
├── inventory/
│   └── data-inventory.md
├── workflows/
└── debt-ledger.md
```

## Configuração específica para BMAD

### Em projetos onde BMAD coexiste com AIOX

Se você usa BMAD para discovery/architecture e AIOX para execução, Akita coexiste com ambos transparentemente:
- Rules carregadas para todos os agentes
- Hooks operam em eventos universais (git/edit/prompt)
- Slash commands no namespace `/akita:*` (não conflita com `/AIOX:*` nem `/BMAD:*`)

### Override de princípios

Em `./.claude/akita/CONFIG.yaml`:
```yaml
disabled_principles: []
severity_overrides:
  E1: SHOULD  # se você É a Netflix (raro)
```

## Verificação de saúde

```bash
/akita:doctor
```

Output esperado:
```
✅ Modo: BMAD-aware (ou BMAD-aware + AIOX-aware)
✅ Adapter aplicado
✅ Sem conflitos detectados
```

## Próximos passos

1. `/akita:doctor` — confirmar
2. Brownfield: `/akita:audit`
3. Greenfield: `/akita:setup-suite`
4. Dia-a-dia: nada — hooks no background

---

**Princípio chave:** Akita roda em qualquer framework porque opera em eventos universais (git, edit, prompt). BMAD continua sendo BMAD.
