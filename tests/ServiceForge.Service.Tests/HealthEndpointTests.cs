using System.Net;
using Microsoft.AspNetCore.Mvc.Testing;

namespace ServiceForge.Service.Tests;

public class HealthEndpointTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;

    public HealthEndpointTests(WebApplicationFactory<Program> factory)
    {
        _factory = factory;
    }

    [Fact]
    public async Task Healthz_returns_200_ok()
    {
        var client = _factory.CreateClient();

        var response = await client.GetAsync("/healthz");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Healthz_reports_healthy_status()
    {
        var client = _factory.CreateClient();

        var body = await client.GetStringAsync("/healthz");

        Assert.Contains("Healthy", body);
    }
}
