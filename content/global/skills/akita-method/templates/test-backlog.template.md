# Test Backlog

> Output da T6 Etapa 4 (PRIORITIZAÇÃO PARETO)
> Gerado por: `/akita:audit`
> Executado por: `/akita:pay-debt N` (D2 protocol)
> Última atualização: <DATA>

## Ordem de execução (top-down)

Ataque os items do TOPO primeiro. Cada item resolvido marca `[x]` e referencia o PR/commit.

---

## 🔴 TOP PRIORITY — Pareto 20% (cobre 80% do risco)

- [ ] **TB-001** — `<comp>.<feature>` — Unit + Boundary + Security
  - Fonte: TEST_PLAN.md, comp-1
  - Score: 27
  - Esforço estimado: 2 pomodoros
  - Tipo: Unit, Boundary (T5), Security (S2)

- [ ] **TB-002** — `<comp>.<feature>` — Integration + Regression
  - Fonte: TEST_PLAN.md, comp-2
  - Score: 18
  - Esforço estimado: 3 pomodoros
  - Tipo: Integration, Regression (T3) referencia INC-XXXX

- [ ] **TB-003** — `<comp>.<feature>` — Smoke + Spider (T4)
  - Fonte: TEST_PLAN.md, comp-3
  - Score: 18
  - Esforço estimado: 1 pomodoro

- [ ] **TB-004** — ...

- [ ] **TB-005** — ...

---

## 🟡 MEDIUM PRIORITY

- [ ] **TB-006** — `<comp>.<feature>` — <tipos>
- [ ] **TB-007** — ...
- [ ] **TB-008** — ...
- [ ] ...

---

## 🟢 LOW PRIORITY (atacar quando top está verde)

- [ ] **TB-NNN** — ...

---

## ✅ COMPLETED (histórico)

Items resolvidos via `/akita:pay-debt`:

- [x] **TB-XXX** — `<comp>.<feature>` — <tipos>
  - Resolvido em: PR #<N> / commit `<hash>` / data <data>
  - Tempo real: <X pomodoros>
  - Notas: <opcional — bugs encontrados durante implementação?>

---

## 🚫 BLOCKED (precisam decisão/refactor)

Items que durante execução revelaram problema arquitetural ou bloqueio:

- [ ] **TB-YYY** — ...
  - Bloqueado em: <data>
  - Razão: <descrição>
  - Plano: <refactor / decisão de produto / aguardar XYZ>

---

## Estatísticas

- **Total de items**: <N>
- **Resolvidos**: <X> (<X/N %>)
- **Pendentes**: <Y>
- **Bloqueados**: <Z>
- **Sessions de pay-debt executadas**: <K>
- **Esforço acumulado**: <horas>
- **Bugs encontrados durante audit/execution**: <M>
  (Cada bug encontrado vira regression test — T3)

---

## Próxima sessão sugerida

Pegar items: **TB-001 e TB-002** (top prioridade restante)
Executar via: `/akita:pay-debt 2`

---

## Notas operacionais (D2)

> Lembrete do protocolo D2:
> 1. Pegar TOP 2 items
> 2. Implementar testes para AMBOS juntos
> 3. Rodar suíte completa (não subset)
> 4. Verde? Commit conjunto. Vermelho? Investigar.
> 5. Próximo: pegar 1 item adicional, testar contra 2+1, etc.
> 6. Bugs revelados nas integrações = aprendizado real.

> NUNCA: tentar fazer 10 items de uma vez sem rodar a suíte entre eles.
