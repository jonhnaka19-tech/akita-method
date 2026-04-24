---
name: akita-core-debt
description: Tech debt discipline (D1-D2) — track in 3 dimensions (test/security/scalability), pay incrementally.
type: core
severity: MUST
applies_when:
  paths:
    - "**/*"
  events: [scope-cut, sprint-planning, pr-review, story-close]
  keywords: ["vou cortar", "deixar pra depois", "MVP first", "simplificar agora", "TODO", "FIXME", "HACK", "XXX"]
references:
  master_guide: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md
  section: "Parte 2, Sub-bloco A.4"
  principles: [D1, D2]
version: 2.0.0
---

# Akita Core — Technical Debt Discipline

Débito técnico não é "código feio". É dívida em **3 dimensões mensuráveis** que se paga ou se quebra. Tratar como bet financeiro: estatisticamente, não pagar perde.

**Mantra:** *"Não assuma a porra da dívida técnica."*

---

## D1 — Débito tem 3 dimensões: testes + segurança + escalabilidade [MUST]

**TRIGGER:**
- Planejamento de feature
- Decisão de cortar escopo ("vou deixar X pra depois")
- Acceptance de PR
- Fim de sprint
- Story close
- Detecção de TODO/FIXME/HACK no código

**REQUIRED ACTION:**

1. **Manter `./.claude/akita/debt-ledger.md`** com 3 categorias:

```markdown
# Debt Ledger

## Test Debt
- [ ] [TEST-001] Componente CheckoutService sem testes
       Criticidade: ALTA | Prazo: 2026-05 | PR: #123
- [x] [TEST-002] Resolvido em PR #128 (2026-04-15)

## Security Debt
- [ ] [SEC-001] Endpoint /api/exports sem rate limit
       Risco: MÉDIO | Plano: configurar Cloudflare rule
- [ ] [SEC-002] Logs com PII em /api/users
       Risco: ALTO | Prazo URGENTE | Owner: @dev

## Scalability Debt
- [ ] [PERF-001] Query getUserOrders faz N+1
       Impacto: latência 2s+ com 100 orders | Plano: includes/joins
- [ ] [PERF-002] Listagem /admin/users sem paginação
       Impacto: timeout com 50k+ users
```

2. **Toda decisão de "cortar para entregar" REGISTRA débito** na categoria correta — não acumula invisível

3. **Toda sprint reserva % de capacity para débito** (sugerido: 20%)

4. **Débito ALTA prioridade vira BLOCKER** de novas features na mesma área:
   - Não adicionar feature em CheckoutService se há TEST-001 pendente
   - Não fazer deploy se há SEC-002 ALTO pendente

5. **Naming convention:**
   - Test debt: `TEST-NNN`
   - Security debt: `SEC-NNN`
   - Scalability debt: `PERF-NNN`
   - Cada item: criticidade (BAIXA/MÉDIA/ALTA), risco/impacto, plano de pagamento

**BLOCK / REJECT IF:**
- "Vou anotar mentalmente"
- Tratar débito só como "código feio" / refactoring estético
- Débito invisível (não documentado)
- Adicionar feature em código com débito de teste sem pagar primeiro
- Acumular débito de segurança "porque ninguém atacou ainda"

**ANTI-PATTERN:**
- ❌ TODOs proliferando no código sem ledger
- ❌ "Refactor backlog" genérico (sem categoria nem critério)
- ❌ Débito tratado como "trabalho do futuro alguém"
- ❌ "Vamos focar em entregar features, débito vê depois" → vira black hole

---

## D2 — Pagar débito acumulado: 2 → testa → 3 → testa os 3 [SHOULD]

**TRIGGER:**
- Sprint reservada para débito
- Capacity recorrente alocada
- Output de T6 (TEST_BACKLOG.md) pronto para execução
- Comando `/akita:pay-debt [n]` invocado

**REQUIRED ACTION — protocolo iterativo:**

```
PASSO 1
  → Pegar TOP 2 itens do TEST_BACKLOG (ou debt-ledger ordenado por prioridade)
  → Implementar testes/fixes para os DOIS juntos
  → Rodar suíte completa (T1)
  → Verde? Commit. Vermelho? Investigar e consertar.
  → Atualizar TEST_BACKLOG marcando os 2 como ✅

PASSO 2
  → Pegar PRÓXIMO 1 item (3º total)
  → Implementar
  → Rodar suíte completa COM os 2 anteriores + o novo
  → Verde? Commit. Vermelho? Investigar (geralmente regressão entre componentes)
  → Atualizar TEST_BACKLOG

PASSO N
  → Continuar incrementalmente
  → Cada novo passo testa contra TUDO que já existe
  → Bugs aparecem nas integrações entre componentes — esse é o ponto

STOP CONDITION
  → BACKLOG vazio (raro) OU
  → Risco residual aceitável documentado OU
  → Capacity da sprint esgotada
```

**Slash command:** `/akita:pay-debt [n]` — orquestra N iterações.

**BLOCK / REJECT IF:**
- Tentar testar tudo de uma vez (Big Bang)
- Adicionar 10 testes sem rodar a suíte entre eles
- Pular o passo de "testar contra os anteriores"
- Marcar como ✅ sem realmente passar verde
- Pular itens "porque são chatos" (priorizar por interesse vs risco)

**ANTI-PATTERN:**
- ❌ "Vou escrever 50 testes hoje e rodar tudo no final"
- ❌ Pegar item 5 antes de finalizar 1-4
- ❌ Marcar ✅ porque "deveria passar"

---

## Princípios de priorização (para o ledger)

Quando ordenar itens de débito, usar score:

```
Score = Criticidade × Probabilidade × Blast Radius

Criticidade:
  ALTA   = afeta dinheiro / dados pessoais / segurança / disponibilidade core
  MÉDIA  = afeta UX / performance / convenience features
  BAIXA  = afeta dev experience / cosmetics

Probabilidade:
  ALTA   = mudou recentemente / é tocado frequentemente / é complexo
  MÉDIA  = mudança ocasional / complexidade média
  BAIXA  = código estável há tempo / mudanças raras

Blast Radius:
  ALTA   = muitos componentes dependem dele
  MÉDIA  = poucos dependentes
  BAIXA  = isolado
```

Pareto: top 20% do score cobre 80% do risco real. Atacar top primeiro.

---

## Origem da maioria dos débitos (anti-patterns culturais)

| Origem | Resultado | Correção |
|--------|-----------|----------|
| Deadline apertado → cortar testes | Test debt | D1 registra; sprint próxima paga |
| "MVP first" mal interpretado | Skip security | S1-S5 obrigatórios mesmo em MVP |
| "Funciona local, depois escala" | Scalability debt | E2 obrigatório (volume real em testes) |
| Cliente exige feature urgente | Feature débito-driven | D1 tornar visível ao cliente |
| Refactor adiado N vezes | Code debt acumulado | Pareto + D2 incremental |

---

## Tabela de hooks

| Hook | Evento | Princípio |
|------|--------|-----------|
| `akita-bug-protocol.sh` | UserPromptSubmit(`vou cortar\|deixar pra depois`) | D1 (exige registro no ledger) |
| `akita-coverage-watch.sh` | PostToolUse(Edit) com TODO/FIXME novo | D1 (sugere registro) |

---

## Decision tree

```
Você está prestes a cortar escopo / pular algo?
│
├── É realmente cortável (feature opcional)?
│   ├── SIM → cortar limpo, sem débito
│   └── NÃO ↓
│
├── Vai virar débito?
│   ├── SIM → registrar no ledger ANTES de cortar
│   │       categorizar: TEST / SEC / PERF
│   │       definir criticidade e prazo
│   └── NÃO → não é débito, é decisão arquitetural (documentar em ADR)
│
└── Vai pagar quando?
    ├── Próxima sprint → marcar prazo
    ├── "Algum dia" → re-avaliar criticidade (provavelmente ALTA)
    └── Nunca → assumir explicitamente (escrever em CONFIG)
```

---

## Reference

- `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md`, **Parte 2, Sub-bloco A.4** (D1, D2)
- Apêndice A (citações literais)
