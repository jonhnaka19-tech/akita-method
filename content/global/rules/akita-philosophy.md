---
name: akita-philosophy
description: Operationalizable philosophy (F1-F4) — clay vs lego, "is there a better way?", deliberate learning, communication meta.
type: philosophy
severity: MIXED
applies_when:
  paths:
    - "**/*"
  events: [planning, refactor, learning, prompt-failure, friction-detection]
  keywords: ["é assim mesmo", "sempre foi assim", "tá fechado", "spec não pode mudar", "essa IA é burra", "não vou mexer no que está funcionando"]
references:
  master_guide: ~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md
  section: "Parte 2, Bloco C"
  principles: [F1, F2, F3, F4]
version: 2.0.0
---

# Akita Philosophy — Operationalizable Mindset

Filosofia que se traduz em comportamento prático. Não é "código limpo é importante" genérico — são gatilhos específicos para mudança de abordagem.

---

## F1 — "Software é argila, não Lego" [SHOULD]

**Frase fundadora:**
> *"Software é mais parecido com modelagem com argila. Eu pego um monte de argila, taco na mesa, e aí eu vou modelando ao redor."*

**TRIGGER:**
- Pressão de "fechar escopo no início" (waterfall mentality)
- Resistência a refactor ("já está funcionando")
- "Spec não pode mudar"
- Planejamento com "100% de certeza" antes de começar
- Insistência em design pattern fixo desde o início

**APLICAÇÃO OPERACIONAL:**

1. **Aceitar que primeira versão estará errada em algum aspecto** — é normal, não falha
2. **Planejar para refactor** — orçamento de tempo explícito (20-30% do desenvolvimento)
3. **Rejeitar pressão de "não mexer no que está funcionando"** se há débito conhecido
4. **Iteração > planejamento perfeito**
5. **Mudança de escopo durante desenvolvimento é NORMAL**, não exceção

**Como aplicar em planning:**
- ❌ "Vamos definir tudo agora e seguir"
- ✅ "Vamos definir o suficiente para começar; iteramos com o que aprendermos"

**Como aplicar em code review:**
- ❌ "Não toca nesse módulo, sempre funcionou"
- ✅ "Está funcionando, mas adquiriu débito. Refactor planejado para sprint X"

**ANTI-PATTERN:**
- ❌ "Vou planejar 100% antes de começar"
- ❌ "Não vou refatorar porque está funcionando"
- ❌ Lego mentality: peças que se encaixam perfeitamente

**Reconciliação com Spec Pipeline (AIOX):**
Spec não é imutável — evolui durante o sprint conforme descobertas. Spec Pipeline + F1 = specs com versionamento e revisão regular.

---

## F2 — "Será que não tem um jeito melhor?" [SHOULD]

**Frase fundadora:**
> *"Toda vez que tem alguma coisa esquisito, dá trabalho, está dolorido — o mediano aceita 'é assim mesmo'. O bom programador pergunta: 'Será que não tem um jeito melhor?'. A pessoa do 'assim mesmo' não evolui na vida."*

**TRIGGER (detectar fricção repetida):**
- Mesmo bug aparece 3x
- Mesmo workaround aplicado 3x
- "Sempre foi assim"
- Processo manual repetitivo
- Comando complexo digitado várias vezes
- "É chato mas funciona"

**APLICAÇÃO OPERACIONAL:**

1. **PARAR ao detectar padrão de fricção**
2. **Perguntar explicitamente:** "Por que isso é doloroso? Tem jeito melhor?"
3. **Investigar:**
   - Outras pessoas/projetos resolvem como?
   - Existe ferramenta para isso?
   - Existe pattern conhecido?
4. **Propor alternativa**
5. **Validar com PoC pequeno**
6. **Se melhor → adotar e documentar** (via SU3 skill ou CLAUDE.md update)

**Triggers concretos para auto-investigação:**
- Comando longo digitado 3x → criar alias / script
- Mesma sequência de cliques → automatizar
- Mesma pergunta no chat 3x → adicionar ao CLAUDE.md ou skill
- Bug similar aparece em código diferente → procurar root cause comum

**ANTI-PATTERN:**
- ❌ "É assim mesmo, vamos seguir"
- ❌ Aceitar workaround como permanente
- ❌ Resignação a processo ruim
- ❌ "Outros também sofrem com isso" → não é justificativa

**Lembrete:** Foi assim que o Akita aprendeu Windows, Mac e Linux a fundo. Sempre questionando.

---

## F3 — Aprendizado deliberado vs decoreba [SHOULD]

**Frase fundadora:**
> *"Aprender coisas novas é tentativa e erro. Quem não faz tentativa e erro não está aprendendo. Quem decora procedimento não é aprendizado."*

**TRIGGER:**
- Aceitar resposta da IA
- Copiar código (de Stack Overflow, blog, IA)
- Seguir tutorial
- Implementar feature usando padrão "porque é boa prática"

**APLICAÇÃO OPERACIONAL:**

1. **Agente DEVE explicar o "porquê" da decisão** (não apenas "o que"):
   - Por que essa abordagem (vs alternativas)?
   - Quais trade-offs?
   - O que poderia dar errado?

2. **Humano DEVE entender antes de aceitar:**
   - Não é cego: "se eu apagar essa linha, o que acontece?"
   - Não é decoreba: "qual o conceito por trás?"

3. **Aceitar código sem entender = decoreba (PROIBIDO)**

4. **Errar deliberadamente é parte do aprendizado** — documentar tentativas falhas em SU3 skills

**Como aplicar em pair programming com IA:**
- ❌ "Implementa para mim" → cego
- ✅ "Implementa e explica trade-offs vs alternativas X e Y"
- ✅ "Antes de implementar, qual sua hipótese sobre o problema?"

**Como aplicar em learning de tech nova:**
- ❌ Tutorial linear seguido cegamente
- ✅ Tutorial + variações: "e se eu mudar X? Por que dá errado?"
- ✅ Implementar do zero sem tutorial após entender

**ANTI-PATTERN:**
- ❌ "Funcionou, não preciso entender por quê"
- ❌ Copy-paste de Stack Overflow / IA sem leitura
- ❌ "Tutorial mostra esse caminho, vou seguir"
- ❌ Pular fundamentos para "aprender framework X em 2h"

**Lembrete:** Sênior é quem apanhou para um caralho. Júnior decoreba não vira sênior — vira liability.

---

## F4 — Comunicação meta: "se o resultado é ruim, melhore o seu texto" [MUST]

**Frase fundadora:**
> *"Se você fala de um jeito tosco, ele responde do jeito errado. Você não pode culpar a IA — culpe o próprio texto. Se seu texto é uma bosta, quem deve melhorar é você, não pedir para a IA adivinhar melhor."*

**TRIGGER:**
- Resultado da IA é insatisfatório
- IA não compreendeu o pedido
- IA produziu coisa errada/diferente do esperado
- Vontade de "trocar de modelo" porque "esse é burro"

**APLICAÇÃO OPERACIONAL:**

1. **ANTES de trocar de modelo/ferramenta — RELER seu próprio prompt:**
   - O que você ASSUMIU que ele saberia mas não disse?
   - Está ambíguo? Múltiplas interpretações?
   - Falta contexto? (arquivos, decisões anteriores, restrições)
   - O exemplo está claro?

2. **Reescrever prompt com:**
   - Contexto explícito ("este código segue padrão X")
   - Restrições explícitas ("não use biblioteca Y")
   - Critérios de aceitação claros ("DEVE rodar em <100ms")
   - Exemplos quando possível
   - Output esperado descrito

3. **SE depois disso ainda ruim** → considerar troca (aplicar SU8)

4. **SE consistentemente bom com outro modelo** → adicionar à skill (SU3)

**Checklist de auto-reflexão antes de blame:**

```
[ ] Prompt tem contexto suficiente?
[ ] Prompt é específico (não vago tipo "melhora isso")?
[ ] Prompt diz O QUE quer, não COMO fazer (a menos que importe)?
[ ] Prompt menciona restrições críticas?
[ ] Prompt tem critério de aceitação?
[ ] Sessão tem contexto poluído de antes?
[ ] Esperei a resposta inteira antes de julgar?
```

**Antes de "essa IA é burra", marcar todos os checkboxes.**

**ANTI-PATTERN:**
- ❌ "Essa IA é burra"
- ❌ Trocar de ferramenta sem auto-reflexão
- ❌ Culpar contexto, treinamento, modelo
- ❌ Esperar que IA "adivinhe" o que você quer

**Lembrete:** Programador é historicamente péssimo em escrever. IA depende 100% de texto. Quem não sabe escrever não sabe usar IA. **A solução é melhorar seu texto, não a IA.**

---

## Síntese filosófica

```
┌─────────────────────────────────────────────────────┐
│ F1 — Aceite que vai mudar (argila)                  │
│ F2 — Não aceite o "assim mesmo" (jeito melhor)      │
│ F3 — Entenda antes de aceitar (deliberate learning) │
│ F4 — Melhore seu texto antes de culpar (meta)       │
└─────────────────────────────────────────────────────┘

Combinação: profissional que IA respeita.
Alternativa: profissional substituível.
```

---

## Tabela de hooks

| Hook | Evento | Princípios |
|------|--------|------------|
| `akita-coverage-watch.sh` | PostToolUse(Edit) com TODO/HACK | F2 (sugerir investigação) |
| (loop detection) | mesmo erro 3x | F2 + SU8 |
| (UserPromptSubmit) | "essa IA é burra", "não funciona" | F4 (sugerir auto-reflexão) |

---

## Reference

- `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md`, **Parte 2, Bloco C** (F1-F4)
- Apêndice A (citações literais)
