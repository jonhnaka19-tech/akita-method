# Data Inventory — LGPD Compliance

> Output do princípio S4 (LGPD desde o início)
> Localização: `./.claude/akita/inventory/data-inventory.md`
> Última atualização: <DATA>
> **Atualização obrigatória em todo PR que toca PII.**

## Princípio

> *"LGPD não é um negócio que 'ah, eu vou ver depois'. Não, ele é feito desde o começo."* — F. Akita

Você precisa saber **onde TODOS os dados pessoais estão** para conseguir:
1. Atender solicitações de exportação (Art. 18 LGPD)
2. Atender solicitações de exclusão (Art. 18 LGPD)
3. Reportar incidentes (Art. 48 LGPD — prazo: 24h se severo)
4. Auditoria de proteção (Art. 50)

---

## 1. Tabelas com PII

### `users` (DB principal)

| Campo | Tipo | É PII? | Categoria | Propósito | Retenção | Encriptação at-rest |
|-------|------|--------|-----------|-----------|----------|---------------------|
| id | UUID | NÃO | — | identificador interno | indefinida | — |
| email | string | SIM | contato | login, comunicação | até DELETE | sim (column-level) |
| name | string | SIM | identificação | display | até DELETE | sim |
| cpf | string | SIM | doc nacional | KYC | até DELETE | sim (sensível) |
| phone | string | SIM | contato | 2FA | até DELETE | sim |
| password_hash | bcrypt | NÃO | — | auth | até DELETE | n/a (hash) |
| created_at | timestamp | NÃO | — | auditoria | indefinida | — |

### `<outra-tabela-com-pii>`

[repetir]

---

## 2. Caches que tocam PII

| Cache | Tipo | Dados PII | TTL | Localização | Limpeza ao DELETE user? |
|-------|------|-----------|-----|-------------|--------------------------|
| Redis `user:<id>` | object | email, name, phone | 1h | redis-prod-1 | SIM (via cleanup hook) |
| In-memory LRU `userByEmail` | object | email, name | volátil | app server | SIM (restart automático) |
| CDN cache (avatar URLs) | URL | indireto | 24h | Cloudflare | invalidar manualmente |

---

## 3. Logs

| Log file/stream | Pode conter PII? | Sanitização | Retenção | Localização |
|-----------------|------------------|-------------|----------|-------------|
| `app.log` | NÃO (configurado) | redact email/cpf/phone via filter | 30 dias | CloudWatch |
| `access.log` | NÃO | só IP, endpoint, status | 90 dias | CloudWatch |
| `audit.log` | SIM (intencional) | nenhuma — é registro auditoria | 5 anos (compliance) | S3 (encrypted) |
| `error.log` | INDETERMINADO | best-effort redact | 30 dias | CloudWatch |

**Risco:** logs de erro podem incluir stack traces com payloads que vazam PII. Auditoria mensal recomendada.

---

## 4. Backups

| Backup | Frequência | Localização | Encriptação | Retenção | Inclui PII? |
|--------|------------|-------------|-------------|----------|-------------|
| DB principal | diário | S3 (us-east-1) | AES-256 | 30 dias | SIM |
| DB principal weekly | semanal | S3 Glacier | AES-256 | 1 ano | SIM |
| Storage de uploads | contínuo (versioning) | S3 | server-side | 90 dias | SIM (uploads de docs) |
| Logs auditoria | diário | S3 Glacier | AES-256 | 5 anos | SIM |

**IMPORTANTE:** ao processar `DELETE user`, considerar:
- Backups antigos podem conter dados do user
- Documentar política: "user deletado em DD/MM, dados em backup expiram em DD/MM+30"
- Comunicar ao user no aviso de exclusão

---

## 5. Arquivos temporários

| Tipo | Localização | TTL | PII? |
|------|-------------|-----|------|
| Uploads em processamento | `/tmp/uploads/` | 1h ou após processamento | possível (docs do user) |
| Exports de dados (CSV/JSON) | `/tmp/exports/` | até download + 1h | SIM (export do próprio user) |
| Email queue payloads | Redis queue | até envio | SIM (subject/body) |

**Cleanup script obrigatório:** cron diário limpa `/tmp/uploads/` e `/tmp/exports/` >24h.

---

## 6. Integrações externas (data processors)

Empresas que recebem PII como subprocessadoras:

| Serviço | Dados enviados | DPA assinado? | Localização | Função |
|---------|----------------|---------------|-------------|--------|
| Stripe | name, email, address, billing | SIM | US (com SCC) | payment processing |
| SendGrid | email, name | SIM | US | email transacional |
| Sentry | (após scrubbing) — IP, user-id | SIM | US | error monitoring |
| Mixpanel | user-id (anonimizado), behavioral | SIM | US | analytics |
| Cloudflare | IP, headers, request data | SIM | global | CDN/WAF |

**Importante:** ao processar `DELETE user`:
- Stripe: chamar API `customers.delete`
- SendGrid: adicionar email à supressão permanente
- Sentry: nada a fazer (best-effort, IP é IP do request)
- Mixpanel: chamar API `engage.delete`

---

## 7. Endpoints LGPD implementados

- [x] `GET /user/me/data` — exporta tudo do usuário
  - Retorna: profile + orders + activity log + uploads
  - Formato: JSON estruturado, ZIP para downloads
  - Implementado em: `src/api/user/data.ts`
  - Testado: `tests/api/user/data.test.ts`

- [x] `DELETE /user/me` — apaga em todos os locais
  - Sequência:
    1. DELETE em DB principal (cascade onde aplicável)
    2. DELETE em Redis caches relacionados
    3. INVALIDATE CDN cache de avatars
    4. SCRUB logs (substituir por `[deleted]`)
    5. CALL APIs externas (Stripe, SendGrid, Mixpanel)
    6. CREATE entry em `audit.log` (sem PII)
    7. EMAIL confirmação ao user
  - Implementado em: `src/api/user/delete.ts`
  - Testado: `tests/api/user/delete.test.ts` + integration

- [x] `POST /user/me/anonymize` — anonimização opcional
  - Substitui campos PII por valores genéricos mantendo histórico de uso (analytics)
  - Implementado em: `src/api/user/anonymize.ts`
  - Testado: `tests/api/user/anonymize.test.ts`

---

## 8. Auditoria

### Última auditoria: <DATA>
- Walkthrough realizado por: <nome>
- Findings:
  - <opcional>
- Ações tomadas:
  - <opcional>

### Próxima auditoria agendada: <DATA + 90 dias>

### Histórico
- <DATA>: <breve descrição>

---

## 9. Procedimentos de incidente

### Se vazamento detectado:
1. Conter (revogar acesso, rotacionar credenciais)
2. Identificar escopo (quantos users? quais campos?)
3. Comunicar ANPD (se relevante, prazo 24-72h dependendo da severidade)
4. Comunicar usuários afetados
5. Documentar incidente em `audit.log` + post-mortem
6. Implementar correção e teste de regressão (T3)

### Contatos relevantes
- DPO interno: <nome / email>
- Legal: <nome / email>
- Suporte ANPD: comunicacao@anpd.gov.br

---

## 10. Checklist de manutenção

A cada PR que toca dados de usuário, atualizar este documento se:

- [ ] Nova tabela com PII criada
- [ ] Nova coluna PII adicionada
- [ ] Novo cache que armazena PII
- [ ] Novo log que pode conter PII
- [ ] Nova integração externa que recebe PII
- [ ] Mudança em política de retenção
- [ ] Mudança em endpoint LGPD

> **Falha em atualizar = débito SEC ALTA pendente** (ver D1)

---

## Referências

- [LGPD Lei 13.709/2018](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)
- [ANPD — Autoridade Nacional](https://www.gov.br/anpd/pt-br)
- Princípio Akita S4: `~/.claude/rules/akita-core-security.md`
- Master guide: `~/.claude/akita-method/AKITA-INTEGRATION-GUIDE-v2.md` (Parte 2, S4)
