using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using OpenTelemetry.Metrics;
using OpenTelemetry.Resources;
using OpenTelemetry.Trace;
using Serilog;
using Serilog.Formatting.Json;

const string ServiceName = "ServiceForge.Service";

var builder = WebApplication.CreateBuilder(args);

// Structured logging: every service on the golden path logs JSON to stdout,
// so a container platform (and whatever ships the logs onward) gets machine
// readable events instead of free text.
builder.Host.UseSerilog((context, loggerConfig) => loggerConfig
    .ReadFrom.Configuration(context.Configuration)
    .Enrich.FromLogContext()
    .WriteTo.Console(new JsonFormatter()));

// Health checks back the two Kubernetes probes. Liveness answers "is the
// process up"; readiness answers "should traffic be routed here yet". The
// "ready" tag is what separates the two.
builder.Services.AddHealthChecks()
    .AddCheck("self", () => HealthCheckResult.Healthy("Service is ready."), tags: new[] { "ready" });

// OpenTelemetry: tracing and metrics with ASP.NET Core instrumentation, out
// of the box. The console exporter keeps the template self-contained; a real
// deployment swaps in an OTLP endpoint via configuration.
builder.Services.AddOpenTelemetry()
    .ConfigureResource(resource => resource.AddService(ServiceName))
    .WithTracing(tracing => tracing
        .AddAspNetCoreInstrumentation()
        .AddConsoleExporter())
    .WithMetrics(metrics => metrics
        .AddAspNetCoreInstrumentation()
        .AddConsoleExporter());

var app = builder.Build();

app.UseSerilogRequestLogging();

// Liveness: no checks, just confirms the process can serve a request.
app.MapHealthChecks("/healthz", new HealthCheckOptions { Predicate = _ => false });

// Readiness: only the checks tagged "ready" gate this endpoint.
app.MapHealthChecks("/readyz", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("ready")
});

app.MapGet("/", () => "ServiceForge service is running. See /healthz and /readyz.");

app.Run();

// Exposed so the integration test project can host the app in-memory via
// WebApplicationFactory<Program>. Required because top-level statements
// otherwise compile Program as an internal type.
public partial class Program { }
