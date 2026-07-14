@{
    RootModule        = 'PlatformCli.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = '6f2a1c94-8d3e-4f0b-9a7c-2e5b1d4a9f30'
    Author            = 'Alexandro Bolfa'
    Description       = 'ServiceForge platform CLI: scaffold and smoke-test golden-path .NET services.'
    PowerShellVersion = '7.0'
    FunctionsToExport = @('New-PlatformService', 'Test-PlatformService')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{
        PSData = @{
            Tags       = @('platform', 'dotnet', 'scaffolding', 'developer-experience')
            ProjectUri = 'https://github.com/Reblayzer/serviceforge'
        }
    }
}
