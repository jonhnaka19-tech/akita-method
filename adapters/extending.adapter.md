# Akita Adapter — Extending to New Frameworks

> Como adaptar Akita para frameworks de desenvolvimento custom ou futuros (GSD, Specify, homemade, etc.)

## Princípio de extensibilidade

Akita opera em **3 camadas de fusão**:

1. **Rules sempre carregadas** (passive context) — funciona em QUALQUER framework
2. **Hooks em eventos universais** (active enforcement) — git/edit/prompt são padrão de toda ferramenta
3. **Slash commands explícitos** (opt-in) — para casos pontuais

Por isso Akita funciona out-of-box em:
- Standalone Claude Code
- AIOX
- BMAD
- Qualquer framework que use ferramentas padrão de desenvolvimento

## Quando criar um adapter custom

Crie `~/.claude/akita-method/adapters/<seu-framework>.adapter.md` se:

- Seu framework introduz **eventos novos** (não padrão git/edit/prompt) que Akita poderia escutar
- Seu framework tem **fases bem-definidas** que se beneficiam de mapeamento explícito Akita
- Você quer **documentar pontos de integração** observados na prática
- Há **conflitos identificados** entre hooks do framework e Akita (resolver explicitamente)
- Você quer **customizações específicas** (rules adicionais, severity overrides, slash commands)

## Template de adapter

```markdown
# Akita Adapter — <SeuFramework>

> Modo: <SeuFramework>-aware (`<.detectionMarker>` detectado)

## Princípio de coexistência
[1-2 parágrafos: como Akita complementa, não compete]

## Read-only
- O que Akita NÃO modifica neste framework

## Mapa de fusão — <Workflow Principal> × Akita
[Tabela: cada fase do framework + qual princípio Akita auto-injetado]

## Mapeamento de comandos (se aplicável)
| Operação Framework | Hook Akita | Princípio |
|--------------------|------------|-----------|

## Estrutura per-project
[O que vai em ./.claude/akita/]

## Configuração específica
[Overrides úteis em CONFIG.yaml]

## Edge cases
[Conflitos conhecidos e resoluções]

## Próximos passos
[Como verificar funcionamento]
```

## Detecção do framework no installer

Para que o installer detecte seu framework automaticamente, edite `install/install.sh` (ou `install.ps1`) na função `detect_framework()`:

```bash
detect_framework() {
  local detected=()

  # Existing
  if [[ -d ".aiox-core" ]] || [[ -d "${HOME}/.aiox-core" ]]; then
    detected+=("AIOX")
  fi

  # Add your framework
  if [[ -d ".meu-framework" ]] || [[ -f "meu-framework.config.yaml" ]]; then
    detected+=("MEU-FRAMEWORK")
  fi

  # ...
}
```

## Eventos universais que Akita usa

Esses são os triggers nos quais hooks Akita se conectam. Se seu framework usa as mesmas operações, Akita já funciona:

| Evento | Hook Akita | Princípio |
|--------|-----------|-----------|
| `git commit` | akita-precommit-gate.sh | T1, T2 |
| `git push` | akita-prepush-gate.sh | T7 N2 |
| Deploy command | akita-predeploy-gate.sh | T7 N3 |
| Edit em src/ | akita-coverage-watch.sh | T2 |
| Prompt com "fix"/"bug" | akita-bug-protocol.sh | T3 |
| Prompt com "deploy" | akita-predeploy-checklist.sh | T7+S5 |
| SessionStart | akita-doctor-quick.sh | T6+T7+SU6 |

Se seu framework introduz eventos custom (ex: `meu-framework deploy --strict`), pode estender o `command_pattern` em `settings.akita.json`:

```json
{
  "matcher": "Bash",
  "command_pattern": "(deploy|kubectl apply|meu-framework deploy)",
  "hook": "${HOME}/.claude/akita-method/hooks/akita-predeploy-gate.sh"
}
```

## Slash commands customizados

Se quiser slash commands que combinam Akita com seu framework, crie em `~/.claude/commands/akita-<framework>/`:

```
~/.claude/commands/akita-meuframework/
└── deploy.md          # /akita-meuframework:deploy combina T7 + ações específicas
```

## Rules adicionais

Para adicionar rules específicas do seu framework SEM modificar as Akita core:

```
~/.claude/rules/
├── akita-core-tdd.md           # Akita (não tocar)
├── akita-core-security.md      # Akita (não tocar)
├── ...
└── akita-meuframework.md       # SUA extensão (rules específicas)
```

Frontmatter:
```yaml
---
name: akita-meuframework
description: Extensions for <SeuFramework>
type: extension
applies_when:
  paths: ["meu-framework-specific/**/*"]
references:
  parent: akita-method
---
```

## Workflow de extensão

```
1. Use Akita standalone por algumas semanas no seu framework
2. Identifique pontos de fricção ou pontos de fusão úteis
3. Documente em adapter.md
4. (Opcional) Contribua de volta:
   - PR no repositório Akita Method com seu adapter
   - Compartilhe descobertas (workflows comuns, anti-patterns específicos)
```

## Frameworks comunitários (futuro)

Adapters planejados para v2.1+:
- GSD (Get Shit Done framework) — `gsd.adapter.md`
- Specify (GitHub spec-kit) — `specify.adapter.md`
- Cursor / Cursor IDE — `cursor.adapter.md`
- Continue.dev — `continue.adapter.md`

## Princípios para adapters bem-feitos

✅ **DEVE**
- Ser read-only sobre o framework hospedeiro
- Usar namespace `akita-<framework>-` ou `akita-` para extensões
- Documentar conflitos conhecidos e resoluções
- Manter hooks Akita core intactos (extender, não substituir)

❌ **NÃO DEVE**
- Modificar arquivos do framework hospedeiro
- Duplicar funcionalidade já presente no framework
- Introduzir dependências hard (Akita deve continuar funcionando standalone)
- Quebrar princípio Akita por "compatibilidade" (override deve ser explícito e logado)

## Contribuindo

Adapter testado e útil? PR welcome:

```
akita-method-v2/
├── adapters/
│   ├── standalone.adapter.md
│   ├── aiox.adapter.md
│   ├── bmad.adapter.md
│   ├── extending.adapter.md
│   └── <seu-framework>.adapter.md   ← seu PR aqui
```

Critérios de aceitação:
- Tested em pelo menos 1 projeto real
- Documentação completa (todas as seções do template)
- Sem hard dependencies (Akita continua standalone)
- Princípios Akita preservados (não amenizados)

---

**Princípio fundador:** Akita é metodologia, não ferramenta. Funciona em qualquer ferramenta que respeite eventos universais de desenvolvimento.
