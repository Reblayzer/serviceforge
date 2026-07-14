var builder = WebApplication.CreateBuilder(args);

// Health checks are part of the golden path: every service ServiceForge
// scaffolds exposes a liveness endpoint out of the box, so the Kubernetes
// probes in the template have something to talk to.
builder.Services.AddHealthChecks();

var app = builder.Build();

// Liveness: is the process up and able to serve requests at all.
app.MapHealthChecks("/healthz");

app.MapGet("/", () => "ServiceForge service is running. See /healthz.");

app.Run();

// Exposed so the integration test project can host the app in-memory via
// WebApplicationFactory<Program>. Required because top-level statements
// otherwise compile Program as an internal type.
public partial class Program { }
