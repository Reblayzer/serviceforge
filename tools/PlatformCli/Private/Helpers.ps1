# Private helpers shared by the public commands. Not exported.

function Assert-Command {
    <#
        .SYNOPSIS
        Throw a clear error if a required external command is not on PATH.
    #>
    param(
        [Parameter(Mandatory)] [string] $Name,
        [string] $Hint
    )
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command '$Name' was not found on PATH. $Hint"
    }
}

function Install-ServiceTemplate {
    <#
        .SYNOPSIS
        Ensure the sfservice dotnet new template is installed from the given path.
        Installing an already-installed path is a no-op, so this is safe to call
        on every scaffold.
    #>
    param(
        [Parameter(Mandatory)] [string] $TemplatePath
    )
    if (-not (Test-Path $TemplatePath)) {
        throw "ServiceForge template not found at '$TemplatePath'."
    }
    & dotnet new install $TemplatePath --force 2>&1 | Write-Verbose
}
