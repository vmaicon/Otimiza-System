# ============================================================
#  LIMPEZA DE RESIDUOS - Claude Code
#  Execute como Administrador
#
#  Comando recomendado:
#  powershell -NoProfile -ExecutionPolicy Bypass -File .\limpar-claude-code.ps1
#
#  Observacoes:
#  - O Windows PowerShell pode bloquear scripts .ps1 nao assinados.
#  - Sem elevacao, o script interrompe a execucao.
# ============================================================

$ErrorActionPreference = "SilentlyContinue"

function Write-Header($text) {
    Write-Host "`n============================================" -ForegroundColor Cyan
    Write-Host "  $text" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
}

function Write-Step($text) {
    Write-Host "`n>> $text" -ForegroundColor Yellow
}

function Write-OK($text) {
    Write-Host "   [OK] $text" -ForegroundColor Green
}

function Write-Skip($text) {
    Write-Host "   [--] $text" -ForegroundColor DarkGray
}

function Get-FolderSize($path) {
    if (Test-Path $path) {
        $size = (Get-ChildItem $path -Recurse -File | Measure-Object -Property Length -Sum).Sum
        return [math]::Round($size / 1GB, 2)
    }
    return 0
}

# Verifica se esta rodando como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "`n[ERRO] Execute este script como Administrador!" -ForegroundColor Red
    Write-Host "Clique direito no PowerShell > Executar como administrador`n" -ForegroundColor Red
    pause
    exit
}

$totalRecuperado = 0

# ------------------------------------------------------------
# RESIDUOS DO CLAUDE CODE
# ------------------------------------------------------------
Write-Header "REMOVENDO RESIDUOS DO CLAUDE CODE"

$claudePaths = @(
    "$env:APPDATA\Claude",
    "$env:LOCALAPPDATA\Claude",
    "$env:LOCALAPPDATA\claude-code",
    "$env:USERPROFILE\.claude"
)

foreach ($path in $claudePaths) {
    Write-Step "Verificando: $path"
    if (Test-Path $path) {
        $size = Get-FolderSize $path
        Remove-Item -Recurse -Force $path
        $totalRecuperado += $size
        Write-OK "Removido - $size GB liberados"
    } else {
        Write-Skip "Nao encontrado"
    }
}

# ------------------------------------------------------------
# RESUMO
# ------------------------------------------------------------
Write-Header "CONCLUIDO"

Write-Host ""
Write-Host "  Espaco total recuperado: " -NoNewline
Write-Host "$totalRecuperado GB" -ForegroundColor Green
Write-Host ""

pause
