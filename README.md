# ServiceForge

An internal developer platform tool: a **.NET service template pack** driven by a **PowerShell CLI**. One command scaffolds a production-ready .NET microservice with structured logging, health checks, OpenTelemetry, a multi-stage Dockerfile, Kubernetes manifests, and a CI workflow already wired in.

The idea is a golden path. Instead of every team wiring up the same logging, health, container, and CI boilerplate by hand (and drifting apart while they do it), they run one command and start from a service that already follows the platform's conventions.

## Why

On a platform team you build the things other developers build on. ServiceForge is that shape of work, kept small: a template that produces a consistent, runnable service, plus the tooling that makes producing it a single step.

## Status

Early build, in sprints. Each sprint lands as a clean commit behind passing tests.

- [x] **Sprint 0** — repo, solution, and the first working slice: a .NET 8 minimal-API service with a `/healthz` liveness endpoint, built test-first (xUnit + `WebApplicationFactory`).
- [ ] **Sprint 1** — structured logging (Serilog), `/readyz` readiness, OpenTelemetry, multi-stage Dockerfile, container smoke test.
- [ ] **Sprint 2** — convert the service into a `dotnet new` template pack (`template.json`, parameterised name/port/namespace).
- [ ] **Sprint 3** — PowerShell module (`New-PlatformService`, `Test-PlatformService`) with Pester tests.
- [ ] **Sprint 4** — Kubernetes manifests, GitHub Actions CI, README quickstart.

## Layout

```
serviceforge/
  ServiceForge.sln
  src/
    ServiceForge.Service/         # the target service the template will produce
  tests/
    ServiceForge.Service.Tests/   # xUnit integration tests (in-memory host)
```

## Run it

```bash
# from the repo root
dotnet run --project src/ServiceForge.Service
# then, in another shell:
curl http://localhost:5000/healthz     # -> Healthy
```

## Test it

```bash
dotnet test
```

## Stack

.NET 8, ASP.NET Core minimal API, xUnit. PowerShell, Docker, and Kubernetes arrive in the sprints above.
