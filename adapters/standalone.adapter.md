# Akita Adapter — Standalone

> Modo: nenhum framework hospedeiro detectado.

## Como funciona

Akita opera diretamente sobre **eventos universais de desenvolvimento**:

- Comandos git (`git commit`, `git push`)
- Edição de arquivos (`Edit`, `Write`, `MultiEdit`)
- Prompts do usuário (UserPromptSubmit)
- Início de sessão (SessionStart)

Esses eventos acontecem em qualquer trabalho de código, independente de framework. Por isso Akita funciona "out-of-box" sem nenhuma configuração adicional.

## Comportamento esperado

```
Você abre Claude Code num projeto qualquer
  → SessionStart hook dispara (akita-doctor-quick.sh)
  → Verifica setup; sugere /akita:audit ou /akita:setup-suite se faltam pré-requisitos
  → Rules akita-* sempre carregadas no contexto

Você implementa feature
  → Edita src/foo.ts
  → PostToolUse hook (akita-coverage-watch.sh) verifica se há teste correspondente
  → Se não → WARN (não bloqueia)

Você roda git commit
  → PreToolUse hook (akita-precommit-gate.sh) dispara
  → Roda suíte completa
  → Verde → libera commit
  → Vermelha → BLOCK + reporta falhas

Você diz "vou consertar bug X"
  → UserPromptSubmit hook detecta keyword → akita-bug-protocol.sh
  → Injeta lembrete T3 (regression test obrigatório)

Você roda git push
  → PreToolUse hook (akita-prepush-gate.sh) dispara
  → Verifica CI configurado, branch protection
  → Se push direto em main → BLOCK
  → Se branch nova → OK
```

## Nada a configurar

Após `bash install.sh` e restart do Claude Code, está pronto.

## Verificar funcionamento

```
/akita:doctor
```

Deve reportar tudo verde, modo `standalone`.

## Quando faria sentido um adapter custom?

Se você usa um framework próprio (homemade, monorepo customizado, etc.), pode criar `~/.claude/akita-method/adapters/<seu-framework>.adapter.md` documentando:

- Pontos de extensão observados (onde Akita complementa naturalmente o framework)
- Conflitos identificados (se algum hook do framework choca com Akita)
- Customizações úteis (rules adicionais, slash commands específicos)

Use `extending.adapter.md` como template.

## Próximos passos

1. `/akita:doctor` — confirmar tudo OK
2. Para projeto novo: `/akita:setup-suite`
3. Para projeto existente sem testes: `/akita:audit`
4. Trabalho do dia-a-dia: nada a fazer — hooks e rules já estão atuando

---

**Princípio fundador:** Akita é disciplina de engenharia, não framework. Funciona com ou sem framework.
