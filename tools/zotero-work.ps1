param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$CliArgs
)

$envFile = Join-Path $HOME ".codex\.env"

if (-not (Test-Path $envFile)) {
    throw "ENV_FILE_NOT_FOUND"
}

Get-Content $envFile -Encoding UTF8 | ForEach-Object {
    $line = $_.Trim()

    if ($line -and -not $line.StartsWith("#")) {
        $parts = $line -split "=", 2

        if ($parts.Count -eq 2) {
            $name = $parts[0].Trim()
            $value = $parts[1].Trim().Trim('"').Trim("'")

            if ($name -in @("ZOTERO_API_KEY", "ZOTERO_LIBRARY_ID")) {
                Set-Item -Path "Env:$name" -Value $value
            }
        }
    }
}

if (-not $env:ZOTERO_API_KEY) {
    throw "ZOTERO_API_KEY_NOT_LOADED"
}

if (-not $env:ZOTERO_LIBRARY_ID) {
    throw "ZOTERO_LIBRARY_ID_NOT_LOADED"
}

$env:ZOTERO_LOCAL = "false"

$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"

[Console]::InputEncoding = [System.Text.UTF8Encoding]::new()
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
$OutputEncoding = [System.Text.UTF8Encoding]::new()

$projectCli = Join-Path $PSScriptRoot "..\.paper-reader-runtime\Scripts\zotero-cli.exe"
if (Test-Path -LiteralPath $projectCli -PathType Leaf) {
    & $projectCli @CliArgs
} else {
    & zotero-cli @CliArgs
}
exit $LASTEXITCODE
