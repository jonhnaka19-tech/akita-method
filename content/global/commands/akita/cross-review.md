---
description: Cross-LLM review (SU1) — auditoria com modelo diferente do que implementou
argument-hint: [PR-number | branch-name | --last-commit]
---

# Cross-LLM Review — `/akita:cross-review`

Você está executando o protocolo SU1 (Cross-LLM Review). Objetivo: pegar código produzido por uma LLM e auditar com **LLM diferente** — viéses complementares pegam ângulos diferentes.

## Argumentos
$ARGUMENTS:
- `PR-number` (ex: `123`) — review de PR específico
- `branch-name` — review de toda a branch vs main
- `--last-commit` — review do último commit
- (vazio) — review do diff atual (working tree + staged)

## Protocolo

### 1. Identificar o que será auditado

```bash
# Se PR-number: gh pr diff <number>
# Se branch: git diff main...<branch>
# Se --last-commit: git show HEAD
# Se vazio: git diff HEAD
```

Coletar:
- Lista de arquivos modificados
- Diff completo
- Commits e mensagens
- Linhas de código adicionadas/removidas

### 2. Identificar LLM "alternativa"

A LLM que está executando este comando é a "auditora". A "implementadora" foi outra (geralmente identificável pelo contexto: AIOX/BMAD agents usam Claude por default).

**Se você é Claude/Opus:** audite assumindo que código foi produzido por Claude (busque viéses dele)
**Se você é GPT/Codex:** audite assumindo Claude implementou
**Se você é Gemini:** audite ambos

### 3. Auditoria estruturada (5 dimensões Akita)

#### A. Segurança (S1-S5)
- [ ] Inputs sanitizados? (S1)
- [ ] SQL prepared statements? (S2 vetor 1)
- [ ] HTML/XSS encoded? (S2 vetor 2)
- [ ] Prompt injection sandboxed? (S2 vetor 3)
- [ ] Rate limiting em endpoints públicos? (S3)
- [ ] data-inventory atualizado se PII? (S4)
- [ ] Threat model considerado? (S5)

#### B. Testes (T1-T7)
- [ ] Toda função pública tem teste? (T2)
- [ ] Bug fix tem regression test referenciando incidente? (T3)
- [ ] Testes cobrem boundaries (off-by-one, null, empty)? (T5)
- [ ] Testes têm spider/fuzz para inputs? (T4)
- [ ] Suíte completa roda verde? (T1)

#### C. Escalabilidade (E1-E2)
- [ ] Complexidade arquitetural proporcional ao problema? (E1)
- [ ] Queries testadas com volume realista (>1000 records)? (E2)
- [ ] Listagens têm paginação? (E2)
- [ ] N+1 queries detectadas? (E2)

#### D. Anti-patterns sistemáticos da IA
- [ ] Arquivo > 300 linhas? (split needed)
- [ ] Código morto (movido sem deletar origem)?
- [ ] setTimeout sem clearTimeout?
- [ ] catch(e) {} silencioso?
- [ ] API keys hardcoded?
- [ ] Inconsistência de padrões (server vs client side)?
- [ ] Commit gigante (10+ arquivos)?

#### E. Edge cases não cobertos
- [ ] Valores nulos / undefined / vazios
- [ ] Strings com Unicode / emoji / RTL
- [ ] Concorrência (race conditions)
- [ ] Erros de rede / timeout
- [ ] Falhas parciais (transação interrompida)
- [ ] Limites (MIN/MAX, overflow)

### 4. Categorizar findings

```
🔴 CRÍTICO (bloqueia merge)
   - Vulnerabilidade
   - Bug óbvio em path crítico
   - Teste enganoso (passa mas não testa)

🟡 IMPORTANTE (revisar antes de merge)
   - Edge case não coberto
   - Performance subótima
   - Inconsistência de padrão

🟢 SUGESTÃO (não bloqueia)
   - Melhoria de legibilidade
   - Refactor opcional
```

### 5. Output em formato review

Gerar comentários estilo PR review:

```markdown
# Cross-LLM Review — <data>
**Revisor:** <LLM atual>
**Implementador (assumido):** <LLM oposta>
**Escopo:** <PR/branch/commit>
**Arquivos analisados:** <N>

## 🔴 CRÍTICO
- **<arquivo>:<linha>** — <descrição>
  Sugestão: <correção concreta>

## 🟡 IMPORTANTE
- **<arquivo>:<linha>** — <descrição>

## 🟢 SUGESTÃO
- ...

## ✅ Pontos positivos
- <coisas bem feitas — confirmar para evitar regressão>

## 📊 Resumo
- Findings críticos: <N>
- Findings importantes: <N>
- Sugestões: <N>
- Veredicto: APROVAR / REVISAR / BLOCK
```

### 6. Postar review

Se argumento é PR-number:
- `gh pr review <number> --comment --body-file <file>`
- Postar comentários inline com `gh api repos/<owner>/<repo>/pulls/<number>/comments`

Se outro escopo:
- Salvar em `./.claude/akita/audits/cross-reviews/<timestamp>.md`
- Apresentar ao usuário no chat

### 7. Aceitar falsos positivos com humildade

LLMs precisam dar resposta — às vezes inventam. Esperar **~30% de falsos positivos**.

- Implementador (humano ou outro agente) deve responder cada finding
- "Não é problema porque X" é resposta válida com justificativa
- Findings repetidos em múltiplos arquivos = padrão real (provavelmente)

## Output esperado
1. Lista categorizada de findings (🔴🟡🟢✅)
2. Veredicto (APROVAR / REVISAR / BLOCK)
3. Se PR: comentários postados via gh CLI
4. Sempre: arquivo salvo em `./.claude/akita/audits/cross-reviews/`
5. Sugestão de próxima ação para o implementador
