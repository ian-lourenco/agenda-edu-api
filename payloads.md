# Payloads para Teste Manual (Insomnia / Postman)

IDs de referência após `db:seed`:

| Entidade | ID | Nome |
|---|---|---|
| School | `1` | Escola Estadual Dom Pedro II |
| School | `2` | Colégio Municipal Tiradentes |
| Turma | `1` | 1A Alfa (school 1) |
| Turma | `2` | 1B Beta (school 1) |
| Turma | `3` | 2A Gama (school 1) |
| Student | `1` | Ana Silva |
| Student | `2` | Bruno Ferreira |
| Guardian | `1` | Ursula Silva (sem leitura no comunicado 1) |
| Guardian | `4` | (já leu o comunicado 1) |
| Comunicado `sent` | `1` | Reunião de Pais - 1º Bimestre (school 1) |
| Comunicado `sent` | `2` | Calendário de Provas - 1º Semestre (school 1) |
| Comunicado `draft` | `3` | Aviso: Feriado Municipal (school 1) |

---

## Headers comuns

| Header | Valor | Obrigatório em |
|---|---|---|
| `X-School-Id` | `1` | Todas as rotas |
| `X-Guardian-Id` | `1` | `POST /comunicados/:id/read` |
| `Content-Type` | `application/json` | POST e PATCH |

---

## GET /comunicados

Lista todos os comunicados da escola 1.

```
GET http://localhost:3000/comunicados
X-School-Id: 1
```

**Resposta 200:**
```json
[
  {
    "id": 1,
    "title": "Reunião de Pais - 1º Bimestre",
    "content": "...",
    "status": "sent",
    "school_id": 1,
    "attachment_url": null,
    "recipients": [
      { "type": "School", "id": 1 }
    ],
    "created_at": "2026-03-21T00:00:00.000Z",
    "updated_at": "2026-03-21T00:00:00.000Z"
  },
  {
    "id": 3,
    "title": "Aviso: Feriado Municipal",
    "content": "...",
    "status": "draft",
    "school_id": 1,
    "attachment_url": null,
    "recipients": [],
    "created_at": "2026-03-21T00:00:00.000Z",
    "updated_at": "2026-03-21T00:00:00.000Z"
  }
]
```

**School inexistente (404):**
```
GET http://localhost:3000/comunicados
X-School-Id: 9999
```
```json
{ "error": "School not found" }
```

---

## GET /comunicados/:id

```
GET http://localhost:3000/comunicados/1
X-School-Id: 1
```

**Resposta 200:**
```json
{
  "id": 1,
  "title": "Reunião de Pais - 1º Bimestre",
  "content": "Convidamos todos os responsáveis para a reunião bimestral de acompanhamento pedagógico.",
  "status": "sent",
  "school_id": 1,
  "attachment_url": null,
  "recipients": [
    { "type": "School", "id": 1 }
  ],
  "created_at": "2026-03-21T00:00:00.000Z",
  "updated_at": "2026-03-21T00:00:00.000Z"
}
```

**Comunicado de outra escola (404):**
```
GET http://localhost:3000/comunicados/4
X-School-Id: 1
```
```json
{ "error": "Comunicado not found" }
```

---

## POST /comunicados

Cria um comunicado. Status inicial é sempre `draft`.

### Destinatário: escola inteira

```
POST http://localhost:3000/comunicados
X-School-Id: 1
Content-Type: application/json
```
```json
{
  "comunicado": {
    "title": "Comunicado Geral",
    "content": "Este comunicado é destinado a toda a escola.",
    "recipients": [
      { "type": "School", "id": 1 }
    ]
  }
}
```

### Destinatário: turma específica

```json
{
  "comunicado": {
    "title": "Aviso para a Turma 1A Alfa",
    "content": "Reunião específica para os pais da turma 1A Alfa.",
    "recipients": [
      { "type": "Turma", "id": 1 }
    ]
  }
}
```

### Destinatário: aluno específico

```json
{
  "comunicado": {
    "title": "Aviso individual - Ana Silva",
    "content": "Por favor entre em contato com a secretaria.",
    "recipients": [
      { "type": "Student", "id": 1 }
    ]
  }
}
```

### Múltiplos destinatários combinados

```json
{
  "comunicado": {
    "title": "Apresentação Cultural - Turmas 1A e 1B",
    "content": "Haverá apresentação cultural nas turmas abaixo na próxima sexta.",
    "recipients": [
      { "type": "Turma", "id": 1 },
      { "type": "Turma", "id": 2 },
      { "type": "Student", "id": 3 }
    ]
  }
}
```

**Resposta 201:**
```json
{
  "id": 17,
  "title": "Comunicado Geral",
  "content": "Este comunicado é destinado a toda a escola.",
  "status": "draft",
  "school_id": 1,
  "attachment_url": null,
  "recipients": [
    { "type": "School", "id": 1 }
  ],
  "created_at": "2026-03-21T12:00:00.000Z",
  "updated_at": "2026-03-21T12:00:00.000Z"
}
```

**Parâmetros inválidos (422):**
```json
{
  "comunicado": {
    "title": "",
    "content": ""
  }
}
```
```json
{
  "error": "Failed to create comunicado",
  "details": ["Title can't be blank", "Content can't be blank"]
}
```

---

## PATCH /comunicados/:id

Atualiza um comunicado `draft`. Comunicados `sent` não podem ser alterados.

```
PATCH http://localhost:3000/comunicados/3
X-School-Id: 1
Content-Type: application/json
```
```json
{
  "comunicado": {
    "title": "Aviso: Feriado Municipal (atualizado)"
  }
}
```

**Substituir destinatários:**
```json
{
  "comunicado": {
    "recipients": [
      { "type": "Turma", "id": 1 },
      { "type": "Turma", "id": 2 }
    ]
  }
}
```

> Enviar `recipients` substitui todos os anteriores. Omitir a chave mantém os existentes.

**Comunicado já enviado (422):**
```
PATCH http://localhost:3000/comunicados/1
X-School-Id: 1
```
```json
{ "error": "Only draft comunicados can be updated" }
```

---

## DELETE /comunicados/:id

```
DELETE http://localhost:3000/comunicados/3
X-School-Id: 1
```

**Resposta 200:**
```json
{ "message": "Comunicado destroyed successfully" }
```

---

## POST /comunicados/:id/send

Muda status de `draft` → `sent` e enfileira o `ProcessDeliveriesJob`.

```
POST http://localhost:3000/comunicados/3/send
X-School-Id: 1
```

**Resposta 200:**
```json
{ "message": "Comunicado sent successfully" }
```

**Já enviado (422):**
```
POST http://localhost:3000/comunicados/1/send
X-School-Id: 1
```
```json
{ "error": "Comunicado is already sent" }
```

> O Sidekiq precisa estar rodando para que as `Delivery`s sejam criadas em background.

---

## POST /comunicados/:id/read

Marca como lido para o responsável do header `X-Guardian-Id`.
O guardian_id `1` (Ursula Silva) ainda não leu o comunicado 1 — use para testar o fluxo feliz.

```
POST http://localhost:3000/comunicados/1/read
X-School-Id: 1
X-Guardian-Id: 1
```

**Resposta 200:**
```json
{ "message": "Comunicado marked as read" }
```

**Já lido (idempotente — 200):**
```
POST http://localhost:3000/comunicados/1/read
X-School-Id: 1
X-Guardian-Id: 4
```
```json
{ "message": "Comunicado already read" }
```

**Sem entrega para esse responsável (422):**
```
POST http://localhost:3000/comunicados/1/read
X-School-Id: 1
X-Guardian-Id: 9999
```
```json
{ "error": "No delivery found for this guardian" }
```

---

## GET /comunicados/:id/stats

Retorna estatísticas de leitura do comunicado 1, que possui ~6.668 entregas com ~2.229 leituras.

```
GET http://localhost:3000/comunicados/1/stats
X-School-Id: 1
```

**Resposta 200:**
```json
{
  "total": 6668,
  "read": 2229,
  "unread": 4439,
  "read_percentage": 33.43
}
```

---

## Fluxo completo de ponta a ponta

```
1. POST /comunicados              → cria rascunho (draft), retorna id
2. PATCH /comunicados/:id         → ajusta título / destinatários
3. POST /comunicados/:id/send     → envia (status = sent, job enfileirado)
   [Sidekiq: ProcessDeliveriesJob → cria Deliveries para cada responsável]
4. POST /comunicados/:id/read     → responsável confirma leitura (X-Guardian-Id)
5. GET  /comunicados/:id/stats    → escola acompanha taxa de leitura
```
