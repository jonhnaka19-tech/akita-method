# Akita Method — Decision Trees

Árvores de decisão para situações comuns. Use quando precisar decidir rapidamente que princípio aplicar.

---

## DT-1: Que princípio aplicar agora?

```
O que você está fazendo?
│
├── Iniciando projeto novo
│   ├── Pessoal/spike → SU5 (ideia.md) + T7 mínimo
│   └── Cliente/produto → Spec Pipeline (AIOX/BMAD) + T7 desde início
│
├── Trabalhando em projeto existente
│   ├── 1ª vez nele
│   │   ├── Tem cobertura de testes?
│   │   │   ├── NÃO → T6 (audit) PRIMEIRO
│   │   │   └── SIM ↓
│   │   └── Tem CI configurada?
│   │       ├── NÃO → T7 (setup-suite) PRIMEIRO
│   │       └── SIM ↓
│   │
│   ├── Implementando feature
│   │   → T2 (test first) + T1 (suíte) + SU4 (atomic commits)
│   │
│   ├── Consertando bug em produção
│   │   → T3 (regression test) — OBRIGATÓRIO
│   │
│   ├── Refactor
│   │   → SU4 (incremental) + T1 entre cada passo
│   │
│   ├── Pagando débito
│   │   → D2 (paga incremental) + /akita:pay-debt
│   │
│   └── Pre-deploy
│       → T7 nível 3 + SU1 (cross-review) + S5 (camadas)
│
├── Lidando com input externo
│   → S1 (todo input perigoso) + S2 (6 vetores) + T4 (fuzz)
│
├── Lidando com sessão/auth
│   → S2 vetor 4 (CSRF token) + vetor 5 (cookies seguros) + vetor 6 (replay/idempotency)
│
├── Armazenando senhas
│   → S6 (Argon2/bcrypt/scrypt + salt único)
│
├── Escolhendo primitiva criptográfica
│   → S7 (decision matrix — não use MD5/Math.random/Base64 como crypto)
│
├── Configurando endpoint na internet
│   → S8 (TLS obrigatório) + S3 (rate limit) + S5 (camadas)
│
├── Decisão arquitetural
│   ├── Quer adotar microservices/k8s/event sourcing?
│   │   → E1 (você não é Netflix) — questione números reais
│   ├── Vai expor endpoint público?
│   │   → S3 (rate limit) + S5 (camadas) + S8 (TLS)
│   └── Vai armazenar PII?
│       → S4 (data inventory) — desde o primeiro commit
│
└── Aprendendo / explorando
    → F2 + F3 (aprendizado deliberado, jeito melhor)
```

---

## DT-2: Standalone vs framework integration?

```
Você usa AIOX/BMAD?
│
├── NÃO → standalone mode
│   → Akita roda em hooks universais (git, edit, prompt)
│   → Sem configuração adicional
│
├── SIM, AIOX
│   → Installer detecta .aiox-core/
│   → Aplica integration map (Parte 6.2 do guide)
│   → Workflows AIOX naturalmente disparam Akita via hooks
│   → Você usa AIOX normalmente; Akita está embedded
│
└── SIM, BMAD
    → Installer detecta .bmad/
    → Aplica integration map (Parte 6.3 do guide)
    → Mesmo padrão do AIOX
```

---

## DT-3: Spec Pipeline vs Akita Quick Path?

```
Que tipo de projeto?
│
├── Pessoal / aprendizado / hobby
│   → /akita:plan (ideia.md) — SU5
│
├── Spike / protótipo / prova de conceito (>1 semana descartável)
│   → /akita:plan (ideia.md) — SU5
│
├── Feature pequena dentro de produto existente
│   ├── Story do PO/SM existe?
│   │   ├── SIM → seguir story (sem novo spec)
│   │   └── NÃO → /akita:plan ou story direto
│
├── Feature complexa em produto
│   → AIOX Spec Pipeline (6 fases)
│
└── Sistema novo de cliente / projeto de produção
    → AIOX Spec Pipeline COMPLETO + T7 desde dia 1
```

---

## DT-4: Bloqueio do hook — o que fazer?

```
Hook está bloqueando algo?
│
├── Princípio MUST está bloqueando
│   ├── É falso positivo (configuração errada)?
│   │   → /akita:doctor + ajustar configuração
│   │
│   ├── Princípio é incorreto para este contexto?
│   │   → Override em ./.claude/akita/CONFIG.yaml
│   │   → Documentar razão (será revisado em audit)
│   │
│   └── Você está cortando caminho conscientemente?
│       → STOP. Re-leia o princípio.
│       → Se ainda quer cortar:
│         export AKITA_SKIP_<HOOK>="<razão clara>"
│       → Vai pro skip-log.md (auditoria futura)
│
└── Princípio SHOULD está bloqueando?
    → Mais flexível. Avalie trade-off.
    → Override mais aceitável, mas documente.
```

---

## DT-5: Bug encontrado — como tratar?

```
Onde foi encontrado?
│
├── Em produção (incident report, log, user report)
│   → T3 OBRIGATÓRIO
│   1. Identificar incident-id
│   2. Criar regression test que reproduz
│   3. Verificar que falha
│   4. Implementar fix
│   5. Verificar que passa
│   6. Commit conjunto
│
├── Em desenvolvimento (você descobriu antes de subir)
│   → T2 (já estava no protocolo) + nova test case
│   → Não precisa marcar como regression
│
├── Em revisão (cross-review SU1 ou colega encontrou)
│   → Documenta no PR
│   → Aplica T2 + T5 (boundary tests)
│
└── Em audit (T6 ou refactor)
    → Adiciona ao TEST_BACKLOG (D1)
    → Paga via D2 (incremental)
```

---

## DT-6: LLM travada / patinando — quando trocar?

```
Quantas iterações sem progresso?
│
├── 1ª tentativa frustrada
│   → Aplicar F4 (revisar prompt, dar mais contexto)
│
├── 2ª tentativa
│   → Aplicar F4 novamente (prompt é a fonte)
│   → Tentar approach diferente
│
├── 3ª tentativa (mesmo arquivo, mesmo erro)
│   → Aplicar SU8 (cross-LLM continuity)
│   → Trocar LLM (Cloud → Codex, ou vice-versa)
│   → Salvar contexto antes
│
└── Persiste em ambas LLMs
    → Aplicar F2 ("será que não tem jeito melhor?")
    → Pode ser problema arquitetural, não de implementação
    → Considere reescrever spec ou abordar diferente
```

---

## DT-7: Adicionar feature em código com débito

```
Componente que vai mexer tem débito de teste/segurança?
│
├── Tem débito SEC ALTA pendente?
│   → BLOCK feature. Pague débito SEC primeiro (D1).
│
├── Tem débito TEST mas não SEC ALTA?
│   ├── Feature é trivial e não toca lógica do componente?
│   │   → Pode prosseguir, mas adicione ao backlog (D1)
│   │
│   └── Feature toca lógica do componente?
│       → Pague débito de teste DAQUELA área primeiro
│       → /akita:pay-debt 2-3 (componentes específicos)
│       → Depois implemente feature com T2
│
└── Sem débito conhecido
    → T2 + T1 + SU4 normalmente
```

---

## DT-8: É hora de cross-review (SU1)?

```
Está prestes a fazer merge ou deploy?
│
├── Última cross-review há quanto tempo?
│   ├── < 7 dias → ok (a menos que mudanças muito sensíveis)
│   ├── 7-30 dias → considerar /akita:cross-review
│   └── > 30 dias → /akita:cross-review obrigatório
│
├── Mudanças tocam:
│   ├── Auth/auth/RBAC → cross-review obrigatório
│   ├── Payment/billing → cross-review obrigatório
│   ├── PII handling → cross-review obrigatório
│   ├── Migrations → cross-review obrigatório
│   └── UI cosmetics → opcional
│
└── Hook automático detecta `gh pr create`?
    → Roda cross-review automaticamente
    → Você só revisa o output
```

---

## DT-9: Override de hook — quando é aceitável?

```
Você quer usar AKITA_SKIP_<HOOK>?
│
├── É emergência real (incidente, hotfix urgente)?
│   ├── SIM
│   │   → Override aceitável com formato:
│   │     AKITA_SKIP_<HOOK>="incident-id:descrição"
│   │   → Loga em skip-log.md
│   │   → Faça follow-up: corrigir débito gerado em até 24h
│   │
│   └── NÃO ↓
│
├── É trabalho de aprendizado / experimentação local?
│   ├── SIM
│   │   → Override aceitável (ambiente isolado)
│   │   → Mas considere: você está aprendendo o anti-pattern?
│   │   → Skip frequente = sinal de problema cultural
│   │
│   └── NÃO ↓
│
└── É "só quero entregar mais rápido"?
    → NÃO faça override
    → "Não assuma a porra da dívida técnica."
    → Conserte o root cause em vez de bypass
```

---

## DT-10: Quando sugerir T6 audit?

```
Qual é o estado do projeto atual?
│
├── Greenfield (sem código ainda)
│   → T6 não se aplica
│   → Direto para T7 setup
│
├── Brownfield COM cobertura de testes (>70%)
│   ├── Audit recente (<90 dias)?
│   │   ├── SIM → não precisa
│   │   └── NÃO → considerar refresh do audit
│
└── Brownfield SEM ou COM POUCA cobertura (<70%)
    → T6 OBRIGATÓRIO antes de novas features
    → /akita:audit
    → Output gera TEST_BACKLOG → executar via D2
```

---

## Quick reference summary

| Situação | Princípios primários | Comando |
|----------|---------------------|---------|
| Novo projeto | T7, S8, SU6, SU5 ou Spec | `/akita:setup-suite`, `/akita:plan` |
| Brownfield 1ª vez | T6 → T7 → S8 | `/akita:audit`, `/akita:setup-suite` |
| Feature normal | T2, T1, SU4 | (auto via hooks) |
| Bug fix | T3 | (auto via hook bug-protocol) |
| Pre-deploy | T7 N3, SU1, S5, S8 | `/akita:cross-review` |
| Input handling | S1, S2 (6 vetores), T4 | (rules ativas) |
| Sessão / auth | S2 v4-v6, S6 | (rules ativas) |
| Armazenar senha | S6 (Argon2/bcrypt) | (rules ativas) |
| Escolher primitiva crypto | S7 (decision matrix) | (rules ativas) |
| TLS / HTTPS setup | S8 | (manual + S3 + S5) |
| Decisão arquitetural | E1, S5 | (rules ativas) |
| Travamento de LLM | SU8, F2 | (manual) |
| Débito acumulado | D1, D2 | `/akita:pay-debt` |
| Sessão difícil | SU3 | `/akita:extract-skill` |
| Diagnóstico | meta | `/akita:doctor`, `/akita:status` |
