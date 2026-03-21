# Payloads para Teste Manual (Insomnia / Postman)

> Os IDs abaixo são exemplos baseados nos dados do `db/seeds.rb`. Ajuste conforme os IDs reais do seu banco após rodar `db:seed`.
>
> IDs de referência pós-seed:
> - `school_id = 4`
> - `turma_id = 51`
> - `student_id = 10001`
> - `guardian_id = 15001`
> - `comunicado_id (sent) = 10`
> - `comunicado_id (draft) = 12`

---

## Headers comuns

| Header | Valor de exemplo | Obrigatório em |
|---|---|---|
| `X-School-Id` | `4` | Todas as rotas |
| `X-Guardian-Id` | `15001` | `POST /comunicados/:id/read` |
| `Content-Type` | `application/json` | POST e PATCH |

---

## GET /comunicados

Lista todos os comunicados da escola.

```
GET http://localhost:3000/comunicados
X-School-Id: 4
```

**Resposta 200:**
```json
[
  {
    "id": 12,
    "title": "Aviso: Feriado Municipal",
    "content": "Informamos que não haverá aula no feriado municipal do próximo dia 15.",
    "status": "draft",
    "attachment_url": null,
    "recipients": [],
    "created_at": "2026-03-21T00:00:00.000Z"
  },
  {
    "id": 10,
    "title": "Reunião de Pais - 1º Bimestre",
    "content": "Convidamos todos os responsáveis para a reunião bimestral de acompanhamento pedagógico.",
    "status": "sent",
    "attachment_url": null,
    "recipients": [
      { "type": "School", "id": 4 }
    ],
    "created_at": "2026-03-07T00:00:00.000Z"
  }
]
```

**Sem header (404):**
```
GET http://localhost:3000/comunicados
```
```json
{ "error": "School not found" }
```

---

## GET /comunicados/:id

```
GET http://localhost:3000/comunicados/10
X-School-Id: 4
```

**Resposta 200:**
```json
{
  "id": 10,
  "title": "Reunião de Pais - 1º Bimestre",
  "content": "Convidamos todos os responsáveis para a reunião bimestral de acompanhamento pedagógico.",
  "status": "sent",
  "attachment_url": null,
  "recipients": [
    { "type": "School", "id": 4 }
  ],
  "created_at": "2026-03-07T00:00:00.000Z"
}
```

**Comunicado de outra escola (404):**
```
GET http://localhost:3000/comunicados/1
X-School-Id: 4
```
```json
{ "error": "Comunicado not found" }
```

---

## POST /comunicados

Cria um comunicado com destinatários. Status inicial é sempre `draft`.

### Destinatário: escola inteira

```
POST http://localhost:3000/comunicados
X-School-Id: 4
Content-Type: application/json
```
```json
{
  "comunicado": {
    "title": "Comunicado Geral",
    "content": "Este comunicado é para toda a escola.",
    "recipients": [
      { "type": "School", "id": 4 }
    ]
  }
}
```

### Destinatário: turma específica

```json
{
  "comunicado": {
    "title": "Aviso para a Turma 1A Alfa",
    "content": "Reunião específica para pais da turma.",
    "recipients": [
      { "type": "Turma", "id": 51 }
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
      { "type": "Student", "id": 10001 }
    ]
  }
}
```

### Múltiplos destinatários combinados

```json
{
  "comunicado": {
    "title": "Aviso para turmas selecionadas",
    "content": "Haverá apresentação cultural nas turmas abaixo.",
    "recipients": [
      { "type": "Turma", "id": 51 },
      { "type": "Turma", "id": 52 },
      { "type": "Student", "id": 10050 }
    ]
  }
}
```

**Resposta 201:**
```json
{
  "id": 101,
  "title": "Comunicado Geral",
  "content": "Este comunicado é para toda a escola.",
  "status": "draft",
  "attachment_url": null,
  "recipients": [
    { "type": "School", "id": 4 }
  ],
  "created_at": "2026-03-21T12:00:00.000Z"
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
  "error": "Validation failed: Title can't be blank, Content can't be blank",
  "details": { ... }
}
```

---

## PATCH /comunicados/:id

Atualiza um comunicado. Somente permitido enquanto `status = draft`.

```
PATCH http://localhost:3000/comunicados/12
X-School-Id: 4
Content-Type: application/json
```
```json
{
  "comunicado": {
    "title": "Aviso: Feriado Municipal (atualizado)"
  }
}
```

**Atualizar destinatários:**
```json
{
  "comunicado": {
    "recipients": [
      { "type": "Turma", "id": 51 },
      { "type": "Turma", "id": 52 }
    ]
  }
}
```

> Enviar `recipients` substitui todos os destinatários anteriores. Omitir a chave `recipients` mantém os existentes.

**Resposta 200:**
```json
{
  "id": 12,
  "title": "Aviso: Feriado Municipal (atualizado)",
  "status": "draft",
  ...
}
```

**Comunicado já enviado (422):**
```
PATCH http://localhost:3000/comunicados/10
X-School-Id: 4
```
```json
{ "error": "Cannot update a sent comunicado" }
```

---

## DELETE /comunicados/:id

```
DELETE http://localhost:3000/comunicados/12
X-School-Id: 4
```

**Resposta 200:**
```json
{ "message": "Comunicado destroyed successfully" }
```

---

## POST /comunicados/:id/send

Envia o comunicado. Muda status de `draft` para `sent` e enfileira `ProcessDeliveriesJob` para criar as entregas.

```
POST http://localhost:3000/comunicados/12/send
X-School-Id: 4
```

**Resposta 200:**
```json
{ "message": "Comunicado sent successfully" }
```

**Já enviado (422):**
```json
{ "error": "Comunicado is already sent" }
```

> Após a requisição, o Sidekiq precisa estar rodando para que as `Delivery`s sejam criadas.

---

## POST /comunicados/:id/read

Marca o comunicado como lido para um responsável específico. Requer o header `X-Guardian-Id`.

```
POST http://localhost:3000/comunicados/10/read
X-School-Id: 4
X-Guardian-Id: 15001
```

**Resposta 200:**
```json
{ "message": "Comunicado marked as read" }
```

**Sem entrega para esse responsável (422):**
```json
{ "error": "No delivery found for this guardian" }
```

**Sem header `X-Guardian-Id` (404):**
```json
{ "error": "Guardian not found" }
```

---

## GET /comunicados/:id/stats

Retorna estatísticas de leitura do comunicado.

```
GET http://localhost:3000/comunicados/10/stats
X-School-Id: 4
```

**Resposta 200:**
```json
{
  "total": 5000,
  "read": 1650,
  "unread": 3350,
  "read_percentage": 33.0
}
```

---

## Fluxo completo de ponta a ponta

```
1. POST /comunicados          → cria rascunho (draft)
2. PATCH /comunicados/:id     → ajusta título/conteúdo/destinatários
3. POST /comunicados/:id/send → envia (status = sent, job enfileirado)
   [Sidekiq processa ProcessDeliveriesJob → cria Deliveries]
4. POST /comunicados/:id/read → responsável confirma leitura
5. GET  /comunicados/:id/stats → escola acompanha taxa de leitura
```