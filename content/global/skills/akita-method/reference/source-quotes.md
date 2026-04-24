# Akita Method — Citações Literais (Source of Truth)

Citações **literais** da transcrição do podcast Flow com Fábio Akita (abril 2026, ~10.586 linhas).

Todas as referências de linha apontam para `transcricao_completa.txt` no corpus original.

---

## Frases-camiseta (princípios fundadores)

> *"A IA reflete quem você é. Se você é um bom desenvolvedor, um bom programador, um bom artista, um bom desenhista (...), a IA vai te acelerar 10 vezes. Se você for um péssimo programador (...), ele vai acelerar 10 vezes todas as suas dívidas técnicas."*
> — Linha ~5694

> *"Software é mais parecido com modelagem com argila. Eu pego um monte de argila, taco na mesa, e aí eu vou modelando ao redor."*
> — Linha ~4353

> *"Funciona já não é está pronto."* (paráfrase do Akita ao discutir commit 50)

> *"Você faz um pedaço, testa aquele pedaço. Aí você coloca no software. Aí você começa a fazer o outro pedaço. Quando o outro pedaço está pronto, você testa os dois pedaços. (...) Você não faz os seis pedaços de uma vez."*
> — Linha ~4470

> *"Código gerado por IA é responsabilidade de quem usa. Você escreve do jeito que a máquina de escrever te mandou também? Não faz nenhum sentido."*
> — Linha ~8189

> *"Não assuma a porra da dívida técnica."* (paráfrase recorrente)

---

## Testes (T1-T7)

### T1 — Suíte completa antes de declarar terminado

> *"Antes dele dizer que terminou, ele tem que rodar a suíte inteira de testes. Ele roda todos os testes. E várias vezes ele faz um negócio que quebra outro que já funcionava. Só que se eu não tivesse esse teste, ele também não ia saber disso. Ele ia só falar, tá ok. E eu ia subir o código."*
> — Linha ~4828

### T2 — Feature + teste atômicos

> *"A cada funcionalidade deve ter um teste automatizado contínuo, logo o dev deve criar testes antes de subir para o serviço."*
> — Anotações pessoais, linha ~191

> *"Eu faço uma funcionalidade e eu tenho um teste que teste aquela funcionalidade imediatamente. Porque aí eu faço uma funcionalidade e um teste. O que acontece no final? Eu tenho 100% do sistema testado."*
> — Linha ~4817

### T3 — Bug fix → regression test

> *"Se ele só corrigir isso vai funcionar, só que agora ele está arriscando, quando acontecer de novo. Porque um próximo desenvolvedor pode chegar para corrigir o negócio dele e trocar esse if de novo. Agora, se ele colocar um teste automatizado que referencia aquele ticket e fala, aconteceu esse bug nesse ticket, não pode mexer nisso aqui. Mas não vou deixar um comentário no código. Eu vou ter um código que executa."*
> — Linha ~4796

### T4 — Smoke + Spider/Fuzz testing

> *"Tem que fazer smoke testing. Tem que fazer spider testing. Tem que ficar rodando dados. Spider test eu não conheço. Não, é pegar dados aleatórios. E tentar ficar socando dados. Que aquele campo não foi feito para aceitar."*
> — Linha ~6020

> *"Eu pego, sei lá, o TXT de um poema do Shakespeare. E jogo no campo de nome e vejo o que acontece. E às vezes passa. Porque alguém não colocou limite. (...) Eu posso, de repente, encher o seu banco de dados com a Wikipedia."*
> — Linha ~6027

### T5 — Bug sintaxe vs lógica

> *"Mesmo que o código compile, ou seja, a sintaxe do código está correta, porque isso acontece muito, a sintaxe do código está correta, mas a lógica está errada. (...) IF saldo MAIOR itens. É um erro lógico. Esse erro eu tenho que ter um teste dizendo: se o saldo ficar negativo, não pode gastar."*
> — Linha ~4715

### T6 — Auditoria diagnóstica brownfield

> *"No Akita, no papel de consultor, analisa o código e planeja os testes que não foram feitos pelo desenvolvedor/na concepção. É necessário ter uma etapa, um processo padrão no fluxo de desenvolvimento, caminho de elaboração e documentação de cada parte do código do projeto."*
> — Anotações pessoais, página 5

> *"Eu chego nos lugares que todo mundo faz seis pedaços de uma vez. Eu falo bacana, você fez os seis pedaços. Vou pegar esses primeiros dois. Vou testar junto. Ver o que acontece. Aí eu corrijo esses dois. Agora eu vou pegar o terceiro. Vou testar junto com ele. Ver o que acontece. E vou fazendo isso sistematicamente até chegar no sexto."*
> — Linha ~4493

### T7 — Suíte como guardião contínuo

> *"E a gente tem um servidor de testes. E aí todo mundo tem que ficar sabendo, falhou. E aí o desenvolvedor tem um feedback imediato. Cara, deu merda. Não tem que esperar chegar em produção. Esse é o processo correto de fazer as coisas."*
> — Linha ~4806

> *"O que faz o código de empresas ser ruim é isso: eles não possuem um harness de segurança e testes."*
> — Anotações pessoais, linha ~198

---

## Segurança (S1-S5)

### S1 — Todo input é perigoso

> *"Todo texto que vem do usuário você considera como perigoso. Todo. Não importa o que seja. Uma idade, não importa. Todo texto que vem do usuário, necessariamente, tem que passar por uma sanitização."*
> — Linha ~5371

### S2 — 3 vetores de injection

> *"Isso a gente chama de SQL Injection. Isso também existe agora, Prompt Injection."*
> — Linha ~5362

> *"Em fórum, comentário (...) eu troco o menos por e comercial last day ponto e vírgula. Então, já não é mais o HTML. Sabe? Isso é um HTML Entity. (...) Isso é sanitização."*
> — Linha ~5390

### S3 — Rate limiting

> *"Servidor de download: se alguém fizer 500 requisições por segundo, derruba. Pior, se você está na AWS e paga por banda, vai receber uma conta de 100 mil dólares porque um bot baixou tudo o dia inteiro."*
> — Linha ~5054

> *"Hoje em dia, o padrão é colocar Cloudflare na frente do site. Ele intercepta ataques comuns, detecta bots, aplica CAPTCHA, bane IPs abusivos. Economiza você de implementar toda essa camada do zero."*
> — Linha ~5491

### S4 — LGPD desde o início

> *"LGPD não é um negócio que 'ah, eu vou ver depois'. Não, ele é feito desde o começo."*
> — Linha ~5743

> *"Se o seu sistema é macarrônico, cheio de débito técnico, se eu tentar deletar um usuário, os dados desses, eu não sei garantir, aonde estão todos esses dados. Porque eu não sei onde estão gravados todos esses dados. Tem vários lugares. Não é um único."*
> — Linha ~5759

### S5 — Camadas de defesa

> *"Segurança 100% é estar 100% fora da internet. Só que aí não é útil. Então, toda vez que você já está na internet, você tem um grau de risco. Aí é... quanto de risco eu estou disposto a ter? Aí, dependendo desse risco, eu preciso de contingências. Se acontecer isso, eu faço o quê? Se passar por essa primeira linha de defesa, a segunda linha de defesa, terceira linha de defesa, quarta linha de defesa."*
> — Linha ~5470

### S2 expansão — Vetores adicionais (NEW v2.1, fonte: repo edno2819)

> *"CSRF (Cross-Site Request Forgery): CSRF utiliza links ou scripts para enviar solicitações de HTTP involuntárias para um site de destino onde o usuário está autenticado."*
> — repo edno2819, seção introdutória

> *"Session Hijacking: Também conhecido como sequestro de cookies, os atacantes conseguem utilizar de um cookie ativo para utilizar sessões abertas e obter informações da vítima."*
> — repo edno2819, seção introdutória

> *"Replay Attacks: É um ataque no qual uma entidade maliciosa intercepta e repete uma transmissão de dados válida que trafega por uma rede. Devido à validade dos dados originais (que normalmente vêm de um usuário autorizado), os protocolos de segurança da rede tratam o ataque como se fosse uma transmissão de dados normal."*
> — repo edno2819, seção introdutória

### S6 — Password storage discipline (NEW v2.1)

> *"Muitos sistemas, nos primeiros dias da web, armazenavam senhas em texto puro. Hoje, essa prática é considerada perigosa, já que uma invasão do banco de dados poderia expor facilmente todas as senhas dos usuários."*
> — repo edno2819, parágrafo "A criptografia desempenha um papel essencial..."

> *"Algoritmos de hashing comuns, como MD5 e SHA1, foram considerados inseguros devido a vulnerabilidades. O MD5 por exemplo é ótimo para ser usado em verificação da integridade de arquivos, porém não é bom para criar hash de senhas, pois é computacionalmente rápido facilitando o ataque de força bruta."*
> — repo edno2819, seção "Hash"

> *"Outra estratégia para dificultar o ataque de força bruta é a utilização de algoritmos criptográficos no qual consomem muita memória. (...) Alguns desses algoritmos com maior consumo de memória são: bcrypt, Scrypt, Argon2."*
> — repo edno2819, seção "Sobre Força Bruta"

### S7 — Cryptographic primitive selection (NEW v2.1)

> *"Base64 = Binário para texto. Não use para encriptar algo pois é facilmente convertido. O mesmo vale para ASCII armor e Radix64, então não os use para tal."*
> — repo edno2819, seção "Observações"

> *"Se precisa de identificadores únicos, deve-se usar UUID ou GUID, e não hashes como SHA256. Ambos UUID e GUID são identificadores de 128 bits, mas são projetados para minimizar a chance de colisão."*
> — repo edno2819, seção "UUID e GUID"

> *"Para evitar os ataques mencionados [length extension], o HMAC foi introduzido. Em vez de apenas hashear a mensagem e o segredo, o HMAC aplica a função de hash duas vezes, incorporando o segredo em ambas as operações. Isso fortalece a verificação e autenticação."*
> — repo edno2819, seção "HMAC - Hash-Based Message Authentication Code"

### S8 — TLS/HTTPS obrigatório (NEW v2.1)

> *"O TLS (Transport Layer Security) e seu predecessor, SSL (Secure Sockets Layer), são protocolos criptográficos projetados para fornecer comunicações seguras pela internet. Eles são frequentemente usados para proteger dados transmitidos entre navegadores web e servidores, como informações de cartão de crédito em transações online."*
> — repo edno2819, seção "TLS/SSL"

> *"AC, a abreviação de Autoridade de Certificação (em inglês, Certificate Authority ou CA), refere-se a uma entidade responsável por emitir certificados digitais. (...) Sem ACs para emitir e gerenciar esses certificados, não seria possível verificar a autenticidade dos sites ou estabelecer conexões seguras."*
> — repo edno2819, seção "AC's"

---

## Escalabilidade (E1-E2)

### E1 — Você não é a Netflix

> *"Eu não vou fazer o meu softwarezinho de casa igual a Netflix faz o site deles. Não deveria. Então, isso inclusive uma das coisas que eu critico muito, que Netflix faz uma palestra técnica, nossa fazemos essa arquitetura tal, tal, tal. Aí toda pequena empresa de 10 programador, nossa! O Netflix faz, vamos fazer também. Filho, você não é a Netflix. Você não tem um bilhão de assinantes. Você não tem. Você não precisa fazer isso que ele está fazendo."*
> — Linha ~5440

> *"Se você tiver um bilhão de dólares para gastar, você faz. Mas se não tem um bilhão de dólares, você não faz."*
> — Linha ~5454

### E2 — Volume real

> *"Eu testo na minha máquina com uma tabela que tem 10 linhas. A hora que vai à produção tem um milhão. Um código para 10 linhas, para um milhão de linhas, são muito diferentes. O mesmo código que funciona na sua máquina em um segundo, em produção vai levar 10 minutos. Porque ele não sabe disso."*
> — Linha ~4998

---

## Débito técnico (D1-D2)

### D1 — 3 dimensões

> *"Dívida técnica são vários problemas: 1º Falta de testes automatizados. 2º Falta de segurança (Cyber Security). 3º Escalabilidade: Testar no localhost é uma coisa, ir para a produção com alto volume de clientes é outra."*
> — Anotações pessoais, linha ~219

> *"Tem dono de empresa que fica, cara, por que isso nunca acaba? Por causa disso. Porque conserta um bug, faz outro bug. Então ele fala, consertei esse ticket, amanhã liga outro cara porque deu outro bug. Como não tem um teste que garante que aquilo está funcionando, ele fica refazendo o mesmo bug 10 vezes."*
> — Linha ~4856

### D2 — Pagar incremental

(Mesma citação que T6 sobre "pegar 2, testar, pegar 3, testar os 3...")

---

## Suporte operacional (SU1-SU9)

### SU1 — Cross-LLM review

> *"O Akita faz isso rotineiramente: antes de subir para produção, roda Cloud Code → terminou? → abre Codex → 'o Cloud acabou, avalia esse código, vê se esqueceu vulnerabilidade'. Codex acha mais 2-3 coisas que Cloud não achou. Pode ter falso positivo (a IA precisa dar uma resposta, então às vezes inventa), mas pega coisas reais com frequência."*
> — Paráfrase compactada das linhas ~5818-5840

### SU2 — AI Jail

> *"Se você quiser viver perigosamente, você habilita a opção YOLO e vai na fé. Se for sua máquina pessoal, você está brincando. Foda-se. Pode fazer. Eu nunca vou fazer isso em máquina de trabalho ou máquina de cliente."*
> — Linha ~1640

### SU3 — Skills

> *"Cloud, deu um maior trabalho fazer isso. Agrupa todo o conhecimento que a gente fez nesta sessão e grave em formato de skill para mim. Aí ele vai no diretório .cloud barra skill e vai gravar uma nova skill. Que vai ser um arquivo texto, markdown, com algum script em Python."*
> — Linha ~5206

### SU4 — Jack o estripador

(Mesma citação que T6/D2)

### SU5 — Akita Quick Path

> *"Eu começo todo o projeto com um arquivo chamado ideia.omd, que é um markdown que tem... eu vou tirando da cabeça todas as minhas ideias. (...) tudo que eu faço é um textão. E não é estruturado, não tem uma estrutura especial. É um promptzão. É uma conversa que eu inicio para fazer a primeira versão."*
> — Linha ~7820

### SU9 — Responsabilidade

> *"Código gerado por IA é responsabilidade de quem usa. Você escreve do jeito que a máquina de escrever te mandou também? Não faz nenhum sentido. Você é o responsável."*
> — Linha ~8189

---

## Filosofia (F1-F4)

### F1 — Software é argila

> *"Software é mais parecido com modelagem com argila. Eu pego um monte de argila, e ele plá, taco na mesa. E aí eu vou modelando ao redor. E aí eu vou um pedaço de cada vez ajustando. Para cada pedaço que eu mexo aqui, eu tenho que ir mexendo de baixo. (...) Nunca sai de primeira."*
> — Linha ~4353

> *"Software é mais parecido com modelagem com argila ou escultura numa pedra. (...) Ninguém — nem Oda, nem Frank Miller — desenha a primeira página de um quadrinho já na caneta final. Faz rascunho, apaga, joga fora, refaz."*
> — Síntese, linhas ~244-247 (anotações pessoais)

### F2 — Será que não tem jeito melhor?

> *"Toda vez que tem alguma coisa esquisito, dá trabalho, está dolorido — o mediano aceita 'é assim mesmo'. O bom programador pergunta: 'Será que não tem um jeito melhor?'. E vai atrás. (...) A pessoa do 'assim mesmo' não evolui na vida."*
> — Linha ~6638

### F3 — Aprendizado deliberado

> *"Aprender coisas novas é tentativa e erro. Quem não faz tentativa e erro não está aprendendo. Quem decora procedimento não é aprendizado."*
> — Linha ~7035

> *"O aprendizado é deliberado, como treino de corrida: não é sair correndo o mais rápido possível, é saber pacing, energia, estratégia."*
> — Síntese, linha ~232 (anotações pessoais)

### F4 — Comunicação meta

> *"Se você fala de um jeito tosco, ele responde do jeito errado. Você não pode culpar a IA — culpe o próprio texto."*
> — Linha ~8118

> *"Se seu texto é uma bosta, quem deve melhorar é você, não pedir para a IA adivinhar melhor."*
> — Linha ~8127

> *"Programador é historicamente péssimo em se comunicar por escrito. Como a IA depende 100% de texto, quem não sabe escrever não sabe usar IA."*
> — Síntese da seção sobre comunicação, ~8076

---

## Anti-patterns canônicos citados

### Caso "Tee" (S1, S4)

> *"Aplicativo tipo Tinder para um público específico de mulheres. Viralizou. O desenvolvedor subiu o banco de dados sem senha. Qualquer um que descobrisse o endereço do servidor podia acessar. Fotos, endereços, social security, tudo aberto. Não foi hack — estava aberto."*
> — Linha ~4948

### Caso "OpenClaw" (T7, D1)

> *"O OpenClaw é só um programa. (...) Ele está subindo o código sem ter um harness de segurança. (...) por definição está lotado de bugs de segurança. Eu nem preciso ver, eu sei que está. É que ninguém gastou tempo para procurar."*
> — Linha ~5870

### Caso ciclo de bugs (D1)

> *"Tem dono de empresa que fica, cara, por que isso nunca acaba? Por causa disso. Porque conserta um bug, faz outro bug. (...) Como não tem um teste que garante que aquilo está funcionando, ele fica refazendo o mesmo bug 10 vezes."*
> — Linha ~4856

---

## Apêndice — Fontes complementares

Material consultado para a v2:
- 22 artigos do blog akitaonrails.com (já documentados em v1)
- `guia_akita_dev_ia.md` (pré-extração feita por agente especialista, 777 linhas)
- `anotações pessoais.txt` (notas do Jonh Wilian durante estudo, 244 linhas)
- `transcricao_completa.txt` (fonte canônica, 10.586 linhas)

Material adicional v2.1 (criptografia/segurança):
- Repositório `edno2819/Criptografia-Resumo-Fabio-Akita` (https://github.com/edno2819/Criptografia-Resumo-Fabio-Akita) — síntese de 2 vídeos do Akita
- [Vídeo 1 — Akita sobre criptografia](https://www.youtube.com/watch?v=CcU5Kc_FN_4)
- [Vídeo 2 — Akita sobre segurança](https://www.youtube.com/watch?v=HCHqtpipwu4)

Para acessar transcrição original: `C:\Users\Adm\Music\AKITA METHOD\transcricao_completa.txt`
