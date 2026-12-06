# EnfermedadesApp

Phoenix 1.8 application implementing **Hexagonal Architecture (Ports & Adapters)**, **Domain-Driven Design (DDD)**, and **CQRS** for **Users** and **Enfermedades** management, exposing both an OpenAPI-documented REST API and an interactive Phoenix LiveView Web UI.

## Architecture Layers

- **Domain (`lib/enfermedades_app/domain/`)**: Entities (`User`, `Enfermedad`), Value Objects, Enums (`UserRoleEnum`, `UserStatusEnum`, `NivelGravedadEnum`), Domain Exceptions, Domain Events, and Repository/Security Ports.
- **Application (`lib/enfermedades_app/application/`)**: Inbound/Outbound Ports, DTOs, Mappers, CQRS Commands & Queries, and Application Service facades (`UserApplicationService`, `EnfermedadApplicationService`).
- **Infrastructure (`lib/enfermedades_app/infrastructure/`)**: PostgreSQL/Ecto schemas, persistence mappers & adapters (`UserPostgresAdapter`, `EnfermedadPostgresAdapter`), Guardian JWT + Bcrypt security plugs, and HTTP REST controllers/DTOs/mappers.
- **Web (`lib/enfermedades_app_web/`)**: Router, OpenAPI `ApiSpec`, `SessionController`, `AuthHook`, navigation `Layouts`, and modular LiveViews (`LoginLive`, `DashboardLive`, `UsersLive`, `EnfermedadesLive`).

## Environment Setup (`.env` & PostgreSQL)

1. **Ensure PostgreSQL is running.**
   In `dev` and `test`, `config/runtime.exs` automatically loads `.env` if present (`.gitignore` excludes `.env`). Without `DATABASE_URL`, `config/dev.exs` defaults to:
   - Username / Password: `postgres` / `postgres`
   - Host: `localhost`
   - Database: `enfermedades_app_dev`

   Example `.env` for local development:

   ```dotenv
   DATABASE_URL=ecto://postgres:postgres@localhost/enfermedades_app_dev
   GUARDIAN_SECRET_KEY=replace_with_at_least_64_character_secret_key_for_jwt_signing
   PORT=4000
   ```

   Production also requires `SECRET_KEY_BASE` (generate with `mix phx.gen.secret`), `DATABASE_URL`, and `GUARDIAN_SECRET_KEY`.

2. **Install dependencies, set up the database, and build assets:**

   ```bash
   mix setup
   ```

   Or run database initialization separately (`ecto.create`, `ecto.migrate`, and `priv/repo/seeds.exs`):

   ```bash
   mix deps.get
   mix ecto.setup
   ```

   `priv/repo/seeds.exs` seeds:
   - Roles: `Admin` (`1`), `User` (`2`), `Estudiante` (`3`)
   - Default active admin: `admin@crud.com` / `Admin123*`
   - Sample `enfermedades` records (`Gripe común`, `COVID-19`, `Varicela`, `Hipertensión arterial`, `Diabetes tipo 2`, `Resfriado común`)

3. **Start the Phoenix server:**

   ```bash
   mix phx.server
   ```

   Visit [`http://localhost:4000`](http://localhost:4000).

## REST API & Swagger UI (`/swaggerui`)

- **Interactive Swagger UI**: [`http://localhost:4000/swaggerui`](http://localhost:4000/swaggerui)
- **OpenAPI 3.0 JSON Spec**: [`http://localhost:4000/api/openapi`](http://localhost:4000/api/openapi)

### Key Endpoints

| Scope / Auth | Method & Path | Description |
| --- | --- | --- |
| Public | `POST /api/users/login` | Authenticate & receive Bearer JWT |
| Public | `POST /api/users` | Register a new user |
| Authenticated (`Bearer JWT`) | `GET /api/users`, `GET /api/users/:id`, `PUT/PATCH /api/users/:id`, `PATCH /api/users/:id/password` | User read, update, and password change |
| Admin (`role: admin`) | `DELETE /api/users/:id`, `PATCH /api/users/:id/activate`, `PATCH /api/users/:id/deactivate` | User deletion & activation lifecycle |
| Authenticated (`Bearer JWT`) | `GET /api/enfermedades`, `GET /api/enfermedades/nombre/:nombre`, `GET /api/enfermedades/:id` | List/filter & inspect enfermedades |
| Admin (`role: admin`) | `POST /api/enfermedades`, `PUT/PATCH /api/enfermedades/:id`, `DELETE /api/enfermedades/:id` | Create, update & delete enfermedades |

In Swagger UI, click **Authorize** and paste the JWT returned by `POST /api/users/login` to call protected endpoints.

## Phoenix LiveView Web UI

- **`/login`** (`LoginLive`): Authenticates credentials via `UserAuthPort` and stores the Guardian JWT in the browser cookie session (`POST /session`, `DELETE /session`).
- **`/`** (`DashboardLive`): Authenticated overview workspace with navigation to Users, Enfermedades, and Swagger UI.
- **`/users`** (`UsersLive`): Full CRUDL table with LiveView streams, search/status/role filtering, exact email lookup, create/edit panels, password change, and admin activate/deactivate/delete actions.
- **`/enfermedades`** (`EnfermedadesLive`): Full CRUDL catalog with LiveView streams, search + `nivel_gravedad` / `es_contagiosa` / `es_cubierta_por_pos` filters, exact `nombre` lookup, detail view, and admin create/edit/delete forms.

## Docker & Production Release

Build and start PostgreSQL + the Phoenix release container with automatic migrations and seed data:

```bash
docker compose up --build
```

Or build and run the image directly with `Dockerfile`:

```bash
docker build -t enfermedades_app .
docker run -p 4000:4000 \
  -e DATABASE_URL=ecto://USER:PASS@HOST/DATABASE \
  -e DATABASE_SSL=true \
  -e SECRET_KEY_BASE="$(mix phx.gen.secret)" \
  -e GUARDIAN_SECRET_KEY="your_64_char_jwt_secret" \
  enfermedades_app
```

To run migrations or seeds manually inside the container:

```bash
/app/bin/migrate
/app/bin/enfermedades_app eval "EnfermedadesApp.Release.seed()"
```

## CI/CD & Render Deployment

- **Blueprint**: [`render.yaml`](render.yaml) provisions the managed PostgreSQL database (`enfermedades-db`) and Docker web service (`enfermedades-app`) with health checks on `/api/openapi`.
- **Container startup**: [`rel/overlays/bin/start_with_migrate`](rel/overlays/bin/start_with_migrate) (`/app/bin/start_with_migrate`) runs pending Ecto migrations and seeds before booting the Phoenix server.
- **Pipeline**: [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml) runs `mix compile --warnings-as-errors`, `mix format --check-formatted`, and `mix test` against PostgreSQL 16, verifies the Docker build, and triggers Render deploys on pushes to `main`.

### Render Setup

1. Create a **Blueprint** in Render pointing to this repository (`render.yaml`).
2. Once the `enfermedades-app` service exists, copy its **Deploy Hook** URL (**Settings → Deploy Hook**).
3. Add that URL as the `RENDER_DEPLOY_HOOK_URL` secret in your GitHub repository (**Settings → Secrets and variables → Actions**).

## Quality & Tests

```bash
mix compile --warnings-as-errors
mix format --check-formatted
mix test
mix precommit
```
