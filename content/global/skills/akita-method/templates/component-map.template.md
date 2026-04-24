# Component Map

> Output da T6 Etapa 1 (AUDIT)
> Gerado por: `/akita:audit`
> Última atualização: <DATA>
> Projeto: <NOME-PROJETO>

## Visão geral

- **Linguagem(s) principal(s)**: <ex: TypeScript, Python>
- **Framework(s)**: <ex: Next.js, FastAPI>
- **Build tool**: <ex: pnpm, poetry>
- **Estrutura geral**: <monolito / monorepo / microservices>
- **LOC total** (aprox): <N>
- **Componentes mapeados**: <N>

## Componentes

### <COMPONENT-NAME-1>

| Campo | Valor |
|-------|-------|
| Caminho | `src/...` |
| Responsabilidade | <1 linha> |
| LOC | <N> |
| Última modificação significativa | <data> |
| Coverage atual | <X% / sem testes> |
| Dependências internas | [<comp-A>, <comp-B>] |
| Dependentes (quem usa) | [<comp-X>, <comp-Y>] |
| Owner / mantenedor | <opcional> |

### <COMPONENT-NAME-2>

[repetir estrutura]

### ... (continuar para todos os componentes detectados)

---

## Componentes SEM testes

Lista priorizada (alimentará a RISK_MATRIX):

- [ ] `<comp-1>` — <razão da criticidade aparente>
- [ ] `<comp-2>` — ...
- [ ] ...

## Componentes com cobertura PARCIAL (<70%)

- [ ] `<comp-3>` — coverage atual: <X%>, gaps em: <descrição>
- [ ] ...

## Áreas críticas detectadas (heurísticas)

Componentes que tipicamente exigem atenção máxima:

- **Auth/AuthN/AuthZ**: <listar>
- **Payment/Billing**: <listar>
- **PII handling**: <listar>
- **External integrations**: <listar>
- **Background jobs / async**: <listar>
- **Public API endpoints**: <listar>

---

## Próximo passo

→ Etapa 2 (RISK_MATRIX): classificar cada componente por Criticidade × Probabilidade × Blast Radius

→ Output: `./.claude/akita/audits/RISK_MATRIX.md`
