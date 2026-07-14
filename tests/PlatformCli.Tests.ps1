BeforeAll {
    $repoRoot = Split-Path -Parent $PSScriptRoot
    Import-Module (Join-Path $repoRoot 'tools' 'PlatformCli' 'PlatformCli.psd1') -Force
}

Describe 'PlatformCli module' {
    It 'exports the two public commands' {
        $commands = (Get-Command -Module PlatformCli).Name
        $commands | Should -Contain 'New-PlatformService'
        $commands | Should -Contain 'Test-PlatformService'
    }
}

Describe 'New-PlatformService' {
    It 'requires a non-empty name' {
        { New-PlatformService -Name '' } | Should -Throw
    }

    It 'scaffolds a service with substituted name and port' {
        $work = Join-Path ([System.IO.Path]::GetTempPath()) ("sf-" + [guid]::NewGuid())
        New-Item -ItemType Directory -Path $work | Out-Null
        try {
            New-PlatformService -Name 'Widgets' -OutputDirectory $work -Port 7070 -SkipGitInit | Out-Null

            $svc = Join-Path $work 'Widgets'
            Test-Path (Join-Path $svc 'Widgets.csproj') | Should -BeTrue
            (Get-Content (Join-Path $svc 'Program.cs') -Raw) | Should -Match 'ServiceName = "Widgets"'
            (Get-Content (Join-Path $svc 'Dockerfile') -Raw) | Should -Match 'EXPOSE 7070'
        }
        finally {
            Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

Describe 'Test-PlatformService' {
    It 'rejects a directory that is not a ServiceForge service' {
        $empty = Join-Path ([System.IO.Path]::GetTempPath()) ("sf-empty-" + [guid]::NewGuid())
        New-Item -ItemType Directory -Path $empty | Out-Null
        try {
            { Test-PlatformService -Path $empty } | Should -Throw
        }
        finally {
            Remove-Item $empty -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
