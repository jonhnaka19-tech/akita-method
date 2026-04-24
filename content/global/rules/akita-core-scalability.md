---
name: akita-core-scalability
description: Scalability discipline (E1-E2) — anti-overengineering, "you're not Netflix", test with realistic volume.
type: core
severity: MUST
applies_when:
  paths:
    - "src/**/*"
    - "lib/**/*"
    - "**/*.{js,ts,py,rb,go,java,cs}"
    - "docker-compose*.{yml,yaml}"
    - "kubernetes/**"
    - "k8s/**"
    - "**/*.{tf,tfvars}"
    - "infra/**"
  events: [architecture-decision, db-query, listing-feature, batch-processing]
  keywords: [microservices, kubernetes, k8s, "event sourcing", cqrs, "service mesh", graphql, federation, "domain driven", saga]
references:
  master_guide: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md
  section: "Parte 2, Sub-bloco A.3"
  principles: [E1, E2]
version: 2.0.0
---

# Akita Core — Scalability Discipline

Complexidade arquitetural deve ser proporcional ao problema real, não ao problema imaginado. **Você não é a Netflix.** Performance se prova com volume realista, não com 10 linhas no SQLite local.

**Mantra:** *"Se você tiver um bilhão de dólares para gastar, você faz. Se não tem, você não faz."*

---

## E1 — "Você não é a Netflix" — anti-overengineering [MUST]

**TRIGGER:** Você está propondo (ou avaliando proposta de) arquitetura "enterprise grade" para projeto pequeno:

- Microservices para sistema de 5 endpoints
- Kubernetes para 10 usuários
- Event sourcing + CQRS para CRUD simples
- GraphQL Federation para single team
- Service mesh para 3 serviços
- Múltiplos databases especializados sem demanda real
- Saga pattern para 2 operações atômicas
- DDD bounded contexts para domínio simples

**REQUIRED ACTION:**

1. **BLOCK** proposta arquitetural complexa
2. PERGUNTAR ao humano antes de implementar:
   - "Quantos usuários simultâneos esperados em 6 meses?"
   - "Quantas requisições por segundo no pico?"
   - "Qual SLA real (não aspiracional)?"
   - "Quantos engenheiros vão manter isso?"
   - "Qual problema concreto essa complexidade resolve?"

3. **Calcular complexidade mínima necessária** para os números reais

4. **Default a:**
   - Monolito + DB único + deploy simples
   - SQLite ou Postgres (não 5 databases especializados)
   - Síncrono antes de async
   - REST antes de GraphQL
   - Process único antes de microservices

5. **Documentar evolução planejada com gatilhos de NÚMERO** (não datas):
   - "Quando passar de X RPS, considerar Y"
   - "Quando passar de Z usuários simultâneos, considerar W"

**BLOCK / REJECT IF:**
- "Vamos fazer microservices desde o início para escalar depois"
- Adotar stack do Google/Netflix/Uber sem ter problema deles
- Complexidade "porque é boa prática"
- Resume-driven development (escolher tech para CV)
- "Cloud-native" como objetivo em si

**ANTI-PATTERN:**
- ❌ Kubernetes para hello-world
- ❌ Event sourcing para wishlist de e-commerce
- ❌ GraphQL para 3 endpoints
- ❌ Microservices "porque a Amazon faz"

**Lembrete:** Netflix faz palestra técnica. Empresa de 10 devs vê e copia. Filho, **você não é a Netflix.** Não tem 1 bilhão de assinantes. Não precisa daquela complexidade.

---

## E2 — Teste com volume real, não com 10 linhas [MUST]

**TRIGGER:** Feature que toca:
- Banco de dados (queries, migrations, joins)
- Listas/grids no frontend
- Processamento em lote
- Algoritmos com loops aninhados
- Importação/exportação
- Pesquisa/busca
- Agregações/relatórios

**REQUIRED ACTION:**

1. Para cada feature de listagem/processamento, criar teste com dataset realista:
   - **Mínimo:** 10x o esperado em produção
   - **Recomendado:** 100x
   - **Stress test:** 1000x para componentes críticos

2. **Medir tempo de execução em CI** (não só "passa/não passa"):
   - Estabelecer SLA: "essa query DEVE retornar em <500ms com 1M rows"
   - Falha de SLA = falha de teste (mesmo se output está correto)

3. **Tools recomendadas para gerar dados:**
   - JS/TS: `@faker-js/faker`
   - Python: `faker`, `factory_boy`
   - Ruby: `factory_bot`, `faker-ruby`
   - Go: `gofakeit`
   - Java: `JavaFaker`

4. **Para queries DB:** usar `EXPLAIN ANALYZE` em PR de migration; documentar plano de execução esperado

5. **Identificar e corrigir N+1 queries** — usar tooling (Bullet em Rails, sqlc-debug, query log) para detectar

**BLOCK / REJECT IF:**
- Teste com seed de 5-10 registros (insuficiente)
- "Funciona rápido na minha máquina" como prova de performance
- Sem index porque "a tabela é pequena"
- N+1 queries não detectadas
- Listas sem paginação (limit padrão obrigatório, ex: 50 itens)

**ANTI-PATTERN:**
- ❌ `factories.create_list(:user, 5)` para testar listagem
- ❌ "Não precisa de index, são poucos registros"
- ❌ `.all` ou `SELECT *` sem WHERE em endpoint público
- ❌ Loop em código fazendo query individual (`for user in users: query(user.id)`)
- ❌ Listagem sem paginação no backend

**Lembrete:** Mesmo código que roda em 1s na sua máquina vai levar 10 minutos em produção com 1M de rows. Diferença catastrófica em UX e billing.

---

## Padrões de detecção de over-engineering

| Sintoma | Diagnóstico | Correção |
|---------|-------------|----------|
| Mais arquivos de config que de código | Over-abstraction | Inline configs, simplificar |
| Padrões de design para cada classe | Pattern fetishism | Aceitar 3 linhas duplicadas > 1 abstração prematura |
| Microservices com 1 endpoint cada | Premature distribution | Voltar para monolito modular |
| Cache para query que roda 5x/dia | Premature optimization | Remover, medir antes |
| 5 níveis de herança | God class evolution | Composition over inheritance |
| Interface para 1 implementação | YAGNI violation | Concrete class direto |

---

## Decision tree para complexidade

```
Vai adicionar complexidade arquitetural?
│
├── Tem problema CONCRETO mensurado?
│   ├── NÃO → BLOCK. Volte e meça primeiro.
│   └── SIM ↓
│
├── Solução simples já foi tentada e falhou?
│   ├── NÃO → tentar primeiro. Documentar por que falhou.
│   └── SIM ↓
│
├── Tem capacidade operacional para manter?
│   ├── NÃO → escolher solução mais simples mesmo que sub-ótima
│   └── SIM ↓
│
└── Vai resolver MAIS do que cria de problema novo?
    ├── NÃO → BLOCK. Custo > benefício.
    └── SIM → implementar com data point de gatilho documentado
```

---

## Tabela de hooks

| Hook | Evento | Princípio |
|------|--------|-----------|
| `akita-coverage-watch.sh` | PostToolUse(Edit infra/) | E1 (alerta complexidade) |
| (UserPromptSubmit detection) | keywords arquiteturais | E1 (questiona necessidade) |

---

## Reference

- `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md`, **Parte 2, Sub-bloco A.3** (E1, E2)
- Apêndice A (citações literais)
