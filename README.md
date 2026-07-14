# ServiceForge

[![CI](https://github.com/Reblayzer/serviceforge/actions/workflows/ci.yml/badge.svg)](https://github.com/Reblayzer/serviceforge/actions/workflows/ci.yml)

An internal developer platform tool: a **.NET service template pack** driven by a **PowerShell CLI**. One command scaffolds a production-ready .NET microservice with structured logging, health checks, OpenTelemetry, a multi-stage Dockerfile, Kubernetes manifests, and a CI workflow already wired in.

The idea is a golden path. Instead of every team wiring up the same logging, health, container, and CI boilerplate by hand (and drifting apart while they do it), they run one command and start from a service that already follows the platform's conventions.

## Why

On a platform team you build the things other developers build on. ServiceForge is that shape of work, kept small: a template that produces a consistent, runnable service, plus the PowerShell tooling that makes producing and checking it a single step.

## What you get

A scaffolded service ships with, out of the box:

- **Minimal-API .NET 8** service, ready to run.
- **Structured logging** (Serilog, JSON to stdout).
- **Liveness `/healthz` and readiness `/readyz`** endpoints, split the way Kubernetes expects.
- **OpenTelemetry** tracing and metrics with ASP.NET Core instrumentation.
- **Multi-stage Dockerfile** with a non-root runtime image.
- **Kubernetes manifests** (Deployment + Service) with probes wired to the health endpoints.

## Quickstart

### Scaffold a service with the PowerShell CLI

```powershell
Import-Module ./tools/PlatformCli/PlatformCli.psd1

# Scaffold a new service (installs the template on first use, then git-inits it)
New-PlatformService -Name Payments -Port 8080

# Smoke-test it in a container: build image, run it, assert both probes answer
Test-PlatformService -Path ./Payments -Port 8080
```

### Or use the `dotnet new` template directly

```bash
dotnet new install ./templates/service
dotnet new sfservice -n Payments --port 8080 --namespace platform-apps
```

Parameters: `-n` sets the service name (and renames the project, Dockerfile
references, and Kubernetes resource names), `--port` sets the listen port, and
`--namespace` sets the Kubernetes namespace.

### Run and probe the reference service

```bash
dotnet run --project src/ServiceForge.Service
curl http://localhost:5000/healthz   # -> Healthy
curl http://localhost:5000/readyz    # -> Healthy
```

## Layout

```
serviceforge/
  ServiceForge.sln
  src/ServiceForge.Service/          # reference service (what the template produces)
  tests/ServiceForge.Service.Tests/  # xUnit integration tests (in-memory host)
  tests/PlatformCli.Tests.ps1        # Pester tests for the CLI
  templates/service/                 # the dotnet new template pack (sfservice)
    .template.config/template.json
    k8s/                             # Deployment + Service manifests
  tools/PlatformCli/                 # PowerShell module (New-/Test-PlatformService)
  scripts/                           # smoke.sh, test-template.sh, test-pwsh.sh
  .github/workflows/ci.yml
```

## Testing

```bash
dotnet test                    # xUnit integration tests
bash scripts/test-template.sh  # install template, scaffold, assert substitution, build
bash scripts/test-pwsh.sh      # Pester tests for the PowerShell module
bash scripts/smoke.sh          # build image, run container, assert /healthz and /readyz
```

CI runs all four on every push and pull request.

## Stack

.NET 8, ASP.NET Core minimal API, Serilog, OpenTelemetry, xUnit. PowerShell 7 + Pester for the CLI. Docker and Kubernetes for packaging and deployment. GitHub Actions for CI.

## Local development notes

- The CLI module needs the .NET 8 SDK on PATH; `Test-PlatformService` needs Docker.
- `New-PlatformService` installs (or force-updates) the `sfservice` template from this repo on each run, so the template you edit is always the one used.
