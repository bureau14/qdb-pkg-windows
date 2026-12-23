[CmdletBinding()]
param(
    [string]$Path = $env:WINSW_PATH
)

$ErrorActionPreference = 'Stop'

if (-not $Path -or -not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    throw "WINSW_PATH must point to the WinSW executable. Got '$Path'."
}

# The signer replaces binaries in qdb. Keep the agent's copy intact.
New-Item -ItemType Directory -Force -Path 'qdb\bin' | Out-Null
Copy-Item -LiteralPath $Path -Destination 'qdb\bin\qdb_rest_service.exe' -Force
