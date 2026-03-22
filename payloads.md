# Payloads para Teste Manual (Insomnia / Postman)

> Os IDs nos exemplos abaixo são ilustrativos. Como o banco persiste entre execuções, os IDs reais após `db:seed` dependem do estado anterior do banco.
>
> Para consultar os IDs reais antes de testar:
> ```bash
> bin/rails runner "
>   puts School.pluck(:id, :name).inspect
>   puts Comunicado.where(status: :sent).pluck(:id, :school_id, :title).inspect
>   puts Comunicado.where(status: :draft).pluck(:id, :school_id, :title).inspect
>   puts Guardian.joins(:deliveries).limit(2).pluck(:id, :name).inspect
> "
> ```

---

## Headers comuns

| Header | Valor | Obrigatório em |
|---|---|---|
| `X-School-Id` | ID de uma escola existente | Todas as rotas |
| `X-Guardian-Id` | ID de um responsável com entrega | `POST /comunicados/:id/read` |
| `Content-Type` | `application/json` | POST e PATCH |

---

## GET /comunicados

Lista todos os comunicados da escola.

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
    "content": "Convidamos todos os responsáveis para a reunião bimestral.",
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
    "content": "Não haverá aula no feriado do próximo dia 15.",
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
  "content": "Convidamos todos os responsáveis para a reunião bimestral.",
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

```
POST http://localhost:3000/comunicados
X-School-Id: 1
Content-Type: application/json
```

### Destinatário: escola inteira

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
    "title": "Aviso para a Turma 1A",
    "content": "Reunião específica para os pais da turma 1A.",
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
    "title": "Aviso individual",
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
  "id": 20,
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

**Atualizar título:**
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

Muda status `draft` → `sent` e enfileira o `ProcessDeliveriesJob`.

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

Marca como lido para o responsável informado em `X-Guardian-Id`.
Use um guardian que tenha entrega para o comunicado e ainda não tenha lido.

```
POST http://localhost:3000/comunicados/1/read
X-School-Id: 1
X-Guardian-Id: 1
```

**Resposta 200:**
```json
{ "message": "Comunicado marked as read" }
```

**Já lido — idempotente (200):**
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

Retorna estatísticas de leitura. Só faz sentido em comunicados `sent` com deliveries criadas.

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
1. POST /comunicados              → cria rascunho (draft), anote o id retornado
2. PATCH /comunicados/:id         → ajusta título / destinatários
3. POST /comunicados/:id/send     → envia (status = sent, job enfileirado)
   [Sidekiq: ProcessDeliveriesJob → cria Deliveries para cada responsável]
4. POST /comunicados/:id/read     → responsável confirma leitura (X-Guardian-Id)
5. GET  /comunicados/:id/stats    → escola acompanha taxa de leitura
```
