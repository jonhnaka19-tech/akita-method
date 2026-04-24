# Changelog

Todos os releases do Akita Method package.

## [2.1.0] — 2026-04-24

### Origem
Repositório [`edno2819/Criptografia-Resumo-Fabio-Akita`](https://github.com/edno2819/Criptografia-Resumo-Fabio-Akita) — síntese de 2 vídeos do Akita sobre criptografia/segurança no desenvolvimento de software:
- [Vídeo 1 — Criptografia](https://www.youtube.com/watch?v=CcU5Kc_FN_4)
- [Vídeo 2 — Segurança](https://www.youtube.com/watch?v=HCHqtpipwu4)

### Adicionados (NEW — 3 princípios novos + 1 expandido)

**Segurança expandida:**

| Tipo | ID | Descrição |
|------|-----|-----------|
| EXPANDED | S2 | De 3 → 6 vetores: adicionados CSRF + Session Hijacking + Replay Attacks |
| NEW | S6 | Password storage discipline (Argon2/bcrypt/scrypt — memory-hard hashing) |
| NEW | S7 | Cryptographic primitive selection (decision matrix — qual primitiva para qual problema) |
| NEW | S8 | TLS/HTTPS obrigatório em produção |

### Resultado
- **Antes (v2.0):** 29 princípios (5 segurança)
- **Depois (v2.1):** 32 princípios (8 segurança)

### Conteúdo filtrado (não adicionado por ser informativo demais)
- Mecânica interna de hash (paradoxo do aniversário, processo de hashing)
- Comparativo de hardware de mining (Antminer vs Intel ASIC)
- Detalhes de DES/3DES/Blowfish/Twofish (histórico)
- Internals de Diffie-Hellman / RSA / STS protocol
- CA mechanics (basta "use cert real")
- Intel SGX detalhes (niche)

### Crédito
- **Conteúdo original:** Fábio Akita (akitaonrails.com / @akitaonrails)
- **Síntese dos vídeos:** edno2819 (https://github.com/edno2819)
- **Curadoria e integração:** Jonh Wilian (filtragem por aplicabilidade prática)

---

## [2.0.0] — 2026-04-23

### Adicionados (NEW — 21 princípios novos)

**Testes:**
- T3 — Bug → teste de regressão referenciando incidente
- T4 — Smoke + Spider/Fuzz testing
- T5 — Bug sintaxe vs lógica (boundaries)
- T6 — Auditoria diagnóstica brownfield
- T7 — Suíte como guardião contínuo

**Segurança:**
- S1 — Todo input é perigoso
- S2 — Defesa em 3 vetores (SQL+HTML+Prompt)
- S3 — Rate limiting + Cloudflare
- S4 — LGPD desde o início
- S5 — Segurança em camadas

**Escalabilidade:**
- E1 — Você não é a Netflix
- E2 — Volume real em testes

**Débito técnico:**
- D1 — Débito em 3 dimensões (TEST+SEC+PERF)

**Suporte operacional:**
- SU2 — AI Jail (YOLO em container)
- SU3 — Skills como reuso
- SU5 — Akita Quick Path (`ideia.md`)
- SU8 — Cross-LLM continuity
- SU9 — Responsabilidade do output

**Filosofia:**
- F2 — Será que não tem jeito melhor?
- F3 — Aprendizado deliberado
- F4 — Comunicação meta

### Expandidos (v1+NEW — 8 princípios)

- T1 — Suíte antes de declarar terminado: agora com hook enforcement
- T2 — Feature + teste atômico: agora com hook PostEdit
- D2 — Pagar débito incremental: agora com workflow YAML executável
- SU1 — Cross-LLM review: agora com hook automático
- SU4 — Jack o estripador: promovido a princípio operacional MUST
- SU6 — CLAUDE.md persistente: detalhamento completo de conteúdo
- SU7 — Documentação subproduto: enforcement via PR template
- F1 — Software é argila: operacionalizado (não só citação)

### Mecanismos novos

- **Auto-enforcement via 7 hooks** (Bash) registrados em settings.json
- **Distribuição modular**: 6 rules separadas por domínio (vs 1 monolítica em v1)
- **Adapters por framework**: standalone, AIOX, BMAD, extending
- **5 templates** para outputs versionados (component-map, risk-matrix, test-plan, test-backlog, data-inventory)
- **9 slash commands** (uso ocasional, dia-a-dia roda nos hooks)
- **Skill carregável** em `~/.claude/skills/akita-method/`
- **Installer multi-plataforma** (Bash + PowerShell)
- **Doctor command** para diagnóstico (`/akita:doctor`)

### Conflitos resolvidos

- **Spec Pipeline (AIOX) vs `ideia.md` (Akita)** → coexistência via SU5

### Removidos

Princípios filtrados como "informativos" (não acionáveis):
- Anatomia técnica (modelo/harness/agente/skill/memória/continuidade)
- "Tudo é prompt"
- Tier ranking de modelos (Opus 4.6 / GPT 5.4 / GLM 5.1)
- Modelos destilados ("sabor Opus")
- Plano Max 20x ($200)
- OpenRouter
- Ranking de carreira (sênior estagnado, júnior moderno)
- Stack de hardware pessoal

### Breaking changes

Nenhum. v2 é backward-compatible com v1.

### Migration

```bash
bash install/install.sh
# Installer detecta v1, faz backup, aplica v2
/akita:doctor
```

---

## [1.0.0] — 2026-03-07

### Adicionados

- 10 princípios fundamentais
- TDD-first enforcement
- Anti-patterns sistemáticos da IA documentados
- Hierarquia de testes (7 camadas, simplificada)
- Aplicações para usuários não-técnicos
- XP practices em contexto AIOX

### Distribuição
- Documento único: `AKITA-INTEGRATION-GUIDE.md`
- Squad de 6 agentes: `akita-method-squad.md`

### Origem
- 22 artigos blog akitaonrails.com
- 37 dias de imersão documentada
- 650+ commits, ~144k linhas, ~10 projetos open source

---

## Roadmap

### v2.1 (planejada)
- Adapter para GSD (Get Shit Done)
- Adapter para Specify (GitHub spec-kit)
- Métricas Akita (`/akita:metrics`)
- Plugin VSCode (visual indicator de health)

### v2.2 (planejada)
- Suporte multi-repo (monorepo)
- Cross-language test detection refinada
- Integration com GitHub Issues para auto-criar regression tests

### v3.0 (longo prazo)
- Re-extração pós-2026 conforme novos materiais Akita
- Possível incorporação de princípios complementares (em camadas separadas)
- Mecanismo de "perfis" (strict / pragmatic / beginner)
