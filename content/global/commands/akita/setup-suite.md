---
description: Configura T7 — suíte de testes persistente + automatizada + bloqueante
argument-hint: [--minimal | --full | --custom]
---

# Setup Test Suite Infrastructure — `/akita:setup-suite`

Você está executando o protocolo T7 (Test Suite Infrastructure). Objetivo: configurar os 3 componentes que tornam a disciplina de testes operacional: **persistência + trigger automático + bloqueio em falha**.

## Argumentos
$ARGUMENTS (`--minimal` configura mínimo viável; `--full` configura tudo; `--custom` interativo)

## Protocolo

### ETAPA 1 — Detectar stack

Identifique:
- Linguagem principal (JS/TS, Python, Ruby, Go, Java, etc.)
- Framework (React, Django, Rails, Spring, etc.)
- Package manager (npm, yarn, pnpm, pip, poetry, bundler, etc.)
- Provider Git (GitHub, GitLab, Bitbucket)
- CI atual (se houver: GitHub Actions, GitLab CI, CircleCI, Jenkins)

Reporte ao usuário a stack detectada antes de prosseguir.

### ETAPA 2 — COMPONENTE 1: Persistência

Verificar/criar estrutura de testes conforme convenção:

| Stack | Pasta convencional | Runner | Config file |
|-------|-------------------|--------|-------------|
| JS/TS (Jest) | `__tests__/` ou `*.test.ts` | `npm test` | `jest.config.js` |
| JS/TS (Vitest) | `*.test.ts` | `npm test` | `vitest.config.ts` |
| Python (pytest) | `tests/` ou `test_*.py` | `pytest` | `pytest.ini` ou `pyproject.toml` |
| Ruby (RSpec) | `spec/` | `bundle exec rspec` | `.rspec` |
| Ruby (Minitest) | `test/` | `rake test` | Rakefile |
| Go | `*_test.go` co-localizado | `go test ./...` | (none) |
| Rust | `tests/` ou `#[cfg(test)] mod` | `cargo test` | `Cargo.toml` |
| Java/Kotlin | `src/test/` | `./gradlew test` | `build.gradle` |

Se não existe:
1. Criar pasta convencional
2. Criar arquivo de config se necessário
3. Criar **smoke test trivial** para validar pipeline:

```javascript
// Exemplo JS/TS
describe('smoke', () => {
  it('should run', () => {
    expect(1 + 1).toBe(2);
  });
});
```

4. Rodar e confirmar que passa
5. Documentar comando no CLAUDE.md (criar/atualizar)

### ETAPA 3 — COMPONENTE 2: Trigger automático (3 níveis)

#### Nível 1 — LOCAL (pre-commit)

Sugerir e configurar uma das opções (perguntar se já há preferência):

**Opção A — husky + lint-staged (JS/TS)**
```bash
npm install -D husky lint-staged
npx husky init
echo "npx lint-staged" > .husky/pre-commit
```

Em `package.json`:
```json
{
  "lint-staged": {
    "*.{js,ts,jsx,tsx}": ["npm test -- --findRelatedTests"]
  }
}
```

**Opção B — pre-commit framework (multi-linguagem)**
```yaml
# .pre-commit-config.yaml
repos:
  - repo: local
    hooks:
      - id: tests
        name: run tests
        entry: <comando do runner>
        language: system
        pass_filenames: false
```

```bash
pre-commit install
```

**Opção C — lefthook (multi-linguagem, mais rápido)**
```yaml
# lefthook.yml
pre-commit:
  commands:
    tests:
      run: <comando do runner>
```

#### Nível 2 — CI (PR/push)

Criar workflow em `.github/workflows/test.yml` (GitHub) ou equivalente:

```yaml
name: Tests
on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4  # ou setup-python, setup-go, etc.
        with:
          node-version: '20'
      - run: npm ci
      - run: npm test
      - run: npm run lint  # se houver
      - run: npm run typecheck  # se houver
```

Adaptar para a stack detectada na ETAPA 1.

#### Nível 3 — Pre-deploy

Documentar (não automatizar — depende da plataforma):

```markdown
# Pre-deploy gate (T7 nível 3)

Configurar no provider de deploy (Vercel/Netlify/Render/Fly/AWS):
- Build deve falhar se testes vermelhos
- Pipeline NÃO deve subir versão se suíte falhou
- Smoke tests pós-deploy (opcional mas recomendado)
```

### ETAPA 4 — COMPONENTE 3: Bloqueio em falha

#### Branch protection (manual no provider)

Gerar instruções para o usuário:

**GitHub:**
1. Vá em `Settings → Branches → Add rule`
2. Branch: `main` (e `develop` se aplicável)
3. Marcar:
   - ✅ Require pull request reviews before merging (1+ review)
   - ✅ Require status checks to pass before merging
     - Status: `test` (do workflow criado na ETAPA 3 Nível 2)
   - ✅ Require branches to be up to date before merging
   - ✅ Do not allow bypassing the above settings
4. Salvar

**GitLab:**
1. `Settings → Repository → Protected branches`
2. Branch: `main`
3. Allowed to merge: Maintainers
4. Allowed to push: No one (force PR/MR)

#### Skip prevention

Adicionar ao CLAUDE.md:
```markdown
## Test discipline (Akita T7)
- NUNCA usar `it.skip()` / `xtest` / `@pytest.mark.skip` para passar CI
- Teste vermelho? Investigar root cause, não desabilitar
- Se teste é falso-positivo, corrigir o teste em PR separado documentando
```

### ETAPA 5 — Verificação ponta-a-ponta

1. Fazer commit pequeno (ex: editar README)
2. Verificar pre-commit hook disparou
3. Push e verificar CI rodou
4. Se tudo verde, T7 está funcional

### ETAPA 6 — Atualizar CLAUDE.md

Adicionar seção:

```markdown
## Testing (Akita T7)

- Runner: <comando>
- Coverage: <comando>
- Pre-commit hook: <ferramenta>
- CI workflow: `.github/workflows/test.yml`
- Branch protection: ativo em `main`
```

## Output esperado
1. Estrutura de testes criada/verificada
2. Pre-commit hook ativo
3. CI workflow committed
4. Instruções claras para configurar branch protection (passo manual no provider)
5. Smoke test passou ponta-a-ponta
6. CLAUDE.md atualizado
7. Resumo: o que foi feito, o que falta (manual)
