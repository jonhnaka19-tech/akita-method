# Akita Method — Os 32 Princípios (versão compacta)

Versão de bolso. Para detalhes completos: `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md`

---

## Bloco A — CORE (19)

### Testes (T1-T7)

| ID | Nome | Severidade | Trigger | Ação resumida |
|----|------|-----------|---------|---------------|
| **T1** | Suíte completa antes de declarar terminado | MUST | Sinalizar conclusão | Rodar suíte 100%; vermelha → BLOCK |
| **T2** | Feature + teste como unidade atômica | MUST | Nova feature | Test FIRST; commit conjunto |
| **T3** | Bug fix → regression test referenciando incidente | MUST | Bug fix | Teste reproduz bug ANTES; nome `regression_<id>` |
| **T4** | Smoke + spider/fuzz testing | SHOULD | Input handling | Testar inputs absurdos (Wikipedia em "nome", emoji, injection patterns) |
| **T5** | Bug sintaxe vs lógica (boundaries) | MUST | Lógica condicional | Testar borders: zero, igual, negativo, MIN/MAX |
| **T6** | Auditoria diagnóstica brownfield | MUST | Projeto sem testes | 5 etapas: audit→risk→plan→backlog→exec |
| **T7** | Suíte = persistente + automatizada + bloqueante | MUST | TODO projeto | 3 componentes: pasta+CI+block |

### Segurança (S1-S8)

| ID | Nome | Severidade | Trigger | Ação resumida |
|----|------|-----------|---------|---------------|
| **S1** | Todo input é perigoso | MUST | Input externo | Validar+sanitizar+limitar tamanho NA BORDA |
| **S2** | Defesa em 6 vetores: SQL+HTML+Prompt+CSRF+Session+Replay | MUST | Input/sessão/auth | Prepared stmts; HTML encode; LLM sandbox; CSRF token; cookies seguros; nonce |
| **S3** | Rate limiting + Cloudflare | SHOULD | Endpoint público | 3 camadas: CDN + app + resource |
| **S4** | LGPD desde o início | MUST | Projeto com PII | Manter data-inventory.md; endpoints de delete |
| **S5** | Segurança em camadas | SHOULD | Decisão arquitetural | Threat model + 4 camadas defesa documentadas |
| **S6** | Password storage discipline (NEW v2.1) | MUST | Armazenar senhas | Argon2/bcrypt/scrypt + salt único; NUNCA SHA-* sozinho |
| **S7** | Crypto primitive selection (NEW v2.1) | MUST | Escolher primitiva crypto | Decision matrix: hash/MAC/cipher/UUID/CSPRNG corretos |
| **S8** | TLS/HTTPS obrigatório (NEW v2.1) | MUST | Endpoint na internet | TLS 1.2+/1.3; cert real CA; HSTS; auto-renew |

### Escalabilidade (E1-E2)

| ID | Nome | Severidade | Trigger | Ação resumida |
|----|------|-----------|---------|---------------|
| **E1** | Você não é a Netflix | MUST | Proposta arquitetural complexa | BLOCK; perguntar números reais; default monolito |
| **E2** | Teste com volume real | MUST | Feature DB/listas/processing | Dataset 10x+ produção; medir tempo em CI |

### Débito (D1-D2)

| ID | Nome | Severidade | Trigger | Ação resumida |
|----|------|-----------|---------|---------------|
| **D1** | Débito em 3 dimensões: TEST+SEC+PERF | MUST | Cortar escopo | Registrar em debt-ledger.md categorizado |
| **D2** | Pagar incremental (2→testa→3→testa) | SHOULD | Pagar débito | Iterativo, com suíte rodando entre cada passo |

---

## Bloco B — SUPORTE (9)

| ID | Nome | Severidade | Trigger | Ação resumida |
|----|------|-----------|---------|---------------|
| **SU1** | Cross-LLM review | MUST | Pre-merge crítico | LLM B audita o que LLM A produziu |
| **SU2** | AI Jail (YOLO em container) | MUST | Modo autônomo | Docker/Distrobox isolado; nunca no host |
| **SU3** | Skills como reuso | SHOULD | Sessão difícil resolvida | Destilar em ~/.claude/skills/<name>/SKILL.md |
| **SU4** | Jack o estripador | MUST | Múltiplos componentes | Atomic commits; integração incremental; nunca 6 de uma vez |
| **SU5** | Akita Quick Path (ideia.md) | SHOULD | Spike/protótipo | Textão livre em ./.claude/akita/ideias/ |
| **SU6** | CLAUDE.md persistente | MUST | Todo projeto | Stack+convenções+anti-patterns; vivo |
| **SU7** | Documentação como subproduto | SHOULD | Feature concluída | IA gera; humano revisa; perto do código |
| **SU8** | Cross-LLM continuity (travamento) | SHOULD | Loop detectado | Trocar LLM; salvar contexto; viéses diferentes |
| **SU9** | Responsabilidade do output é de quem usa | MUST | Aceitar PR/deploy | REVISAR; "IA fez" não é justificativa |

---

## Bloco C — FILOSOFIA (4)

| ID | Nome | Severidade | Aplicação |
|----|------|-----------|-----------|
| **F1** | Software é argila, não Lego | SHOULD | Aceitar refactor; iteração > planejamento perfeito |
| **F2** | "Será que não tem jeito melhor?" | SHOULD | Detectar fricção repetida → investigar |
| **F3** | Aprendizado deliberado vs decoreba | SHOULD | Entender ANTES de aceitar; explicar "porquê" |
| **F4** | Comunicação meta — melhore seu texto | MUST | Output ruim → revisar PRÓPRIO prompt antes de blame |

---

## Tags rápidas

**Testes** → T1, T2, T3, T4, T5, T6, T7
**Segurança** → S1, S2, S3, S4, S5, S6, S7, S8
**Performance/Escala** → E1, E2
**Débito técnico** → D1, D2, T6
**Operacional** → SU1, SU2, SU3, SU4, SU5, SU6, SU7, SU8, SU9
**Filosofia/Cultura** → F1, F2, F3, F4

**Pré-requisitos críticos** (configurar PRIMEIRO):
- T7 (suíte funcional)
- S8 (TLS em produção)
- T6 se brownfield (audit)
- SU6 (CLAUDE.md)

**Sempre ativos** (rules carregadas):
- Todos os 32

**Bloqueiam ação** (hooks):
- T1 (precommit), T7 (prepush, predeploy), E1 (architecture proposals)

**Apenas alertam** (hooks warn):
- T2 (coverage watch), T3 (bug protocol), T7+S5+S8 (predeploy checklist)
