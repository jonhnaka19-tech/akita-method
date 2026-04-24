---
name: akita-method
description: Engineering-first AI development discipline (32 principles). Auto-loaded when user works on code. Covers TDD, security (8 principles inc. crypto), scalability, technical debt, operational support, philosophy. Framework-agnostic — works with AIOX, BMAD, or standalone.
trigger_conditions:
  keywords:
    - "Akita"
    - "akita method"
    - "TDD"
    - "test discipline"
    - "tech debt"
    - "regression test"
    - "security review"
    - "brownfield audit"
    - "password hashing"
    - "crypto"
    - "TLS"
    - "HTTPS"
  contexts:
    - code-modification
    - test-creation
    - architecture-decision
    - bug-fix
    - pre-deploy
    - security-design
    - debt-management
    - password-storage
    - session-management
    - crypto-decision
applies_to:
  - any project with source code
  - any framework (AIOX, BMAD, standalone)
  - any language (JS/TS, Python, Ruby, Go, Java, C#, Rust, etc.)
created: 2026-04-23
updated: 2026-04-24
version: 2.1.0
authority: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md
---

# Akita Method — Engineering-First AI Development

## Quando carregar esta skill

**Sempre.** Esta skill define disciplina de engenharia que se aplica a TODO trabalho de código. Os 6 arquivos em `~/.claude/rules/akita-*.md` são auto-carregados pelo Claude Code em todas as sessões. Esta skill complementa com **referências, templates, e workflows orquestrados**.

## O que esta skill provê

### 1. Acesso rápido aos 32 princípios

Quando o agente precisa lembrar do que um princípio significa, consultar:
- `reference/all-32-principles.md` — versão compacta de todos os 32
- `reference/source-quotes.md` — citações literais (podcast Flow + repo edno2819)
- `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md` — versão completa

### 2. Decision trees para situações comuns

`reference/decision-tree.md` orienta:
- Que princípio aplicar agora?
- Quando fazer override?
- Standalone vs framework integration?
- Quick path (`ideia.md`) vs Spec Pipeline?

### 3. Templates para outputs versionados

Quando workflows produzem documentos, usar templates em `templates/`:
- `component-map.template.md` — output de T6 etapa 1
- `risk-matrix.template.md` — output de T6 etapa 2
- `test-plan.template.md` — output de T6 etapa 3
- `test-backlog.template.md` — output de T6 etapa 4
- `data-inventory.template.md` — output de S4 (LGPD)

Padrão de uso:
```bash
# Copiar template para projeto
cp ~/.claude/skills/akita-method/templates/component-map.template.md \
   ./.claude/akita/audits/COMPONENT_MAP.md
# Editar com dados reais do projeto
```

### 4. Histórico e versionamento

`reference/changelog.md` documenta evolução da metodologia (v1 → v2 → v2.1). Útil quando perguntarem "por que esse princípio existe?" ou "isso é novo?"

## Princípios em uma página (cheat sheet)

```
🔴 CORE (19)
  Testes (T1-T7)
    T1 — suíte completa antes de declarar terminado [MUST]
    T2 — feature + teste como unidade atômica [MUST]
    T3 — bug fix → regression test referenciando incidente [MUST]
    T4 — smoke + spider/fuzz testing [SHOULD]
    T5 — bug sintaxe vs lógica (boundaries) [MUST]
    T6 — auditoria diagnóstica (brownfield) [MUST]
    T7 — suíte = persistente + automatizada + bloqueante [MUST]
  Segurança (S1-S8)
    S1 — todo input é perigoso [MUST]
    S2 — defesa em 6 vetores: SQL+HTML+Prompt+CSRF+Session+Replay [MUST]
    S3 — rate limiting + Cloudflare [SHOULD]
    S4 — LGPD desde o início [MUST]
    S5 — segurança em camadas [SHOULD]
    S6 — password storage discipline (Argon2/bcrypt/scrypt) [MUST] (NEW v2.1)
    S7 — crypto primitive selection (decision matrix) [MUST] (NEW v2.1)
    S8 — TLS/HTTPS obrigatório em produção [MUST] (NEW v2.1)
  Escalabilidade (E1-E2)
    E1 — você não é a Netflix [MUST]
    E2 — teste com volume real [MUST]
  Débito (D1-D2)
    D1 — débito em 3 dimensões [MUST]
    D2 — pagar incremental (2→testa→3→testa) [SHOULD]

🟡 SUPORTE (9)
    SU1 — cross-LLM review [MUST]
    SU2 — AI Jail (YOLO em container) [MUST]
    SU3 — skills como reuso [SHOULD]
    SU4 — Jack o estripador [MUST]
    SU5 — Akita Quick Path (ideia.md) [SHOULD]
    SU6 — CLAUDE.md persistente [MUST]
    SU7 — documentação como subproduto [SHOULD]
    SU8 — cross-LLM continuity [SHOULD]
    SU9 — responsabilidade do output é de quem usa [MUST]

🟢 FILOSOFIA (4)
    F1 — software é argila, não Lego [SHOULD]
    F2 — "será que não tem jeito melhor?" [SHOULD]
    F3 — aprendizado deliberado vs decoreba [SHOULD]
    F4 — comunicação meta (melhore seu texto) [MUST]
```

## Slash commands disponíveis

```
/akita:plan <desc>       SU5 — cria ideia.md (Quick Path)
/akita:audit             T6 — brownfield audit (5 etapas)
/akita:setup-suite       T7 — configura infraestrutura de testes
/akita:check             T1 — roda suíte manualmente
/akita:pay-debt [n]      D2 — paga N items do backlog
/akita:cross-review      SU1 — revisão com LLM diferente
/akita:extract-skill     SU3 — destila sessão em skill
/akita:status            meta — health do projeto
/akita:doctor            meta — diagnóstico de setup
```

## Hooks ativos (auto-enforcement)

```
git commit       → akita-precommit-gate.sh    (T1, T2)
git push         → akita-prepush-gate.sh      (T7 N2)
deploy           → akita-predeploy-gate.sh    (T7 N3)
edit src/        → akita-coverage-watch.sh    (T2 alerta)
prompt: "fix"    → akita-bug-protocol.sh      (T3 reminder)
prompt: "deploy" → akita-predeploy-checklist.sh (T7+S5)
SessionStart     → akita-doctor-quick.sh      (T6+T7+SU6)
```

## Princípio fundador

> *"AI does not hate discipline. AI hates mediocrity."*

A IA reflete quem você é. Bom engenheiro + IA = aceleração 10x. Engenheiro ruim + IA = 10x mais débito técnico produzido 10x mais rápido.

**Não cabe à IA "ser disciplinada por você". Cabe à você usar a IA com disciplina.**

## Coexistência com frameworks

| Framework | Como Akita coexiste |
|-----------|---------------------|
| Standalone | Hooks rodam direto em git/edit/prompt |
| AIOX | Adapter em `~/.claude/akita-method/adapters/aiox.adapter.md` |
| BMAD | Adapter em `~/.claude/akita-method/adapters/bmad.adapter.md` |
| Custom | Hooks universais funcionam — criar adapter doc se quiser explicitar |

Akita NUNCA modifica `.aiox-core/`, `.bmad/`, ou estruturas de outros frameworks. Sempre **read-only** sobre código alheio.

## Referência canônica

Para qualquer dúvida sobre comportamento esperado, fonte de verdade é:
- `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md`

Em caso de divergência entre rules / hooks / commands e o guide, **o guide prevalece** — corrigir os outros artefatos.
