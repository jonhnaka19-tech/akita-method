---
description: Akita Quick Path — cria ideia.md para spike/protótipo (SU5)
argument-hint: <descrição livre do projeto/spike>
---

# Akita Quick Path — `/akita:plan`

Você está executando o protocolo SU5 (Akita Quick Path). Objetivo: criar `ideia.md` para projeto pequeno/spike/protótipo, **sem cerimônia de Spec Pipeline**.

## Argumentos recebidos
$ARGUMENTS

## Protocolo

### 1. Validar contexto
- Confirme que é projeto pessoal / spike / protótipo / PoC
- **Se for projeto de cliente ou produto comercial → SUGIRA Spec Pipeline (AIOX/BMAD) em vez de Quick Path**

### 2. Criar estrutura
Verifique se existe `./.claude/akita/ideias/` — crie se não.

### 3. Gerar `ideia.md`
Crie `./.claude/akita/ideias/<slug-do-nome>.md` com seguinte estrutura inicial (depois evolui livre):

```markdown
# <Nome do projeto/spike>

> Akita Quick Path — ideia.md (SU5)
> Criado: <data atual>
> Status: rascunho

## O que quero fazer
[descrição livre, 1-3 parágrafos baseado no $ARGUMENTS]

## Para quem (se aplicável)
[público / usuário / só eu]

## Por que
[motivação — pessoal, aprendizado, dor a resolver]

## Como (ideias iniciais — podem mudar)
- [opção A]
- [opção B]
- [...]

## Restrições conhecidas
- [tempo / orçamento / stack obrigatória / etc]

## Notas espontâneas
[espaço livre para ir adicionando insights, links, decisões]

## Próximo passo
[o pedaço atômico mais simples que prova a tese]
```

### 4. Apresentar ao usuário
- Caminho do arquivo criado
- Snippet inicial proposto
- Pergunte se quer ajustar antes de seguir
- Lembre: **`ideia.md` é vivo, evolui durante o projeto**

### 5. Gates Akita aplicáveis mesmo em Quick Path
Mesmo em spike, ainda valem (de forma proporcional):
- **T7 mínimo:** ao menos 1 teste smoke quando virar algo "para mostrar para alguém"
- **S1:** se tiver input de outras pessoas (mesmo demo), sanitizar
- **SU2:** se rodar agente em YOLO, container

### 6. Coexistência
Se este spike crescer e virar produto, **migrar para Spec Pipeline** (AIOX) — não tem problema, é o caminho natural. `ideia.md` vira input do PRD/spec.

## Output esperado
1. Arquivo criado em `./.claude/akita/ideias/<slug>.md`
2. Mensagem confirmando criação + caminho
3. Sugestão de próximo passo concreto (a primeira coisa para implementar)
