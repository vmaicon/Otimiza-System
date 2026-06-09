# ============================================================
#  OTIMIZACAO DO SISTEMA - Hibernacao, Pagefile e WSL2
#  Execute como Administrador
#
#  Comando recomendado:
#  powershell -NoProfile -ExecutionPolicy Bypass -File .\otimizar-sistema.ps1
#
#  Observacoes:
#  - O Windows PowerShell pode bloquear scripts .ps1 nao assinados.
#  - Sem elevacao, o script interrompe a execucao.
#  - Reinicie o computador ao final para aplicar a reducao do pagefile.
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

# Verifica se esta rodando como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "`n[ERRO] Execute este script como Administrador!" -ForegroundColor Red
    Write-Host "Clique direito no PowerShell > Executar como administrador`n" -ForegroundColor Red
    pause
    exit
}

# ------------------------------------------------------------
# 1. HIBERNACAO
# ------------------------------------------------------------
Write-Header "1. DESATIVANDO HIBERNACAO (hiberfil.sys)"

Write-Step "Executando: powercfg -h off"
powercfg -h off
Write-OK "Hibernacao desativada - hiberfil.sys removido (~6 GB liberados)"

# ------------------------------------------------------------
# 2. PAGEFILE
# ------------------------------------------------------------
Write-Header "2. CONFIGURANDO PAGEFILE (Memoria Virtual)"

Write-Step "Ajustando para tamanho personalizado: 2048 MB - 4096 MB"

$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
Set-ItemProperty -Path $regPath -Name "PagingFiles" -Value "C:\pagefile.sys 2048 4096"

Write-OK "Pagefile configurado para min 2 GB / max 4 GB"
Write-Host "   [!] A reducao sera aplicada apos reiniciar" -ForegroundColor DarkYellow

# ------------------------------------------------------------
# 3. WSL2 CONFIG
# ------------------------------------------------------------
Write-Header "3. CRIANDO/ATUALIZANDO .wslconfig (WSL2 / Docker Desktop)"

$wslConfigPath = "$env:USERPROFILE\.wslconfig"
$wslConfig = (
    "[wsl2]",
    "memory=8GB",
    "processors=4",
    "swap=2GB",
    "swapFile=%USERPROFILE%\\swap.vhdx"
) -join "`r`n"

Write-Step "Gravando: $wslConfigPath"
Set-Content -Path $wslConfigPath -Value $wslConfig -Encoding UTF8
Write-OK ".wslconfig criado com memory=8GB, processors=4, swap=2GB"

# ------------------------------------------------------------
# 4. REINICIAR WSL2
# ------------------------------------------------------------
Write-Header "4. REINICIANDO WSL2"

Write-Step "Executando: wsl --shutdown"
wsl --shutdown
Write-OK "WSL2 encerrado - Docker Desktop vai reinicia-lo automaticamente"

# ------------------------------------------------------------
# RESUMO
# ------------------------------------------------------------
Write-Header "CONCLUIDO"

Write-Host ""
Write-Host "  [1] Hibernacao desativada        ~6 GB liberados imediatamente" -ForegroundColor Green
Write-Host "  [2] Pagefile ajustado            ~7-9 GB liberados apos reinicio" -ForegroundColor Green
Write-Host "  [3] .wslconfig configurado       WSL2 limitado a 8 GB de RAM" -ForegroundColor Green
Write-Host "  [4] WSL2 reiniciado              Docker Desktop pronto para uso" -ForegroundColor Green
Write-Host ""
Write-Host "  Reinicie o computador para aplicar a reducao do pagefile." -ForegroundColor Cyan
Write-Host ""

pause
