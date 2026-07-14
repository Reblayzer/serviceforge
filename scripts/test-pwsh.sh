#!/usr/bin/env bash
# Run the PowerShell module's Pester suite. Assumes pwsh is on PATH
# (preinstalled on GitHub Actions ubuntu runners; installed user-local for
# local dev). Fails the build if any test fails.
set -euo pipefail

cd "$(dirname "$0")/.."

pwsh -NoProfile -Command "
  \$config = New-PesterConfiguration
  \$config.Run.Path = 'tests/PlatformCli.Tests.ps1'
  \$config.Output.Verbosity = 'Detailed'
  \$config.Run.Exit = \$true
  Invoke-Pester -Configuration \$config
"
