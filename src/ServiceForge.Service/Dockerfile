# Multi-stage build: SDK image compiles and publishes, the lean ASP.NET
# runtime image ships. Keeps the final image small and free of build tools.
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Restore first, as its own layer, so a code-only change doesn't re-restore.
COPY ServiceForge.Service.csproj ./
RUN dotnet restore

COPY . ./
RUN dotnet publish -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
COPY --from=build /app ./

# Listen on 8080 and run as the image's non-root user.
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
USER app

ENTRYPOINT ["dotnet", "ServiceForge.Service.dll"]
