$ErrorActionPreference = 'Stop'

# Signing and upload select every executable in the checkout root.
$existingInstallers = @(Get-ChildItem -File '*.exe')
if ($existingInstallers.Count) {
    throw "Unexpected executables before compilation: $($existingInstallers.Name -join ', ')"
}

# The package signing step extracts all archives into qdb before compilation.
$serverFiles = @(Get-ChildItem -File 'qdb-*server.zip')
if ($serverFiles.Count -ne 1) {
    throw "Expected one server archive, found $($serverFiles.Count): $($serverFiles.Name -join ', ')"
}
if ($serverFiles[0].Name -notmatch '^qdb-(.+)-windows-(64|32)bit(-core2)?-server\.zip$') {
    throw "Unexpected server archive name: $($serverFiles[0].Name)"
}

$version = $Matches[1]
$bits = $Matches[2]
$core2 = $Matches[3]
$qdbIs64 = [int]($bits -eq '64')
$suffix = "$version-windows-$($bits)bit$core2-setup"

function Build-Installer($scriptName, $setupName, $version, $qdbIs64) {
    # PowerShell can exit successfully after a native compiler error.
    iscc $scriptName /DQdbSetupBaseName=$setupName /DQdbVersion=$version /DQdbIs64bit=$qdbIs64 /DQdbOutputDir=qdb
    if ($LASTEXITCODE -ne 0) {
        throw "ISCC failed for $scriptName with exit code $LASTEXITCODE"
    }
    # A wildcard can still match the other installer when this file is missing.
    if (-not (Test-Path -LiteralPath "$setupName.exe" -PathType Leaf)) {
        throw "ISCC did not produce $setupName.exe for $scriptName"
    }
}

Build-Installer 'qdb-server.iss' "qdb-$suffix" $version $qdbIs64
Build-Installer 'qdb-odbc-driver.iss' "qdb-odbc-driver-$suffix" $version $qdbIs64
