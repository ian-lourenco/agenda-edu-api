# Decisões Arquiteturais

---

## Diagrama ER

```mermaid
erDiagram
    SCHOOLS {
        bigint id PK
        string name
        string code
    }

    TURMAS {
        bigint id PK
        bigint school_id FK
        string name
        string code
    }

    STUDENTS {
        bigint id PK
        string name
        string email
        string phone
    }

    GUARDIANS {
        bigint id PK
        string name
        string email
        string phone
    }

    STUDENT_TURMAS {
        bigint student_id FK
        bigint turma_id FK
    }

    STUDENT_GUARDIANS {
        bigint student_id FK
        bigint guardian_id FK
    }

    COMUNICADOS {
        bigint id PK
        bigint school_id FK
        string title
        text content
        integer status
    }

    COMUNICADO_RECIPIENTS {
        bigint id PK
        bigint comunicado_id FK
        string recipient_type
        bigint recipient_id
    }

    DELIVERIES {
        bigint id PK
        bigint comunicado_id FK
        bigint guardian_id FK
        datetime read_at
    }

    SCHOOLS ||--o{ TURMAS : "tem"
    SCHOOLS ||--o{ COMUNICADOS : "tem"
    TURMAS ||--o{ STUDENT_TURMAS : "tem"
    STUDENTS ||--o{ STUDENT_TURMAS : "pertence a"
    STUDENTS ||--o{ STUDENT_GUARDIANS : "tem"
    GUARDIANS ||--o{ STUDENT_GUARDIANS : "é responsável de"
    COMUNICADOS ||--o{ COMUNICADO_RECIPIENTS : "tem"
    COMUNICADOS ||--o{ DELIVERIES : "gera"
    GUARDIANS ||--o{ DELIVERIES : "recebe"
```

> Para visualizar: cole o bloco acima em [mermaid.live](https://mermaid.live) ou use uma extensão Mermaid no VS Code.

---

## Decisões e Trade-offs

### 1. Header-based context (`X-School-Id` / `X-Guardian-Id`) em vez de JWT

**Decisão:** contexto de escola e responsável chegam via headers HTTP, sem autenticação real.

**Por quê:** não há exigencia de autenticação. Headers simplificam os testes e eliminam a necessidade de um fluxo de login. Em produção, isso seria substituído por JWT ou OAuth.

**Trade-off:** sem autenticação, qualquer cliente que saiba um `school_id` pode acessar qualquer escola. Para um MVP é válido.

---

### 2. `ComunicadoRecipient` polimórfico em vez de três tabelas de destino

**Decisão:** uma única tabela `comunicado_recipients` com `recipient_type` (`School`, `Turma`, `Student`) e `recipient_id`.

**Por quê:** um comunicado pode ser destinado a qualquer combinação de escola inteira, turmas específicas e alunos específicos. Três tabelas separadas (`comunicado_schools`, `comunicado_turmas`, `comunicado_students`) resolveriam o mesmo problema mas adicionariam joins e duplicação de lógica (Aqui acredito que tomaria muito tempo).

**Trade-off:** associações polimórficas não têm FK real no banco, pode significar menos integridade "fisica" no banco. Resolvo em parte com validação no modelo (`inclusion: { in: RECIPIENT_TYPES }`).

---

### 3. `Delivery` separada do `ComunicadoRecipient`

**Decisão:** o destino do comunicado (`ComunicadoRecipient`) é separado da entrega individual (`Delivery`).

**Por quê:** um comunicado pode ser enviado para "Turma 3A", mas a entrega é para cada responsável individualmente. A separação permite rastrear leitura por responsável sem alterar a configuração de destino original.

**Trade-off:** exige um job de processamento (`ProcessDeliveriesJob`) para materializar as entregas a partir dos destinatários. Aumenta a complexidade mas é necessário para volume.

---

### 4. `insert_all` com `unique_by` para criação em massa de deliveries

**Decisão:** o job usa `Delivery.insert_all(batch, unique_by: %i[comunicado_id guardian_id])` em vez de `create` individual.

**Por quê:** um comunicado escolar pode ter 5.000–15.000 responsáveis. `insert_all` envia um único `INSERT ... VALUES (...)` por batch de 1.000 registros em vez de N queries individuais, para grandes volumes acredito que valha o revés.

**Trade-off:** `insert_all` ignora callbacks e validações ActiveRecord. A integridade é garantida pelo índice `UNIQUE` no banco, que rejeita duplicatas silenciosamente (`ON CONFLICT DO NOTHING`). Documentado com comentário `rubocop:disable` explícito.

---

### 5. `Set` para deduplicação de responsáveis em `RecipientsQuery`

**Decisão:** ao calcular quem recebe um comunicado, os IDs de responsáveis são acumulados em um `Set` em vez de um `Array`.

**Por quê:** um responsável pode ser pai de dois alunos na mesma escola, um na Turma A, outro na Turma B. Se o comunicado tem ambas as turmas como destinatárias, esse responsável apareceria duas vezes em um array. O `Set` deduplica em O(1) sem precisar de `.uniq` posterior.

---

### 6. Service Objects, Query Objects e Serializers como classes Ruby puras

**Decisão:** lógica de negócio em `app/services/`, consultas em `app/queries/`, serialização em `app/serializers/`, todos com classes base `ApplicationService`, `ApplicationQuery`, `ApplicationSerializer`.

**Por quê:** mantém os controllers leves, facilita testes unitários isolados de cada camada e torna o código mais semântico.

**Trade-off:** mais arquivos e mais indireção. Para uma API pequena isso pode parecer overkill, mas escala bem com o crescimento do domínio (além de facilitar o desenvolvimento para outros devs, na minha opinião).

---

### 7. Sidekiq + Redis em vez de SolidQueue

**Decisão:** o `config/application.rb` usa Sidekiq como adapter de jobs.

**Por quê:** para volume alto de deliveries, acredito que seja mais fluido e vem com uma UI de monitoramento (`/sidekiq`). SolidQueue usa banco de dados como backend (eu teria que setar outro banco se fosse para fazer corretamente e isso levaria tempo), o que pode significar concorrência se usar o mesmo BD da API.

**Trade-off:** adiciona Redis como dependência de infra. Em ambientes simples (sem muito volume), SolidQueue seria suficiente e eliminaria essa dependência, usando o mesmo BD

---

## Pontos de Melhoria (Não foram feitos por trade-off ou tempo)

| # | Melhoria | Justificativa |
|---|---|---|
| 1 | **Autenticação real (JWT/OAuth)** | Os headers `X-School-Id` / `X-Guardian-Id` não têm controle de acesso. Em produção, qualquer um pode fingir ser qualquer escola. |
| 2 | **Documentação OpenAPI/Swagger** | A gem `rswag` ou `openapi_rails` geraria documentação interativa a partir dos specs, facilitando integração por outros times. |
| 3 | **Paginação nos endpoints de listagem** | `GET /comunicados` retorna todos os comunicados. Com volume alto, seria necessário paginação (a gem `kaminari` já está no Gemfile, infelizmente percebi que não daria tempo). |
| 4 | **Notificações push** | Hoje o sistema apenas registra leitura. Uma camada de mensageria com integracão externa seria interessante. |
| 5 | **Rate limiting** | Sem controle de taxa, um cliente pode fazer flood de requisições |
| 6 | **Monitoramento e observabilidade** | Adicionar NewRelic, Datadog e logs estruturados para produção. |
| 7 | **Busca e filtros nos comunicados** | Filtrar por status, data, texto do título. Poderia ser implementado com Query Objects parametrizados ou Ransack via Arel. |