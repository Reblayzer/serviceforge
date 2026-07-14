function New-PlatformService {
    <#
        .SYNOPSIS
        Scaffold a new golden-path .NET service from the ServiceForge template.

        .DESCRIPTION
        Validates the environment (.NET SDK present), ensures the sfservice
        template is installed, scaffolds the service with the given name and
        port, and initialises a git repository with a first commit.

        .EXAMPLE
        New-PlatformService -Name Payments -Port 8080

        .EXAMPLE
        New-PlatformService Billing -OutputDirectory ./services -Port 9090 -SkipGitInit
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string] $Name,

        [Parameter(Position = 1)]
        [string] $OutputDirectory = (Get-Location).Path,

        [ValidateRange(1, 65535)]
        [int] $Port = 8080,

        [string] $TemplatePath,

        [switch] $SkipGitInit
    )

    Assert-Command -Name 'dotnet' -Hint 'Install the .NET 8 SDK: https://dotnet.microsoft.com/download'

    if (-not $TemplatePath) {
        $TemplatePath = Join-Path $script:ModuleRoot '..' '..' 'templates' 'service'
    }
    Install-ServiceTemplate -TemplatePath $TemplatePath

    $target = Join-Path $OutputDirectory $Name
    if (Test-Path $target) {
        throw "Target directory already exists: $target"
    }

    if (-not $PSCmdlet.ShouldProcess($target, "Scaffold ServiceForge service '$Name' on port $Port")) {
        return
    }

    & dotnet new sfservice -n $Name -o $target --port $Port 2>&1 | Write-Verbose
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet new sfservice failed with exit code $LASTEXITCODE"
    }

    if (-not $SkipGitInit -and (Get-Command git -ErrorAction SilentlyContinue)) {
        Push-Location $target
        try {
            & git init -q
            & git add -A
            & git commit -q -m "Initial scaffold of $Name from ServiceForge"
        }
        finally {
            Pop-Location
        }
    }

    Write-Host "Created service '$Name' at $target (port $Port)."
    return Get-Item $target
}
