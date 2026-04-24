---
description: Brownfield Test Audit — protocolo T6 em 5 etapas (audit, risk, plan, backlog, exec)
argument-hint: [path opcional - default: cwd]
---

# Brownfield Test Audit — `/akita:audit`

Você está executando o protocolo T6 (Brownfield Test Audit). Objetivo: produzir 4 documentos versionados que tornam visível o débito de testes do projeto e ordenam o pagamento por risco.

## Argumentos recebidos
$ARGUMENTS (se vazio, usar diretório atual)

## Protocolo (5 etapas)

### ETAPA 1 — AUDIT (read-only)

**Mapear todos os componentes/módulos do sistema.**

1. Identificar estrutura do projeto (linguagem, framework, build tool)
2. Listar diretórios de código (src/, lib/, app/, internal/)
3. Para cada módulo/componente, descrever:
   - Nome
   - Responsabilidade (1 linha)
   - Dependências internas (que componentes usa)
   - Dependentes (quem usa ele)
   - LOC aproximada
   - Última modificação significativa (`git log`)

4. Verificar cobertura existente:
   - Executar coverage report se houver setup (`npm test -- --coverage`, `pytest --cov`, `go test -cover`)
   - Listar componentes SEM testes
   - Listar componentes com cobertura parcial (<70%)

**Output:** Criar `./.claude/akita/audits/COMPONENT_MAP.md`

### ETAPA 2 — RISK MATRIX

Para cada componente do COMPONENT_MAP, classificar:

| Dimensão | ALTA | MÉDIA | BAIXA |
|----------|------|-------|-------|
| **Criticidade** | Financeiro / auth / PII / disponibilidade core | UX / performance | Dev experience / cosmetics |
| **Probabilidade de bug** | Mudou recentemente, complexo, sem testes | Mudança ocasional, complexidade média | Estável há tempo, simples |
| **Blast radius** | Muitos componentes dependem dele | Poucos dependentes | Isolado |

**Score = Criticidade × Probabilidade × Blast Radius** (mapear ALTA=3, MÉDIA=2, BAIXA=1)

Ranquear componentes do score MAIOR para o MENOR.

**Output:** Criar `./.claude/akita/audits/RISK_MATRIX.md`

### ETAPA 3 — TEST INVENTORY

Para CADA componente do RISK_MATRIX (começando pelo top), definir QUE testes devem existir:

| Tipo | Quando aplicar |
|------|----------------|
| **Unit** | Sempre (lógica isolada) |
| **Integration** | Componente integra com outros serviços/DB/APIs |
| **Security** | Componente lida com input/auth/PII (S1-S5) |
| **Smoke + Spider** | Componente recebe input externo (T4) |
| **Boundary** | Componente tem lógica condicional/aritmética (T5) |
| **Regression** | Componente tem histórico de bugs (verificar issues/git log) |

Para cada teste, documentar:
- Nome (exemplo: `should_reject_negative_balance_overdraft`)
- Categoria
- Cobertura esperada (que cenário valida)

**Output:** Criar `./.claude/akita/audits/TEST_PLAN.md`

### ETAPA 4 — PRIORITIZAÇÃO PARETO

Identificar **os 20% de componentes que cobrem 80% do risco** (Pareto).

Esses são o ponto de partida da execução. Ordem:
1. Componentes ALTA criticidade SEM cobertura
2. Componentes ALTA criticidade com cobertura parcial
3. Componentes MÉDIA criticidade SEM cobertura
4. Resto

**Output:** Criar `./.claude/akita/audits/TEST_BACKLOG.md` (lista ordenada de execução)

```markdown
# Test Backlog (gerado por T6, executado via D2)

## Top priority (20% que cobre 80% do risco)
- [ ] [TB-001] AuthService.validateToken — Unit + Boundary + Security
- [ ] [TB-002] PaymentProcessor.charge — Unit + Integration + Regression
- [ ] [TB-003] UserController.create — Unit + Smoke + Spider (S1+T4)
- ...

## Medium priority
- [ ] [TB-N] ...

## Low priority (atacar quando top está verde)
- [ ] [TB-M] ...
```

### ETAPA 5 — EXECUÇÃO via D2 (não roda automaticamente)

NÃO executar agora. Apenas instruir o usuário:

> "Audit completo. 4 documentos gerados em `./.claude/akita/audits/`.
>
> Para iniciar pagamento de débito de testes, execute:
> `/akita:pay-debt 2`
>
> Isso vai aplicar o protocolo D2 (incremental: 2 → testa → 3 → testa os 3 → ...)"

## Gates de qualidade do audit

Antes de declarar audit completo, verificar:
- [ ] COMPONENT_MAP cobre 100% do código de produção (não só `src/`, considerar lib/, app/, etc)
- [ ] RISK_MATRIX classifica TODOS os componentes (não pular nenhum)
- [ ] TEST_PLAN tem testes definidos para top 20% no mínimo
- [ ] TEST_BACKLOG está ordenado por score (não por simplicidade ou afinidade pessoal)
- [ ] Documentos versionados em Git (commit em `./.claude/akita/audits/`)

## Coexistência com AIOX Brownfield Discovery

Se projeto já passou por **AIOX Brownfield Discovery** (10 fases):
- Reusar findings de Phase 1 (system-architecture.md) para alimentar COMPONENT_MAP
- T6 funciona como **Phase 11** especializada em cobertura de testes
- Outputs complementares, não substitutivos

## Output esperado
1. 4 documentos criados em `./.claude/akita/audits/`
2. Resumo executivo no chat (top 5 itens do BACKLOG, score, esforço estimado)
3. Próxima ação clara: `/akita:pay-debt N`
