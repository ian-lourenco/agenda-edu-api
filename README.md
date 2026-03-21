# Agenda Edu API

API REST para gerenciamento de comunicados escolares. Permite criar, enviar e acompanhar comunicados destinados a responsáveis de alunos, com suporte a envio em massa via processamento assíncrono.

---

## Stack

| Tecnologia | Versão | Uso |
|---|---|---|
| Ruby | 3.x | Linguagem |
| Rails | 8.1 | Framework API-only |
| PostgreSQL | 15+ | Banco de dados |
| Redis | 7+ | Backend do Sidekiq |
| Sidekiq | 7.x | Processamento de jobs assíncronos |
| RSpec | 3.x | Testes |
| ActiveStorage | — | Anexos nos comunicados |

---

## Pré-requisitos

- Ruby 3.x
- PostgreSQL rodando localmente
- Redis rodando localmente
- Bundler (`gem install bundler`)

---

## Configuração

Escolha entre rodar via **Docker Compose** (recomendado, sem instalar nada localmente) ou **localmente**.

---

### Opção A — Docker Compose

#### 1. Clonar e configurar variáveis

```bash
$clone o repositório$
cp .env.example .env   # ajuste DB_USER / DB_PASS se quiser
```

#### 2. Subir os serviços

```bash
docker compose up --build
```

Isso irá:
- Construir a imagem de desenvolvimento (`Dockerfile.dev`)
- Subir PostgreSQL 16 e Redis 7
- Aguardar os healthchecks de postgres e redis antes de iniciar a app e o Sidekiq
- Rodar `db:prepare` automaticamente (cria banco + executa migrations)

A API estará disponível em `http://localhost:3000`.

#### 3. Popular o banco com dados de seed (opcional, primeira vez)

Em outro terminal:

```bash
docker compose exec app bin/rails db:seed
```

> Seeds são destrutivos (apagam e reinserem tudo). Não rode novamente se quiser preservar dados.

#### 4. Parar os serviços

```bash
docker compose down          # para e remove containers
docker compose down -v       # também remove volumes (apaga o banco)
```

---

### Opção B — Instalação local

#### 1. Clonar o repositório

```bash
git clone <url-do-repositorio>
cd agenda_edu_api
```

#### 2. Instalar dependências

```bash
bundle install
```

#### 3. Variáveis de ambiente

Copie o arquivo de exemplo e preencha com seus dados locais:

```bash
cp .env.example .env
```

Edite o `.env`:

```env
DB_HOST=localhost
DB_USER=seu_usuario_postgres
DB_PASS=sua_senha_postgres
REDIS_URL=redis://localhost:6379/0
```

#### 4. Banco de dados

```bash
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed   # popula com 3 escolas, 10k alunos, 15k responsáveis
```

#### 5. Iniciar o servidor

```bash
bin/rails server
```

A API estará disponível em `http://localhost:3000`.

#### 6. Iniciar o Sidekiq (necessário para envio de comunicados)

Em outro terminal:

```bash
bundle exec sidekiq
```

---

## Testes

**Localmente:**

```bash
bundle exec rspec
```

**Via Docker:**

```bash
docker compose exec app bundle exec rspec
```

Para rodar com formatação detalhada:

```bash
bundle exec rspec --format documentation
```

---

## Endpoints

O contexto de escola é passado via header em todas as requisições:

```
X-School-Id: <id_da_escola>
```

Para confirmação de leitura, o header de responsável também é necessário:

```
X-Guardian-Id: <id_do_responsavel>
```

| Método | Rota | Descrição |
|---|---|---|
| `GET` | `/comunicados` | Lista comunicados da escola |
| `POST` | `/comunicados` | Cria novo comunicado (rascunho) |
| `GET` | `/comunicados/:id` | Exibe um comunicado |
| `PATCH` | `/comunicados/:id` | Atualiza comunicado (somente rascunhos) |
| `DELETE` | `/comunicados/:id` | Remove comunicado |
| `POST` | `/comunicados/:id/send` | Envia comunicado e dispara entregas |
| `POST` | `/comunicados/:id/read` | Marca comunicado como lido pelo responsável |
| `GET` | `/comunicados/:id/stats` | Estatísticas de leitura do comunicado |

Consulte [payloads.md](payloads.md) para exemplos de requisição e resposta.

---

## Arquitetura

```
app/
├── controllers/     # Lean controllers — delegam lógica para services
├── services/        # Service Objects — lógica de negócio isolada
├── queries/         # Query Objects — consultas complexas reutilizáveis
├── serializers/     # Plain Ruby Serializers — serialização explícita
├── jobs/            # Background jobs via Sidekiq
└── models/          # ActiveRecord — validações e associações
```

Consulte [decisions.md](decisions.md) para decisões arquiteturais e trade-offs.
