# Test Plan

> Output da T6 Etapa 3 (TEST INVENTORY)
> Gerado por: `/akita:audit`
> Baseado em: RISK_MATRIX.md
> Última atualização: <DATA>

## Tipos de testes (referência rápida)

| Tipo | Quando aplicar |
|------|----------------|
| **Unit** | Sempre (lógica isolada) |
| **Integration** | Componente integra com outros serviços/DB/APIs |
| **Security** | Componente lida com input/auth/PII (S1-S5) |
| **Smoke + Spider** | Componente recebe input externo (T4) |
| **Boundary** | Componente tem lógica condicional/aritmética (T5) |
| **Regression** | Componente tem histórico de bugs (verificar issues/git log) |
| **Performance** | Componente toca DB/listas/processamento em lote (E2) |

---

## 🔴 CRÍTICO — Plano detalhado

### `<comp-1>` (Score 27)

**Cobertura atual:** <X% / sem testes>
**Cobertura alvo:** 95%+

**Testes a criar:**

#### Unit
- [ ] `should_<expected_behavior_1>`
  - Cenário: <descrição>
  - Input: <exemplos>
  - Expected: <output>

- [ ] `should_<expected_behavior_2>`
  - ...

#### Integration
- [ ] `should_integrate_with_<dependency>_correctly`
  - Cenário: <descrição>
  - Setup: <fixtures necessárias>

#### Security (S1-S5)
- [ ] `should_reject_sql_injection_in_<field>` (S2)
- [ ] `should_reject_xss_payload_in_<field>` (S2)
- [ ] `should_reject_prompt_injection_when_passing_to_llm` (S2)
- [ ] `should_enforce_rate_limit_on_<endpoint>` (S3)
- [ ] `should_redact_pii_from_logs` (S4)

#### Smoke + Spider/Fuzz (T4)
- [ ] `should_handle_empty_input`
- [ ] `should_handle_huge_input_10mb`
- [ ] `should_handle_unicode_emoji_rtl`
- [ ] `should_handle_null_undefined_nan`
- [ ] `should_handle_wrong_type`

#### Boundary (T5)
- [ ] `should_handle_minimum_value` (zero, MIN_INT, etc.)
- [ ] `should_handle_value_exactly_at_threshold` (off-by-one)
- [ ] `should_handle_maximum_value` (MAX_INT, overflow)
- [ ] `should_handle_negative_values`

#### Regression (T3)
- [ ] `regression_<incident-id>_<short-desc>` — para cada bug histórico conhecido

#### Performance (E2 — quando aplicável)
- [ ] `should_handle_1000_records_in_under_500ms`
- [ ] `should_not_have_n_plus_1_queries`
- [ ] `should_paginate_correctly_with_100k_records`

---

### `<comp-2>` (Score 18)

[Repetir estrutura]

---

## 🟡 IMPORTANTE — Plano

### `<comp-N>` (Score <X>)

[Repetir estrutura — pode ser mais conciso]

---

## 🟢 MODERADO — Plano

[Apenas listar testes essenciais]

---

## ⚪ BAIXA — Plano

[Skip ou apenas Unit básico]

---

## Sumário

- **Total de testes a criar**: <N>
  - Unit: <n>
  - Integration: <n>
  - Security: <n>
  - Smoke/Spider: <n>
  - Boundary: <n>
  - Regression: <n>
  - Performance: <n>

- **Esforço estimado**: <X> pomodoros / <Y> dias

---

## Próximo passo

→ Etapa 4 (PRIORITIZAÇÃO): ordenar testes em backlog executável (Pareto)

→ Output: `./.claude/akita/audits/TEST_BACKLOG.md`
