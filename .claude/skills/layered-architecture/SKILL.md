---
name: layered-architecture
description: Re-layer a codebase into clean layers — handlers, services (concrete, no traits), repositories (trait-based for swappable storage), state, responses, and DTOs. Use when structuring a new service, refactoring a tangled/monolithic codebase into layers, or enforcing separation between transport, business logic, and persistence.
---

# Layered Architecture

Split an HTTP/RPC service into horizontal layers with one-directional dependencies. Framework-agnostic (examples use Rust/Axum). Behavior-preserving when refactoring.

## When to use

- New backend service, or refactoring a tangled/monolithic one into layers.
- User asks to "re-layer", or split into handlers/services/repositories/DTOs.

## Don't use when

- Non-service code (libraries, CLIs, batch scripts) with no transport/persistence split.
- A single small module where layering adds more ceremony than value.

## Layers

Dependencies flow **down only**: `handlers → services → repositories`. Lower layers never import higher ones.

| Layer | Trait? | Responsibility | Knows about |
|-------|--------|----------------|-------------|
| **handlers** | no | Transport adapter: parse request, extract `state`, call a service, map result to `response`. No business logic, no SQL. | dtos, response, state, services |
| **services** | **no — concrete structs** | Business logic, orchestration, validation, transactions. Depend on repository *traits*, never concrete impls. Return domain errors, not HTTP types. | repository traits, dtos, domain |
| **repositories** | **yes — trait + impl** | Persistence behind a trait (`UserRepository`); concrete impl (`PgUserRepository`) hidden behind it. The seam for swapping/mocking storage. | domain models, storage client |
| **state** | no | DI container (`AppState`): holds constructed services, config, pools. Injected into handlers via extractor; no globals. | services, config |
| **response** | no | Outbound HTTP shapes + the *only* place errors map to status/body. | dtos, error types |
| **dtos** | no | Request/serializable-output types. Validate shape, not business rules. Kept separate from domain models; convert at the service boundary via `From`/`TryFrom`. | serde only |

Key invariants: services concrete, repositories trait-backed, handlers thin, DTOs ≠ domain, errors→HTTP only in `response`, wiring only in `state`/`main.rs`.

## Target structure

```
src/
  main.rs            // build state, wire repos→services, start server
  state.rs           // AppState { services... }, config, pools
  handlers/          // one module per resource; thin transport
  services/          // concrete structs: UserService<R: UserRepository>
  repositories/      // trait UserRepository + PgUserRepository
  dtos/              // request/response shapes (serde)
  response/          // HTTP response + error→status mapping
  domain/            // internal models, domain errors (optional)
```

## Workflow

1. **Inventory** resources/endpoints and where each concern currently lives.
2. **Define repository traits** per aggregate; move all persistence behind them.
3. **Extract services** as concrete structs over those traits; move logic out of handlers.
4. **Thin handlers** to extract → call → map.
5. **Separate DTOs** from domain; add boundary conversions.
6. **Centralize** error→status mapping in `response`.
7. **Wire** state + `main.rs`; inject repo impls into services.
8. **Verify** build + tests after each move (refactor is behavior-preserving).

## Testing

The repository trait is the seam that makes each layer testable. Aim for a pyramid: many fast service unit tests, fewer repo integration tests, few handler/e2e tests.

| Layer | Type | How |
|-------|------|-----|
| **services** | unit | Inject a fake repo (impl the trait, e.g. in-memory or `mockall`). No DB. Test logic, validation, error paths. |
| **repositories** | integration | Test the concrete impl against a real DB (`testcontainers` / ephemeral Postgres). Verify SQL + mapping only. |
| **handlers** | integration | Build a test `AppState` wired to fakes; drive via `oneshot`/`tower::ServiceExt` or `reqwest`. Assert status + body. |
| **dtos / response** | unit | (De)serialization, `From`/`TryFrom`, error→status mapping. |

Placement: unit tests in `#[cfg(test)] mod tests` next to the code; integration tests in `tests/` with fixtures in `tests/common/`.

```rust
// service unit test: fake repo, no DB
struct InMemUserRepo { users: Mutex<HashMap<Uuid, User>> }
#[async_trait]
impl UserRepository for InMemUserRepo { /* ... */ }

#[tokio::test]
async fn rejects_duplicate_email() {
    let svc = UserService::new(InMemUserRepo::default());
    svc.create(dto_alice()).await.unwrap();
    assert!(matches!(svc.create(dto_alice()).await, Err(UserError::Duplicate)));
}
```

## Checklist

- Dependencies flow down only; no upward imports.
- Services concrete; repositories trait-backed.
- Handlers free of business logic and SQL.
- DTOs separate from domain, converted at the boundary.
- Errors mapped to HTTP only in `response`.
- State injects services; no globals.
- Each file one responsibility; build + tests green.
- Services tested with fake repos; repos against real DB; handlers via test state.
