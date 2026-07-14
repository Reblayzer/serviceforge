# Module root, used by the public functions to locate the template pack that
# ships alongside this module in the repo.
$script:ModuleRoot = $PSScriptRoot

# Dot-source private helpers first, then the public commands.
foreach ($file in Get-ChildItem -Path (Join-Path $PSScriptRoot 'Private') -Filter '*.ps1' -ErrorAction SilentlyContinue) {
    . $file.FullName
}

$public = Get-ChildItem -Path (Join-Path $PSScriptRoot 'Public') -Filter '*.ps1' -ErrorAction SilentlyContinue
foreach ($file in $public) {
    . $file.FullName
}

Export-ModuleMember -Function $public.BaseName
