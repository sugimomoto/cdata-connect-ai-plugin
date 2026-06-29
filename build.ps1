# CData Connect AI Cowork Plugin Builder (Windows PowerShell)
# Usage: .\build.ps1 -ReferenceId <reference-id> [-Output <output-filename>]
#
# Example:
#   .\build.ps1 -ReferenceId "OGI0YWFmMjI..."
#   .\build.ps1 -ReferenceId "OGI0YWFmMjI..." -Output "my-plugin.zip"

param(
    [string]$ReferenceId = "",
    [string]$Output = "cdata-connect-ai-plugin.zip"
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 引数未指定の場合は .env から読み込む
if (-not $ReferenceId) {
    $EnvFile = Join-Path $ScriptDir ".env"
    if (Test-Path $EnvFile) {
        $line = Get-Content $EnvFile | Where-Object { $_ -match '^REFERENCE_ID=' }
        if ($line) { $ReferenceId = $line -replace '^REFERENCE_ID=', '' }
    }
}

if (-not $ReferenceId) {
    Write-Error "Error: referenceId が指定されていません。`n  引数で指定: -ReferenceId `"..`"`n  または .env ファイルに REFERENCE_ID=... を記載してください。"
    exit 1
}

$TmpDir = Join-Path $env:TEMP ("cowork-plugin-" + [System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $TmpDir | Out-Null

try {
    # manifest.json のプレースホルダーを置換してコピー
    $manifest = Get-Content "$ScriptDir\manifest.json" -Raw
    $manifest = $manifest -replace '\{\{REFERENCE_ID\}\}', $ReferenceId
    Set-Content "$TmpDir\manifest.json" $manifest -NoNewline

    # その他のファイルをコピー
    Copy-Item "$ScriptDir\color.png"   "$TmpDir\color.png"
    Copy-Item "$ScriptDir\outline.png" "$TmpDir\outline.png"
    Copy-Item "$ScriptDir\README.md"   "$TmpDir\README.md"

    # zip を生成
    $OutputPath = Join-Path $ScriptDir $Output
    Compress-Archive -Path "$TmpDir\*" -DestinationPath $OutputPath -Force

    Write-Host "生成完了: $OutputPath"
} finally {
    Remove-Item -Recurse -Force $TmpDir
}
