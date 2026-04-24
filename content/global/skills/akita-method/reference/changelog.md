# Akita Method — Changelog

## v2.1.0 (2026-04-24) — Adições de criptografia/segurança

### Origem
Repositório `edno2819/Criptografia-Resumo-Fabio-Akita` — síntese de 2 vídeos do Akita sobre criptografia/segurança:
- [Vídeo 1](https://www.youtube.com/watch?v=CcU5Kc_FN_4)
- [Vídeo 2](https://www.youtube.com/watch?v=HCHqtpipwu4)

### Mudanças

| Tipo | ID | Descrição | Categoria |
|------|-----|-----------|-----------|
| EXPANDED | S2 | 3 → 6 vetores (+CSRF +Session Hijacking +Replay Attacks) | CORE |
| NEW | S6 | Password storage discipline (memory-hard hashing) | CORE |
| NEW | S7 | Cryptographic primitive selection (decision matrix) | CORE |
| NEW | S8 | TLS/HTTPS obrigatório em produção | CORE |

### Resultado
- **v2.0:** 29 princípios (5 segurança)
- **v2.1:** 32 princípios (8 segurança)

### Crédito
- Conteúdo original: Fábio Akita (akitaonrails.com)
- Síntese dos vídeos: edno2819
- Curadoria: Jonh Wilian

### Não adicionado (filtrado)
- Mecânica interna de hash (paradoxo do aniversário, processo)
- Comparativo hardware mining (Antminer vs Intel ASIC)
- Detalhes de DES/3DES/Blowfish/Twofish (histórico)
- Internals de Diffie-Hellman/RSA/STS
- Intel SGX detalhes (niche)

---

## v2.0.0 (2026-04-23)

### Origem
- **v1**: 22 artigos blog akitaonrails.com + 37 dias imersão (2026-02 a 2026-03)
- **v2 (NEW)**: Podcast Flow com Fábio Akita (abril/2026, ~4h, 10.586 linhas transcrição)
- **v2 (filtragem)**: 75 conceitos identificados → 29 acionáveis (filtrados pelo usuário Jonh Wilian)

### Princípios novos (NEW — 21 princípios adicionados)

| ID | Nome | Categoria |
|----|------|-----------|
| T3 | Bug → teste de regressão referenciando incidente | CORE |
| T4 | Smoke + Spider/Fuzz testing | CORE |
| T5 | Bug sintaxe vs bug lógica | CORE |
| T6 | Auditoria diagnóstica brownfield | CORE |
| T7 | Suíte como guardião contínuo (persistente + auto + bloqueante) | CORE |
| S1 | Todo input é perigoso | CORE |
| S2 | Defesa em 3 vetores (SQL+HTML+Prompt) | CORE |
| S3 | Rate limiting + Cloudflare | CORE |
| S4 | LGPD desde o início | CORE |
| S5 | Segurança em camadas | CORE |
| E1 | Você não é a Netflix | CORE |
| E2 | Volume real em testes | CORE |
| D1 | Débito em 3 dimensões | CORE |
| SU2 | AI Jail / YOLO em container | SUPORTE |
| SU3 | Skills como reuso | SUPORTE |
| SU5 | Akita Quick Path (`ideia.md`) | SUPORTE |
| SU8 | Cross-LLM continuity | SUPORTE |
| SU9 | Responsabilidade do output | SUPORTE |
| F2 | Será que não tem jeito melhor? | FILOSOFIA |
| F3 | Aprendizado deliberado | FILOSOFIA |
| F4 | Comunicação meta | FILOSOFIA |

### Princípios expandidos (v1+NEW — 8 princípios)

| ID | Nome | Mudança |
|----|------|---------|
| T1 | Suíte antes de terminar | Citação literal + protocolo enforced via hook |
| T2 | Feature + teste atômicos | Detalhamento operacional + enforcement |
| D2 | Pagar débito incremental | Protocolo passo-a-passo + workflow YAML |
| SU1 | Cross-review multi-agente | Protocolo executável + hook automático |
| SU4 | Jack o estripador | Promovido a princípio operacional + workflow |
| SU6 | CLAUDE.md persistente | Detalhamento de conteúdo + verificação automática |
| SU7 | Documentação subproduto | Enforcement via PR template |
| F1 | Software é argila | De citação para princípio operacional |

### Mecanismos novos (v2)

#### Auto-enforcement via hooks (7 hooks)
- `akita-precommit-gate.sh` — T1+T2 enforce em git commit
- `akita-prepush-gate.sh` — T7 N2 enforce em git push
- `akita-predeploy-gate.sh` — T7 N3 enforce em deploy
- `akita-coverage-watch.sh` — T2 watch em edit src/
- `akita-bug-protocol.sh` — T3 reminder em prompts de bug
- `akita-predeploy-checklist.sh` — T7+S5 checklist
- `akita-doctor-quick.sh` — Diagnóstico em SessionStart

#### Distribuição modular (6 rules)
v1 era 1 arquivo monolítico. v2 separa por domínio:
- `akita-core-tdd.md` (T1-T7)
- `akita-core-security.md` (S1-S5)
- `akita-core-scalability.md` (E1-E2)
- `akita-core-debt.md` (D1-D2)
- `akita-support-operations.md` (SU1-SU9)
- `akita-philosophy.md` (F1-F4)

#### Adapters por framework
- `aiox.adapter.md` — integração com AIOX SDC, QA Loop, Spec Pipeline, Brownfield Discovery
- `bmad.adapter.md` — integração com BMAD phases
- `standalone.adapter.md` — sem framework
- `extending.adapter.md` — para frameworks futuros/customizados

#### Templates de outputs
- `component-map.template.md` (T6 etapa 1)
- `risk-matrix.template.md` (T6 etapa 2)
- `test-plan.template.md` (T6 etapa 3)
- `test-backlog.template.md` (T6 etapa 4)
- `data-inventory.template.md` (S4)

#### Workflows YAML (per-project)
- `brownfield-test-audit.yaml` (T6)
- `setup-suite.yaml` (T7)
- `pay-debt.yaml` (D2)
- `feature-tdd-cycle.yaml` (T2+T1)
- `bug-fix-regression.yaml` (T3)
- `cross-review.yaml` (SU1)

#### Slash commands (9, uso ocasional)
- `/akita:plan` (SU5)
- `/akita:audit` (T6)
- `/akita:setup-suite` (T7)
- `/akita:check` (T1 manual)
- `/akita:pay-debt` (D2)
- `/akita:cross-review` (SU1)
- `/akita:extract-skill` (SU3)
- `/akita:status` (meta)
- `/akita:doctor` (meta)

#### Skill carregável
- `~/.claude/skills/akita-method/` — auto-loadable, com reference docs e templates

#### Installer multi-plataforma
- `install.sh` (Bash — Linux/Mac/Git Bash)
- `install.ps1` (PowerShell — Windows)
- Detecção automática de framework hospedeiro
- Backup automático de configurações pré-existentes
- Merge não-destrutivo de hooks

### Conflitos resolvidos

#### Spec Pipeline (AIOX) vs `ideia.md` (Akita)
- **Tensão identificada**: Akita critica explicitamente "Spec Driven Development como bullshit" no podcast; AIOX usa Spec Pipeline com 6 fases formais.
- **Solução adotada (Opção B)**: Coexistência via SU5 (Akita Quick Path).
  - Spec Pipeline continua para projetos médios/grandes/cliente
  - Akita Quick Path (`ideia.md`) para spikes/protótipos
  - Decision tree em `decision-tree.md` ajuda a escolher

### Princípios filtrados (não incluídos como acionáveis)

Decisão do usuário Jonh Wilian: princípios "informativos" foram excluídos para manter a metodologia focada em ações executáveis.

- Anatomia técnica (modelo/harness/agente/skill/memória/continuidade) — vocabulário descritivo
- "Tudo é prompt" — meta-observação
- Tier ranking de modelos (Opus 4.6 / GPT 5.4 / GLM 5.1) — info temporal
- Modelos destilados ("sabor Opus") — info temporal
- Plano Max 20x ($200) — info comercial temporal
- OpenRouter — ferramenta específica
- Ranking de carreira (sênior estagnado, júnior moderno) — discussão sociológica
- Stack de hardware pessoal do Akita (RTX 5090, AMD Ryzen) — específico demais

Esses pontos permanecem documentados no master guide para referência, mas **não geram comportamento enforced**.

### Breaking changes

Nenhum. v2 é backward-compatible com v1:
- Princípios v1 que estavam em `akita-principles.md` foram redistribuídos em arquivos modulares mas mantidos
- Comportamento esperado dos agentes não muda (apenas se aprofunda)
- Workflows existentes não quebram

### Migration de v1 para v2

```bash
# 1. Backup v1 (se aplicável)
cp ~/.claude/rules/akita-principles.md ~/.claude/rules/akita-principles.md.v1.bak

# 2. Rodar installer v2
bash <repo>/install/install.sh

# 3. Installer detecta v1, faz backup, aplica v2
# 4. Validar com /akita:doctor
```

---

## v1.0.0 (2026-03-07)

### Origem
- 22 artigos blog akitaonrails.com
- 37 dias de imersão documentada (650+ commits, ~144K linhas, ~10 projetos)

### Princípios documentados
- 10 princípios fundamentais (humano = arquiteto, IA = piloto; mito do one-shot; TDD-first; "funciona já" perigoso; software nunca pronto; etc.)
- Tabela de anti-patterns sistemáticos da IA
- Hierarquia de testes (7 camadas, simplificada)
- Aplicações para usuários não-técnicos
- XP practices em contexto AIOX

### Distribuição
- Documento único: `AKITA-INTEGRATION-GUIDE.md`
- Squad de 6 agentes: `akita-method-squad.md`

### Limitações que motivaram v2
- Sem auto-enforcement (dependia de leitura humana)
- Cobertura de segurança limitada (só "secrets in code")
- Sem protocolo brownfield para projetos existentes
- Conceito de débito limitado a testes
- Sem framework para coexistência com outros squads

---

## Roadmap futuro (v2.x e v3)

### v2.1 (planejada)
- Adapter para GSD (Get Shit Done framework)
- Adapter para Specify (GitHub spec-kit)
- Métricas Akita (`/akita:metrics` — tempo médio até verde, débito por mês, etc.)
- Plugin para VSCode (visual indicator de health Akita)

### v2.2 (planejada)
- Suporte a workflows multi-repo (monorepo)
- Cross-language test detection refinada
- Integration com GitHub Issues para auto-criar regression tests de bug reports

### v3.0 (longo prazo)
- Re-extração de conteúdo Akita pós-2026 conforme novos materiais
- Possível incorporação de princípios de outros mentores (em camadas separadas)
- Mecanismo de "perfis" (Akita strict / Akita pragmatic / Akita beginner)
