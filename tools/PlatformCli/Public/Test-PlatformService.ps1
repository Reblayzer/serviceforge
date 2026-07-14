function Test-PlatformService {
    <#
        .SYNOPSIS
        Smoke-test a scaffolded ServiceForge service in a container.

        .DESCRIPTION
        Builds the service image, runs it, and confirms the liveness (/healthz)
        and readiness (/readyz) endpoints answer with "Healthy". The container is
        always removed afterwards.

        .EXAMPLE
        Test-PlatformService -Path ./Payments -Port 8080
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateScript({ Test-Path $_ })]
        [string] $Path,

        [ValidateRange(1, 65535)]
        [int] $Port = 8080,

        [int] $TimeoutSeconds = 30
    )

    Assert-Command -Name 'docker' -Hint 'Install Docker to run the container smoke check.'

    if (-not (Test-Path (Join-Path $Path 'Dockerfile'))) {
        throw "No Dockerfile found in '$Path'. Is this a ServiceForge service?"
    }

    $name = [System.IO.Path]::GetFileName((Resolve-Path $Path).Path).ToLower()
    $image = "serviceforge-smoke:$name"
    $container = "serviceforge-smoke-$name"

    try {
        Write-Host '==> building image'
        & docker build -t $image $Path 2>&1 | Write-Verbose
        if ($LASTEXITCODE -ne 0) { throw 'docker build failed.' }

        Write-Host '==> starting container'
        & docker run -d --name $container -p "$($Port):8080" $image 2>&1 | Write-Verbose
        if ($LASTEXITCODE -ne 0) { throw 'docker run failed.' }

        $live = $false
        for ($i = 0; $i -lt $TimeoutSeconds; $i++) {
            try {
                $probe = Invoke-WebRequest -Uri "http://localhost:$Port/healthz" -UseBasicParsing -TimeoutSec 2
                if ($probe.StatusCode -eq 200) { $live = $true; break }
            }
            catch {
                Start-Sleep -Seconds 1
            }
        }
        if (-not $live) { throw '/healthz did not become available in time.' }

        $health = (Invoke-WebRequest "http://localhost:$Port/healthz" -UseBasicParsing).Content
        $ready = (Invoke-WebRequest "http://localhost:$Port/readyz" -UseBasicParsing).Content

        if ($health -eq 'Healthy' -and $ready -eq 'Healthy') {
            Write-Host 'PASS: container is live and ready.'
            return $true
        }
        throw "Unexpected health output: /healthz='$health' /readyz='$ready'."
    }
    finally {
        & docker rm -f $container 2>&1 | Out-Null
    }
}
