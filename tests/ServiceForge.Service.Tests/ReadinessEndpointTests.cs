using System.Net;
using Microsoft.AspNetCore.Mvc.Testing;

namespace ServiceForge.Service.Tests;

public class ReadinessEndpointTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;

    public ReadinessEndpointTests(WebApplicationFactory<Program> factory)
    {
        _factory = factory;
    }

    [Fact]
    public async Task Readyz_returns_200_ok()
    {
        var client = _factory.CreateClient();

        var response = await client.GetAsync("/readyz");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Readyz_reports_healthy_status()
    {
        var client = _factory.CreateClient();

        var body = await client.GetStringAsync("/readyz");

        Assert.Contains("Healthy", body);
    }
}
