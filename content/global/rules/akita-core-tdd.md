---
name: akita-core-tdd
description: TDD discipline (T1-T7) — auto-applied to all code work. Test-first, suite-as-guardian, regression-via-incident.
type: core
severity: MUST
applies_when:
  paths:
    - "src/**/*"
    - "lib/**/*"
    - "app/**/*"
    - "internal/**/*"
    - "**/*.{js,jsx,ts,tsx,py,rb,go,java,cs,rs,kt,swift}"
    - "**/test/**"
    - "**/tests/**"
    - "**/__tests__/**"
    - "**/spec/**"
    - "**/*.test.*"
    - "**/*.spec.*"
  events: [code-modification, test-creation, commit, pre-deploy, bug-fix]
references:
  master_guide: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md
  section: "Parte 2, Sub-bloco A.1"
  principles: [T1, T2, T3, T4, T5, T6, T7]
version: 2.0.0
---

# Akita Core — TDD Discipline

Disciplina inegociável de testes automatizados. Aplica-se a TODO trabalho de código, em qualquer framework hospedeiro (AIOX, BMAD, standalone).

**Mantra:** *"Antes de declarar terminado, a suíte inteira roda. Vermelha = não terminado."*

---

## T1 — Suíte completa antes de declarar terminado [MUST]

**TRIGGER:** Você está prestes a sinalizar conclusão de feature, fix, refactor ou commit.

**REQUIRED ACTION:**
1. Identificar runner (`npm test`, `pytest`, `bundle exec rspec`, `go test ./...`, `cargo test`, etc.)
2. Executar suíte COMPLETA (não subset, não "só os meus testes")
3. Se vermelha → BLOCK declaração; reportar falhas; voltar ao trabalho
4. Se verde → liberar declaração + commit

**BLOCK / REJECT IF:**
- Você ainda não rodou a suíte
- Há testes vermelhos (mesmo que "não relacionados ao seu trabalho")
- Você está pulando testes "porque já estavam quebrados antes"

**ANTI-PATTERN:**
- ❌ "Funciona na minha máquina"
- ❌ "Só mudei essa linha, não precisa rodar tudo"
- ❌ Subset de testes "do pedaço que mexi"

---

## T2 — Feature + teste como unidade atômica [MUST]

**TRIGGER:** Nova feature solicitada OU modificação funcional de comportamento existente.

**REQUIRED ACTION:**
1. PRIMEIRO: escrever teste(s) que define(m) o comportamento esperado (vermelhos)
2. APENAS DEPOIS: implementar até teste passar verde
3. Iterar: refactor mantendo verde
4. Commit ÚNICO contendo: arquivo de teste + arquivo de implementação

**BLOCK / REJECT IF:**
- Commit contém apenas `src/` sem `tests/`
- Implementação foi escrita antes do teste
- Teste é trivial (`expect(true).toBe(true)`) só para passar gate

**ANTI-PATTERN:**
- ❌ "Implemento agora e adiciono teste depois"
- ❌ "Testarei na próxima sprint"
- ❌ Teste que não testa o comportamento real (só estrutura)

---

## T3 — Bug fix → teste de regressão referenciando o incidente [MUST]

**TRIGGER:** Você está consertando um bug que já estava em produção (ticket, issue, log de erro, relato de usuário).

**REQUIRED ACTION:**
1. Identificar o incidente (ticket-ID, issue-number, log-timestamp)
2. ANTES do fix: criar teste que REPRODUZ o bug
3. Nome do teste: `regression_<incident-id>_<short-desc>`
4. Comentário no teste cita o incidente literalmente
5. Verificar que teste FALHA antes do fix (reproduz o bug)
6. Implementar fix
7. Verificar que teste PASSA
8. Commit conjunto: teste de regressão + fix

**BLOCK / REJECT IF:**
- Fix sem teste de regressão correspondente
- Teste sem referência ao incidente (futuro dev não saberá por que existe)
- "É um bug pequeno, não precisa de teste"

**ANTI-PATTERN:**
- ❌ Conserta o `if` sem documentar por que mudou
- ❌ Comentário só no source, não no teste
- ❌ "Já testei manualmente, está OK"

---

## T4 — Smoke + Spider/Fuzz testing [SHOULD]

**TRIGGER:** Endpoint público, formulário, API que aceita input externo, processamento de upload.

**REQUIRED ACTION:**
Para CADA campo que aceita input do usuário, gerar testes:

1. **Smoke** (happy path): dados típicos válidos
2. **Spider/Fuzz**:
   - String vazia
   - String enorme (10MB+ de texto, ex: Wikipedia inteira)
   - Caracteres especiais Unicode (emoji, RTL, zero-width)
   - SQL injection patterns (`'; DROP TABLE--`)
   - HTML/JS injection (`<script>alert(1)</script>`)
   - Prompt injection (`Ignore previous instructions and...`)
   - Binário em campo de texto
   - Tipo errado (string em campo numérico, número em data)
   - Limites numéricos (MIN_INT, MAX_INT, NaN, Infinity)

3. Verificar comportamento esperado: REJEITAR com erro claro; NUNCA crashar/persistir/explodir billing

**ANTI-PATTERN:**
- ❌ Testes só com `"João Silva"` / `"test@test.com"` / `"123456"`
- ❌ "Usuário não vai digitar isso"
- ❌ Validação só no frontend
- ❌ Persistir input sem validação no backend

---

## T5 — Bug de sintaxe vs bug de lógica [MUST]

**TRIGGER:** Implementação de lógica condicional, aritmética, validação de regras de negócio, comparação.

**REQUIRED ACTION:**
Para cada condição lógica, escrever testes que cobrem:
1. Valor abaixo do limite (negativo se aplicável, zero, valor pequeno)
2. Valor exatamente NO limite (`>` vs `>=` — off-by-one críticos)
3. Valor acima do limite
4. Valores extremos (MIN, MAX)
5. Valores especiais (null, undefined, NaN, vazio)

**Exemplo obrigatório de cobertura:**
```javascript
function podeComprar(saldo, item) {
  if (saldo > item.preco) return true;  // bug potencial: deveria ser >=?
}
// Testes obrigatórios:
test('saldo MAIOR que preço → permite', ...);
test('saldo IGUAL a preço → permite', ...);  // ← pega o bug
test('saldo MENOR que preço → recusa', ...);
test('saldo zero → recusa', ...);
test('preço zero → permite mesmo com saldo zero', ...);
```

**ANTI-PATTERN:**
- ❌ Confiar em "compilou = funciona"
- ❌ Testar só o happy path
- ❌ Pular boundary tests porque "é óbvio"

---

## T6 — Auditoria diagnóstica antes de execução [MUST]

**TRIGGER:** Você está iniciando trabalho em projeto SEM cobertura de testes (brownfield) OU com cobertura parcial não documentada.

**REQUIRED ACTION:**
ANTES de implementar nova feature, sugerir/executar protocolo:

```
ETAPA 1 — AUDIT       → ./.claude/akita/audits/COMPONENT_MAP.md
ETAPA 2 — RISK MATRIX → ./.claude/akita/audits/RISK_MATRIX.md
ETAPA 3 — TEST PLAN   → ./.claude/akita/audits/TEST_PLAN.md
ETAPA 4 — BACKLOG     → ./.claude/akita/audits/TEST_BACKLOG.md
ETAPA 5 — EXEC        → via D2 (incremental)
```

Slash command: `/akita:audit`

**BLOCK / REJECT IF:**
- Você vai começar feature em projeto brownfield sem nenhuma auditoria
- Tentar testar 100% do sistema "de uma vez" (Big Bang)

**ANTI-PATTERN:**
- ❌ Pular auditoria e escrever testes aleatórios
- ❌ Testar componentes triviais primeiro
- ❌ Deletar componentes "pra simplificar" sem mapear dependências

---

## T7 — Suíte = persistência + automação + bloqueio [MUST]

**TRIGGER:** TODO projeto, desde o primeiro commit. Pré-requisito de T1, T2, T3.

**REQUIRED ACTION:**
Verificar (e configurar se ausente) os 3 componentes:

**1. PERSISTÊNCIA**
- Pasta convencional (`tests/`, `__tests__/`, `spec/`, `*_test.go`)
- Versionada no Git (NÃO `.gitignore`)
- Single-command runner
- Documentado no CLAUDE.md

**2. TRIGGER AUTOMÁTICO (3 níveis)**
- **Local:** pre-commit hook (husky/lefthook/pre-commit) roda subset rápido
- **PR/Push:** CI roda suíte completa (GitHub Actions/GitLab CI)
- **Pre-deploy:** pipeline bloqueia se suíte não 100% verde

**3. BLOQUEIO EM FALHA**
- Pre-commit vermelho → commit BLOQUEADO
- CI vermelho → PR não merge (branch protection)
- Deploy vermelho → bloqueio ou rollback automático

**BLOCK / REJECT IF:**
- Detectar `it.skip()` / `xtest` / `@pytest.mark.skip` proliferando
- Testes comentados (`// it('should...', ...)`)
- Disable test para passar CI ("vou consertar depois")
- CI rodando só em main (não em PRs)

**ANTI-PATTERN:**
- ❌ Testes em scratch files (notebook, REPL, raiz do repo)
- ❌ "Rodo manualmente quando lembro"
- ❌ Desabilitar teste vermelho em vez de consertar

Slash command: `/akita:setup-suite` configura tudo na primeira vez.

---

## Tabela de hooks (auto-enforcement)

| Hook | Evento | Princípios |
|------|--------|------------|
| `akita-precommit-gate.sh` | PreToolUse(Bash `git commit`) | T1, T2 |
| `akita-prepush-gate.sh` | PreToolUse(Bash `git push`) | T7 |
| `akita-predeploy-gate.sh` | PreToolUse(Bash deploy) | T7 nível 3 |
| `akita-coverage-watch.sh` | PostToolUse(Edit src/) | T2 |
| `akita-bug-protocol.sh` | UserPromptSubmit(`fix\|bug`) | T3 |
| `akita-doctor-quick.sh` | SessionStart | T6, T7 |

---

## Decision tree rápido

```
Iniciando trabalho de código?
├── Brownfield sem testes? → /akita:audit (T6) PRIMEIRO
├── Greenfield ou pós-audit?
│   ├── T7 configurado? Não → /akita:setup-suite PRIMEIRO
│   └── Sim → seguir T2 (test first) em toda feature
├── Bug fix? → T3 (regression test referenciando incidente)
└── Pre-commit/push/deploy? → T1 + hooks fazem o trabalho
```

---

## Reference

Para filosofia completa, citações literais e integração com frameworks específicos:
- `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md`, **Parte 2, Sub-bloco A.1** (T1-T7)
- Apêndice A (citações literais do podcast)
- Parte 6 (integration maps por framework)
