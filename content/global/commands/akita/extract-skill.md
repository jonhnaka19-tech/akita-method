---
description: Destila sessão atual em skill reusável (SU3) — captura conhecimento difícil
argument-hint: [nome-da-skill]
---

# Extract Skill from Current Session — `/akita:extract-skill`

Você está executando o protocolo SU3 (Skills como reuso). Objetivo: capturar conhecimento valioso da sessão atual em formato de skill carregável (`~/.claude/skills/<name>/SKILL.md`), para reuso em sessões futuras.

## Argumentos
$ARGUMENTS (nome sugerido para a skill — kebab-case; default: gerar do contexto)

## Quando usar este comando

✅ DEVE usar quando:
- Resolveu problema não-trivial após múltiplas iterações
- Descobriu pattern/técnica que se repete em vários projetos
- Configurou setup complexo (bot, integration, infrastructure)
- Encontrou solução que envolve "truque" não-óbvio
- Sessão produziu workflow reutilizável

❌ NÃO usar quando:
- Tarefa trivial (não compensa overhead)
- Solução muito específica do projeto atual (sem generalização)
- Já existe skill similar (atualizar a existente em vez)

## Protocolo

### 1. Análise da sessão atual

Revisar o histórico desta sessão e identificar:
- **Problema resolvido** (1-2 sentenças)
- **Tentativas que falharam** (lista) — IMPORTANTE: documentar o que NÃO funcionou
- **Solução final** (passo a passo)
- **Insight chave** (o "truque" que destravou)
- **Código/scripts auxiliares** que podem ser reusados

### 2. Determinar nome e escopo

- Slug: `<verbo>-<objeto>-<contexto>` (ex: `setup-discord-bot-vps`, `migrate-postgres-zero-downtime`)
- Verificar se já existe `~/.claude/skills/<slug>/` — se sim, perguntar: atualizar ou criar variante?

### 3. Estruturar a skill

```
~/.claude/skills/<slug>/
├── SKILL.md         # entrada principal (frontmatter + body)
├── reference/       # docs adicionais
│   ├── failed-attempts.md
│   ├── decision-log.md
│   └── related-resources.md
└── scripts/         # código auxiliar reutilizável
    ├── helper-1.sh
    └── ...
```

### 4. Conteúdo de SKILL.md

```markdown
---
name: <slug>
description: <one-line: o que faz, quando usar>
trigger_conditions:
  keywords: [<keywords que ativariam carregamento automático>]
  context: [<situações em que é útil>]
applies_to: [<tipos de projeto: web/cli/bot/etc>]
created: <data>
created_in_session: <breve descrição do contexto original>
version: 1.0.0
---

# <Nome legível>

## Quando carregar esta skill

[Trigger conditions detalhados — quando o agente deve invocar]

## Problema que resolve

[Descrição clara do problema. Sintomas. Por que é difícil.]

## Tentativas que falharam (IMPORTANTE)

> *"Falhar deliberadamente faz parte do aprendizado. Documentar falhas evita que o próximo gaste tempo no mesmo caminho."* — F3

### Tentativa 1: <abordagem>
- **O que tentei:** ...
- **Por que falhou:** ...
- **Lição:** ...

### Tentativa 2: <abordagem>
- **O que tentei:** ...
- **Por que falhou:** ...
- **Lição:** ...

[etc]

## Solução final

### Visão geral
[1 parágrafo do approach que funcionou]

### Passo a passo

1. <ação concreta>
   ```bash
   <comando>
   ```
   Resultado esperado: <output>

2. <ação concreta>
   [etc]

### Insight chave

[O "truque" que destravou. Geralmente 1-2 frases.]

## Scripts auxiliares

- `scripts/helper-1.sh` — <descrição>
- `scripts/helper-2.py` — <descrição>

## Quando NÃO usar esta skill

[Casos em que esta abordagem não se aplica]

## Pré-requisitos

- [Ferramentas necessárias]
- [Permissões/credenciais]
- [Conhecimento prévio]

## Referências

- [Links externos relevantes]
- [Documentação oficial]
- [Issues/discussions que ajudaram]

## Variações conhecidas

- [Como adaptar para X stack]
- [Como simplificar para Y caso]
```

### 5. Reference files

#### `reference/failed-attempts.md`
Versão mais detalhada das tentativas falhadas, com logs, erros completos, decisões.

#### `reference/decision-log.md`
Por que escolheu essa solução e não outras (para futuro-você não revisitar).

#### `reference/related-resources.md`
Links para documentação, artigos, issues, Stack Overflow que ajudaram.

### 6. Scripts auxiliares

Para cada script extraído da sessão:
- Limpar (remover variáveis específicas do projeto, parametrizar)
- Adicionar shebang correto
- `chmod +x` se executável
- Header com descrição e usage:

```bash
#!/usr/bin/env bash
# helper-1.sh — <descrição>
# Usage: ./helper-1.sh <arg1> <arg2>
# Requer: <dependências>

set -euo pipefail
# ... código limpo ...
```

### 7. Sanitização de credenciais

**ANTES de escrever**, scan por:
- Tokens (Bearer, API keys)
- URLs com credenciais embarcadas
- Caminhos pessoais (substituir por variáveis)
- Nomes de empresa/projeto específicos (generalizar)

NUNCA criar skill com credencial hardcoded.

### 8. Versionamento

- Skill nova: `version: 1.0.0` no frontmatter
- Skill atualizada: bump conforme mudança (semver)
- Considerar Git separado para skills (`~/.claude/skills/.git`) ou submodule do dotfiles

### 9. Confirmação

Apresentar ao usuário:
- Caminho da skill criada
- Resumo do conteúdo
- Trigger conditions definidas
- Próximo passo: testar carregamento (`/skill-name` ou simplesmente mencionar problema similar em sessão futura)

## Output esperado
1. Pasta criada em `~/.claude/skills/<slug>/`
2. SKILL.md completo com todas as seções
3. Reference docs criados se relevantes
4. Scripts auxiliares limpos e executáveis
5. Sem credenciais hardcoded
6. Confirmação visual ao usuário
