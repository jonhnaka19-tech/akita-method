# Risk Matrix

> Output da T6 Etapa 2 (RISK MATRIX)
> Gerado por: `/akita:audit`
> Baseado em: COMPONENT_MAP.md
> Última atualização: <DATA>

## Metodologia de score

```
Score = Criticidade × Probabilidade × Blast Radius

Cada dimensão:
  ALTA  = 3
  MÉDIA = 2
  BAIXA = 1

Score range: 1 (mínimo) a 27 (máximo)

Buckets:
  18-27 → CRÍTICO  (Pareto top 20%)
  10-17 → IMPORTANTE
  4-9   → MODERADO
  1-3   → BAIXA prioridade
```

## Critérios

### Criticidade (impacto se falhar)
- **ALTA (3)**: dinheiro, dados pessoais, segurança, disponibilidade core, compliance (LGPD, PCI)
- **MÉDIA (2)**: UX significativo, performance percebida, convenience features
- **BAIXA (1)**: dev experience, cosmetics, internal tooling

### Probabilidade (de bug aparecer)
- **ALTA (3)**: mudou recentemente, complexo, sem testes, código antigo sem documentação
- **MÉDIA (2)**: mudança ocasional, complexidade média, parcialmente testado
- **BAIXA (1)**: estável há tempo, simples, bem testado

### Blast Radius (alcance se quebrar)
- **ALTA (3)**: muitos componentes dependem dele (≥5 dependentes)
- **MÉDIA (2)**: poucos dependentes (2-4)
- **BAIXA (1)**: isolado (0-1 dependente)

---

## Ranking dos componentes

| Rank | Componente | Criticidade | Probabilidade | Blast | Score | Bucket |
|------|------------|-------------|---------------|-------|-------|--------|
| 1 | `<comp>` | ALTA (3) | ALTA (3) | ALTA (3) | **27** | 🔴 CRÍTICO |
| 2 | `<comp>` | ALTA (3) | ALTA (3) | MÉDIA (2) | 18 | 🔴 CRÍTICO |
| 3 | `<comp>` | ... | ... | ... | ... | 🟡 IMPORTANTE |
| ... | ... | ... | ... | ... | ... | ... |

(Ordenar do score MAIOR para o MENOR)

---

## Bucket 🔴 CRÍTICO (score 18-27)

**Atacar PRIMEIRO. Pareto: estes 20% cobrem 80% do risco.**

- [ ] **`<comp-1>`** — Score: 27
  - Por que crítico: <justificativa em 1-2 linhas>
  - Cenários de falha: <o que pode dar errado>
  - Sugestão de testes: <unit / integration / security / etc>

- [ ] **`<comp-2>`** — Score: 18
  - ...

## Bucket 🟡 IMPORTANTE (score 10-17)

Atacar SEGUNDO.

- [ ] `<comp-N>` — Score: <X>
- [ ] ...

## Bucket 🟢 MODERADO (score 4-9)

Atacar conforme capacity disponível.

- [ ] ...

## Bucket ⚪ BAIXA (score 1-3)

Pode esperar. Documentar como conhecido.

- [ ] ...

---

## Histórico de risco (re-avaliações)

| Data | Componente | Score anterior | Score novo | Razão da mudança |
|------|------------|----------------|------------|------------------|
| <data> | `<comp>` | 18 | 27 | Migration recente subiu probabilidade |

---

## Próximo passo

→ Etapa 3 (TEST INVENTORY): para cada componente, definir QUE testes devem existir

→ Output: `./.claude/akita/audits/TEST_PLAN.md`
