$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$parts = @('-- WRATH FISCH V1.0 | generated from src | client development build')
foreach ($name in @('Adapter', 'Rules', 'Hunt', 'Statistics', 'Profile', 'Controller', 'UI')) {
    $source = Get-Content -LiteralPath (Join-Path $root "src/$name.lua") -Raw
    $parts += "local $name = (function()`n$source`nend)()`n"
}
$parts += Get-Content -LiteralPath (Join-Path $root 'src/Main.lua') -Raw
[System.IO.File]::WriteAllText((Join-Path $root 'WRATH_FISCH_V1.lua'), ($parts -join "`n"), [System.Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $root 'WRATH_FISCH_V1.lua') -Destination (Join-Path $root 'WRATH_FISCH.lua') -Force
