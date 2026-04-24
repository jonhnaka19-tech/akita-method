---
description: Paga débito incremental — D2 protocol (2 → testa → 3 → testa os 3 → ...)
argument-hint: [N - quantidade de items a pagar nesta sessão, default 5]
---

# Pay Tech Debt Incrementally — `/akita:pay-debt`

Você está executando o protocolo D2 (Pagamento Incremental de Débito). Objetivo: pagar débito do `TEST_BACKLOG.md` (gerado por T6) ou do `debt-ledger.md` (D1), de forma iterativa e segura — **2 → testa → 3 → testa os 3 → ...**

## Argumentos
$ARGUMENTS (N = quantidade de items para esta sessão; default 5; máximo 10 por sessão)

## Pré-requisitos
- `./.claude/akita/audits/TEST_BACKLOG.md` existe (rodou `/akita:audit`?) OU
- `./.claude/akita/debt-ledger.md` existe com items pendentes
- Suíte de testes funcional (T7 configurado)

Se faltar algum: BLOCK e instrua usuário a rodar `/akita:audit` ou `/akita:setup-suite` primeiro.

## Protocolo

### 1. Carregar backlog
- Ler `TEST_BACKLOG.md` ordenado por score
- Ler `debt-ledger.md` (categorias TEST/SEC/PERF) ordenado por criticidade
- Filtrar items com status `[ ]` (pendentes)

### 2. Selecionar próximos N items
- Pegar TOP N items pendentes do BACKLOG (ou debt-ledger)
- Confirmar com usuário a lista antes de iniciar
- Estimar esforço total (em pomodoros / horas)

### 3. Execução iterativa (PROTOCOLO D2)

```
SESSÃO START
  → Verificar suíte ATUAL: rodar `npm test` (ou equivalente)
  → Documentar estado inicial: <N tests passing, M failing if any>

PASSO 1 (items 1 e 2 do backlog)
  → Implementar testes/fixes para AMBOS juntos
  → Rodar suíte completa
  → Verde? Commit conjunto. Vermelho? Investigar e consertar antes de avançar.
  → Atualizar BACKLOG marcando items 1-2 como ✅ (com PR/commit ref)
  → Atualizar contagem: <N+X tests passing>

PASSO 2 (item 3)
  → Implementar
  → Rodar suíte completa COM 1+2 anteriores + 3
  → Verde? Commit. Vermelho? Investigar (regressão entre componentes é comum aqui).
  → Atualizar BACKLOG

PASSO K (item N do total)
  → Continuar incrementalmente
  → Cada novo passo testa contra TUDO que existe
  → Bugs aparecem nas integrações entre componentes — esse é o ponto

STOP CONDITIONS
  → N items processados (sucesso) OU
  → Vermelho que não consegue resolver em <30min (PARAR, registrar bloqueio) OU
  → Capacity da sessão esgotada
```

### 4. Reporting (após cada passo)

```
PASSO K/N completo
✅ Item: <descrição>
   Categoria: <TEST/SEC/PERF>
   Cobertura adicionada: <N novos testes>
   Tempo: <minutos>
   Commit: <hash>
   Suíte total agora: <N tests passing>
```

### 5. Reporting final

```
SESSÃO COMPLETA
✅ <N> items pagos
🔄 <M> items ainda no backlog
⏱️ Tempo total: <horas>
📈 Suíte cresceu de <início> para <fim> testes
🎯 Próxima sessão sugerida: pegar items <X-Y> (top score restante)
```

### 6. Edge cases

**Se vermelho persistente em algum item:**
- PARAR
- Registrar como `BLOCKED` no backlog com motivo
- Sugerir investigação separada (potencial bug arquitetural)
- Continuar com próximo item

**Se item revela débito adicional:**
- Adicionar ao debt-ledger.md (D1)
- NÃO tentar pagar tudo agora
- Pareto: continuar com itens originais

**Se cobertura não sobe como esperado:**
- Verificar se testes estão realmente exercitando o código
- Ferramentas: mutation testing (Stryker, mutmut) podem revelar testes "fracos"

## Anti-patterns proibidos

- ❌ "Vou escrever 50 testes hoje e rodar tudo no final"
- ❌ Pegar item 5 antes de finalizar 1-4
- ❌ Marcar ✅ porque "deveria passar" (sem rodar)
- ❌ Pular itens "porque são chatos" (priorizar por interesse vs risco)

## Output esperado
1. Lista dos N items selecionados (confirmada com usuário)
2. Para cada item: implementação + suíte verde + commit + atualização do backlog
3. Reporting final com métricas
4. Sugestão de próxima sessão de pagamento
5. Backlog atualizado com items resolvidos marcados ✅
