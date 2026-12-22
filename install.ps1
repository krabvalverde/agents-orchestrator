# Copia a skill e os agentes para ~/.claude e mantem o bloco do orquestrador no CLAUDE.md global.
# Pode rodar de novo a cada mudanca: so o bloco entre os marcadores e trocado.
# Texto sem acentos de proposito: o PowerShell 5.1 le .ps1 sem BOM como ANSI.
param([string]$Destino = (Join-Path $env:USERPROFILE '.claude'))
$ErrorActionPreference = 'Stop'

$skill = Join-Path $Destino 'skills\orquestrador-agentes'
$agentes = Join-Path $Destino 'agents'
New-Item -ItemType Directory -Force -Path $skill, $agentes | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'skills\orquestrador-agentes\*') $skill -Recurse -Force
Copy-Item (Join-Path $PSScriptRoot 'agents\orquestrador-*.md') $agentes -Force

$md = Join-Path $Destino 'CLAUDE.md'
$bloco = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'claude-md.md')).Replace("`r`n", "`n").Trim()
$atual = if (Test-Path $md) { [IO.File]::ReadAllText($md) } else { '' }
$padrao = '(?s)<!-- orquestrador-agentes:inicio -->.*?<!-- orquestrador-agentes:fim -->'
$achado = [regex]::Match($atual, $padrao)

if ($achado.Success) { $novo = $atual.Replace($achado.Value, $bloco) }
else { $novo = ($atual.TrimEnd() + "`n`n" + $bloco + "`n").TrimStart() }

if ($novo -cne $atual) {
    if (Test-Path $md) { Copy-Item $md "$md.bak" -Force }
    [IO.File]::WriteAllText($md, $novo, (New-Object Text.UTF8Encoding($false)))
    "CLAUDE.md atualizado: $md"
} else { 'CLAUDE.md ja estava em dia.' }
"Skill e agentes instalados em $Destino"
