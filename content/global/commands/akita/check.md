---
description: Roda suíte completa manualmente (T1) e reporta estado
argument-hint: [--coverage | --fast | --full]
---

# Manual Test Check — `/akita:check`

Você está executando o protocolo T1 manualmente. Normalmente isso roda automaticamente via hook `akita-precommit-gate.sh` em `git commit`. Este comando é para **debug** ou **validação ad-hoc**.

## Argumentos
$ARGUMENTS (`--coverage` inclui report; `--fast` só testes rápidos; `--full` inclui slow/integration)

## Protocolo

### 1. Detectar runner
- Identificar comando de teste (verificar package.json, Makefile, justfile, Cargo.toml, etc.)
- Documentado no CLAUDE.md? Se não → atualizar

### 2. Executar suíte
Default: suíte COMPLETA (não subset)

```bash
# Exemplos por stack
npm test                  # JS/TS (Jest/Vitest)
pytest                    # Python
bundle exec rspec         # Ruby
go test ./...             # Go
cargo test                # Rust
./gradlew test            # Java/Kotlin
```

Com `--coverage`:
```bash
npm test -- --coverage
pytest --cov
go test -cover ./...
```

Com `--fast`: pular testes marcados como slow/integration
Com `--full`: forçar todos incluindo slow

### 3. Analisar resultado

**Se VERDE (100% pass):**
```
✅ Suíte completa: <N> testes, <tempo>
✅ Coverage: <X>% lines, <Y>% branches (se --coverage)
✅ Sistema seguro para próximo passo
```

**Se VERMELHA (1+ falha):**
```
❌ Suíte vermelha: <N falhas> de <total>
❌ Lista de falhas:
   - <test name>: <expected> vs <actual>
   - ...

🔍 Análise:
   - É regressão? (algo que passava antes)
   - É flaky? (passa às vezes, falha às vezes)
   - É novo? (teste que você acabou de escrever)

⚠️  AÇÃO REQUERIDA:
   - Investigar root cause
   - NÃO desabilitar teste
   - NÃO commitar até verde
```

### 4. Se há falhas, propor próximos passos

Para cada falha, sugerir:
1. Hipótese mais provável da causa
2. Comando para reproduzir isoladamente
3. Arquivo/linha provável da raiz

### 5. Coverage gates (se --coverage)

Reportar contra benchmarks:
- Lines coverage: target 80%+ (configurável em CONFIG.yaml)
- Branches coverage: target 70%+
- Componentes críticos (auth, payment, PII): target 95%+

Componentes abaixo do target → adicionar ao debt-ledger.md (categoria TEST).

## Output esperado
1. Resultado claro (✅ verde / ❌ vermelha)
2. Métricas (count, tempo, coverage se aplicável)
3. Se vermelha: análise + próximos passos
4. Se verde: liberação para commit/push/deploy
5. Atualização opcional do `./.claude/akita/audits/test-history.md` com timestamp
