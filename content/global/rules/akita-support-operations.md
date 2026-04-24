---
name: akita-support-operations
description: Operational support (SU1-SU9) — cross-LLM review, AI Jail, skills, atomic commits, quick path, CLAUDE.md, docs, LLM swap, responsibility.
type: support
severity: MIXED
applies_when:
  paths:
    - "**/*"
  events: [pr-create, pr-merge, session-start, session-end, llm-stuck, deploy, refactor, story-create]
  keywords: [YOLO, "skip permissions", "abrir PR", "fechar story", "close issue", spike, "prova de conceito"]
references:
  master_guide: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md
  section: "Parte 2, Bloco B"
  principles: [SU1, SU2, SU3, SU4, SU5, SU6, SU7, SU8, SU9]
version: 2.0.0
---

# Akita Support — Operational Discipline

Princípios operacionais que sustentam o trabalho diário. Cada um tem trigger específico — não são todos sempre ativos.

---

## SU1 — Cross-review LLM como protocolo, não opção [MUST]

**TRIGGER:**
- Pre-merge de PR para branch principal
- Pre-deploy
- Feature crítica (auth, payment, PII handling, billing)

**REQUIRED ACTION:**

1. Agente A implementa (ex: Claude/Cloud Code)
2. Output committed em branch
3. **Agente B (LLM diferente** — Codex, GLM, Gemini, etc.) audita:
   - Vulnerabilidades de segurança
   - Edge cases não cobertos
   - Anti-patterns Akita (S1-S5, T4, T5)
   - Qualidade do código
4. Divergências viram comentários no PR
5. Agente A responde: aceita ou justifica rejeição (não cego)
6. Falsos positivos esperados (~30%); valor está nos verdadeiros (~70%)

**Slash command:** `/akita:cross-review`

**Hook automático:** ao detectar `gh pr create` ou `git push -u origin <branch>`, dispara cross-review.

**ANTI-PATTERN:**
- ❌ Confiar em UMA LLM para auditar a si mesma
- ❌ Cross-review opcional (vira "quando lembrar" → nunca)
- ❌ Aceitar todas divergências sem analisar
- ❌ Rejeitar tudo como "falso positivo" sem investigar

---

## SU2 — AI Jail — agente em YOLO mode SÓ em container [MUST]

**TRIGGER:** Você está prestes a usar:
- `--dangerously-skip-permissions`
- `--yolo` mode
- Autonomous mode / long-running agent
- Auto-approve em CI

**REQUIRED ACTION:**

1. **NUNCA** YOLO no host principal (laptop, desktop de trabalho, máquina pessoal com dados importantes)

2. **Container isolado obrigatório:**
   - Docker container com mounts limitados (apenas o repo do projeto)
   - Distrobox (Linux)
   - Devcontainer (VSCode)
   - VM se container insuficiente (overkill normalmente)

3. **Container deve ter:**
   - Acesso de rede limitado (whitelist de domínios essenciais: GitHub, registry de pacotes, LLM API)
   - SEM credenciais de produção
   - SEM chaves SSH do host
   - Filesystem efêmero (descartável)

4. **Recovery plan:**
   - Snapshot pré-execução
   - Rollback trivial
   - Backup de qualquer artefato gerado

**BLOCK / REJECT IF:**
- Detectar flag YOLO sem contexto de container
- Container com `-v /:/host` (mount root)
- Credenciais reais montadas no container YOLO

**ANTI-PATTERN:**
- ❌ `claude --dangerously-skip-permissions` direto no laptop
- ❌ "É só uma vez, vai dar tudo certo"
- ❌ Confiar no agente "porque tá controlado"

---

## SU3 — Skills como reuso de conhecimento difícil [SHOULD]

**TRIGGER:** Você acabou de resolver problema não-trivial após múltiplas iterações. Conhecimento contextual que vale reuso futuro.

**REQUIRED ACTION:**

1. Ao final da sessão difícil, prompt explícito:

```
Esta sessão resolveu [problema X]. Destile o conhecimento em formato
de skill em ~/.claude/skills/[nome-descritivo]/SKILL.md, incluindo:
- Contexto do problema
- Tentativas que falharam (e por quê)
- Solução final
- Scripts/snippets reutilizáveis em scripts/
- Trigger conditions (quando carregar essa skill)
```

2. **Skill segue convenção Claude Code:**

```
~/.claude/skills/<name>/
├── SKILL.md         # entrada principal com frontmatter
├── reference/       # docs adicionais
└── scripts/         # código auxiliar (se aplicável)
```

3. Skill é versionada (Git separado ou submodule do dotfiles)

**Slash command:** `/akita:extract-skill`

**ANTI-PATTERN:**
- ❌ Re-resolver o mesmo problema toda sessão
- ❌ Skill genérica sem trigger claro
- ❌ Skill sem o "porquê" (só o "como")
- ❌ Skill com credenciais hardcoded

---

## SU4 — Jack o estripador — pedaço × pedaço, integração incremental [MUST]

**TRIGGER:**
- Feature com múltiplos componentes
- Refactor envolvendo múltiplos arquivos
- Migration multi-step
- Mudança em 5+ arquivos

**REQUIRED ACTION:**

1. **Decompor o trabalho em pedaços atômicos** (cada um < 1 dia, idealmente < 4 horas)

2. **Para cada pedaço:**
   - Implementar
   - Testar isoladamente
   - Integrar com pedaços anteriores
   - Testar a integração
   - Commit atômico

3. **NUNCA: implementar 6 pedaços sem integrar/testar entre eles**

4. **Cada commit deployável em teoria** (mesmo se feature ainda não está completa)

5. **Use feature flags para esconder UI incompleta**, NÃO para esconder código não-testado

**BLOCK / REJECT IF:**
- Você tem 10+ arquivos modificados sem commit intermediário
- "Vou testar tudo no fim"
- Branch de feature de 3+ semanas sem merges intermediários

**ANTI-PATTERN:**
- ❌ Commits gigantes (10+ arquivos)
- ❌ "Não posso testar até terminar"
- ❌ "Vou fazer tudo e depois quebra em commits"

---

## SU5 — Akita Quick Path: `ideia.md` para projetos simples [SHOULD]

**TRIGGER:**
- Spike
- Protótipo descartável
- Projeto pessoal pequeno
- Prova de conceito
- Brincadeira de fim de semana

**REQUIRED ACTION:**

1. Criar `./.claude/akita/ideias/<nome>.md` com:
   - Texto livre, sem estrutura imposta
   - O que quer fazer, para quem, contexto
   - Ideias de implementação (mesmo conflitantes)
   - Notas espontâneas

2. Usar como prompt inicial para o agente
3. Iterar livremente — `ideia.md` evolui durante o projeto
4. NÃO é entregável formal — é scratchpad

**Slash command:** `/akita:plan <descrição>`

**Coexistência com Spec Pipeline:**

| Situação | Caminho |
|----------|---------|
| Projeto pessoal / spike / protótipo | **Akita Quick Path (`ideia.md`)** |
| Feature pequena dentro de projeto existente | `ideia.md` ou story direto |
| Feature complexa em produto | **Spec Pipeline (AIOX/BMAD)** |
| Sistema novo de cliente | **Spec Pipeline completo** |

**ANTI-PATTERN:**
- ❌ Forçar Spec Pipeline em spike de 2 horas
- ❌ Usar `ideia.md` para projeto de cliente sem alinhar
- ❌ `ideia.md` que vira "documento oficial" sem evolução

---

## SU6 — CLAUDE.md como memória persistente do projeto [MUST]

**TRIGGER:**
- Novo projeto
- Mudança arquitetural
- Descoberta de anti-pattern
- Lição de produção
- Onboard de novo dev (humano ou agente)

**REQUIRED ACTION:**

1. **Todo projeto tem `./CLAUDE.md` (raiz) e/ou `.claude/CLAUDE.md`**

2. **Conteúdo mínimo:**
   - Visão geral da arquitetura
   - Stack (linguagens, frameworks, DBs, infra)
   - Convenções (naming, file structure, code style)
   - Comandos essenciais (test, lint, build, dev)
   - Anti-patterns descobertos (com data e contexto)
   - Lições de incidentes

3. **Atualização viva** — todo PR significativo atualiza CLAUDE.md se aplicável

4. **NÃO é README** — README é para humanos novos; CLAUDE.md é para a IA

**BLOCK / REJECT IF:**
- CLAUDE.md gerado uma vez e nunca atualizado
- CLAUDE.md duplicando README inteiro
- CLAUDE.md gigante sem estrutura

**ANTI-PATTERN:**
- ❌ Esquecer de mencionar comando de testes (mais comum do que parece)
- ❌ Decisões arquiteturais ausentes
- ❌ "Tá no Confluence" — não, tem que estar no repo

---

## SU7 — Documentação como subproduto [SHOULD]

**TRIGGER:** Feature concluída, PR pronto, módulo refatorado.

**REQUIRED ACTION:**

1. Agente gera/atualiza:
   - README do módulo
   - Docstrings de funções públicas
   - Comments em lógica não-óbvia
   - Diagramas (Mermaid) quando útil
   - CHANGELOG entry

2. **Humano REVISA contra alucinação** (especialmente em comandos, paths, comportamentos)

3. Documentação vive perto do código (`docs/` ou inline)

4. **NÃO duplicar** — link em vez de copiar

**ANTI-PATTERN:**
- ❌ "Vou documentar depois" → nunca
- ❌ Documentação separada do código (Confluence sem sync)
- ❌ Docstrings que repetem o nome da função
- ❌ Comments óbvios (`// increment counter`)
- ❌ Documentação que mente (envelheceu sem update)

---

## SU8 — Cross-LLM continuity (parcial — só para travamentos) [SHOULD]

**TRIGGER:** Agente em loop, patinando, ou produzindo respostas circulares (mesmo erro 3+ vezes).

**REQUIRED ACTION:**

1. **Detectar travamento:** mesmo arquivo modificado 3+ vezes em sequência sem progresso

2. **PARAR com agente atual** (Ctrl+C / interrupt)

3. **Salvar contexto:**
   - ID da sessão (Cloud/Codex dão hash ao Ctrl+C)
   - OU: prompt resumindo onde parou + arquivos modificados

4. **Abrir agente alternativo:**
   - Cloud Code → tente Codex
   - Codex → tente Cloud Code
   - Local model → tente comercial

5. **Carregar contexto:** "Estava resolvendo X no [agente anterior]. Parou em Y. Continue."

6. Frequentemente o segundo agente resolve — viéses diferentes pegam ângulos diferentes

**ANTI-PATTERN:**
- ❌ Insistir 10x com a mesma LLM
- ❌ Trocar agente toda hora (sem sintoma de travamento)
- ❌ Não documentar contexto na transição

---

## SU9 — Responsabilidade do output é de quem usa [MUST]

**TRIGGER:**
- Aceitar PR
- Fazer merge
- Deploy
- Entregar para cliente
- Responder dúvida com base em código IA-gerado

**REQUIRED ACTION:**

1. **Humano REVISA toda mudança antes de aceitar:**
   - Lê o diff completo
   - Entende o que mudou e por quê
   - Valida que não há código indesejado (alucinação, sobre-engenharia)

2. **"A IA fez" NÃO é justificativa para:**
   - Código não funcionar
   - Vulnerabilidade
   - Quebra de convenção
   - Decisão arquitetural errada

3. **Em produção: log de quem aprovou** (mesmo se IA implementou)

**BLOCK / REJECT IF:**
- Auto-merge de PR de IA sem review
- "Não entendi mas tá funcionando, deploy"

**ANTI-PATTERN:**
- ❌ Blame na IA quando dá problema
- ❌ Aceitar código sem ler
- ❌ "Foi a IA que escolheu, não eu"

---

## Tabela de hooks

| Hook | Evento | Princípios |
|------|--------|------------|
| (PR detection) | `gh pr create`, `git push -u origin` | SU1 (cross-review) |
| (YOLO detection) | flag `--dangerously-skip-permissions` | SU2 (AI Jail) |
| `akita-doctor-quick.sh` | SessionStart | SU6 (CLAUDE.md exists?) |
| (loop detection) | mesmo arquivo modificado 3x | SU8 (sugerir swap) |
| (deploy detection) | `kubectl apply`, `terraform apply` | SU9 (review log) |

---

## Reference

- `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md`, **Parte 2, Bloco B** (SU1-SU9)
- Apêndice A (citações literais)
