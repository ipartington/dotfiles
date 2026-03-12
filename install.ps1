#Requires -Version 5.1
# =============================================================================
# install.ps1 — Windows/PowerShell bootstrap script
# Sets up oh-my-posh + PSReadLine + fzf + font + profile symlink
# Run from PowerShell as Administrator for symlink creation
# =============================================================================

[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$SkipWinget,
    [switch]$UseScoop,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --------------------------------------------------------------------------
# Helpers
# --------------------------------------------------------------------------
function Write-Step   { param([string]$Msg) Write-Host "`n==> $Msg" -ForegroundColor Cyan }
function Write-Info   { param([string]$Msg) Write-Host "[INFO]  $Msg" -ForegroundColor Gray }
function Write-Ok     { param([string]$Msg) Write-Host "[OK]    $Msg" -ForegroundColor Green }
function Write-Warn   { param([string]$Msg) Write-Host "[WARN]  $Msg" -ForegroundColor Yellow }
function Write-Err    { param([string]$Msg) Write-Host "[ERROR] $Msg" -ForegroundColor Red }

function Test-Command { param([string]$Name) return [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

function Invoke-Winget {
    param([string]$PackageId, [string[]]$ExtraArgs = @())
    if (-not (Test-Command winget)) { return $false }
    $result = winget install --id $PackageId --accept-source-agreements --accept-package-agreements @ExtraArgs 2>&1
    return $LASTEXITCODE -eq 0 -or ($result -match 'already installed')
}

function Invoke-Scoop {
    param([string]$Package)
    if (-not (Test-Command scoop)) { return $false }
    scoop install $Package
    return $LASTEXITCODE -eq 0
}

# --------------------------------------------------------------------------
# Elevation check
# --------------------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Warn 'Not running as Administrator. Symlink creation may fail.'
    Write-Warn 'Consider re-running: Start-Process pwsh -Verb RunAs'
}

$DotfilesDir = Split-Path $PSScriptRoot -Parent
if (-not (Test-Path $PSScriptRoot)) { $DotfilesDir = Split-Path $MyInvocation.MyCommand.Path }
# PSScriptRoot is the directory of this script
$DotfilesDir = $PSScriptRoot

# --------------------------------------------------------------------------
# 1. Install oh-my-posh
# --------------------------------------------------------------------------
Write-Step 'Installing oh-my-posh'

$ompInstalled = Test-Command oh-my-posh
if ($ompInstalled -and -not $Force) {
    Write-Info "oh-my-posh already installed: $(oh-my-posh --version)"
    Write-Info 'Upgrading...'
    winget upgrade --id JanDeBloem.OhMyPosh --accept-source-agreements 2>&1 | Out-Null
    Write-Ok 'oh-my-posh up to date'
} else {
    $installed = $false
    if (-not $SkipWinget) {
        Write-Info 'Trying winget...'
        $installed = Invoke-Winget 'JanDeBloem.OhMyPosh'
        if ($installed) { Write-Ok 'oh-my-posh installed via winget' }
    }
    if (-not $installed -or $UseScoop) {
        if (-not (Test-Command scoop)) {
            Write-Info 'Installing scoop...'
            Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
            Invoke-RestMethod get.scoop.sh | Invoke-Expression
        }
        Write-Info 'Trying official install script...'
        try {
            Set-ExecutionPolicy Bypass -Scope Process -Force
            Invoke-RestMethod 'https://ohmyposh.dev/install.ps1' | Invoke-Expression
            Write-Ok 'oh-my-posh installed via official installer'
        } catch {
            Write-Err "oh-my-posh installation failed: $_"
            Write-Err 'Install manually from: https://ohmyposh.dev/docs/installation/windows'
        }
    }
}

# --------------------------------------------------------------------------
# 2. Install JetBrainsMono Nerd Font
# --------------------------------------------------------------------------
Write-Step 'Installing JetBrainsMono Nerd Font'

if (Test-Command oh-my-posh) {
    Write-Info 'Using oh-my-posh to install font...'
    oh-my-posh font install JetBrainsMono
    Write-Ok 'JetBrainsMono Nerd Font installed'
} else {
    Write-Warn 'oh-my-posh not in PATH — skipping automatic font install.'
    Write-Warn 'Download manually: https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip'
}

# --------------------------------------------------------------------------
# 3. Install / update PSReadLine
# --------------------------------------------------------------------------
Write-Step 'Installing PSReadLine (latest)'

$psrlModule = Get-Module -ListAvailable -Name PSReadLine |
    Sort-Object Version -Descending | Select-Object -First 1

$requiredVersion = [Version]'2.3.0'
if ($psrlModule -and $psrlModule.Version -ge $requiredVersion -and -not $Force) {
    Write-Ok "PSReadLine $($psrlModule.Version) already installed"
} else {
    Write-Info 'Installing PSReadLine from PSGallery...'
    Install-Module -Name PSReadLine -Repository PSGallery -Scope CurrentUser -Force -AllowClobber
    Write-Ok 'PSReadLine installed'
}

# --------------------------------------------------------------------------
# 4. Install fzf
# --------------------------------------------------------------------------
Write-Step 'Installing fzf'

if (Test-Command fzf) {
    Write-Info "fzf already installed: $(fzf --version)"
    winget upgrade --id junegunn.fzf --accept-source-agreements 2>&1 | Out-Null
    Write-Ok 'fzf up to date'
} else {
    $installed = $false
    if (-not $SkipWinget) {
        Write-Info 'Installing fzf via winget...'
        $installed = Invoke-Winget 'junegunn.fzf'
        if ($installed) { Write-Ok 'fzf installed via winget' }
    }
    if (-not $installed) {
        Write-Info 'Installing fzf via scoop...'
        Invoke-Scoop 'fzf'
        Write-Ok 'fzf installed via scoop'
    }
}

# --------------------------------------------------------------------------
# 5. Symlink PowerShell profile
# --------------------------------------------------------------------------
Write-Step 'Creating PowerShell profile symlink'

$profileDir  = Split-Path $PROFILE -Parent
$profileSrc  = Join-Path $DotfilesDir 'powershell\Microsoft.PowerShell_profile.ps1'
$profileDest = $PROFILE

if (-not (Test-Path $profileSrc)) {
    Write-Err "Source profile not found: $profileSrc"
    Write-Err 'Ensure you are running install.ps1 from inside the dotfiles repo.'
} else {
    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Force -Path $profileDir | Out-Null
    }

    if ((Test-Path $profileDest) -and -not $Force) {
        $existing = Get-Item $profileDest -ErrorAction SilentlyContinue
        if ($existing.LinkType -eq 'SymbolicLink' -and $existing.Target -eq $profileSrc) {
            Write-Ok "Profile symlink already correct"
        } else {
            $backup = "${profileDest}.bak.$(Get-Date -Format 'yyyyMMddHHmmss')"
            Write-Warn "Backing up existing profile → $backup"
            Move-Item $profileDest $backup
            New-Item -ItemType SymbolicLink -Path $profileDest -Target $profileSrc | Out-Null
            Write-Ok "Profile symlinked: $profileDest → $profileSrc"
        }
    } else {
        if (Test-Path $profileDest) { Remove-Item $profileDest -Force }
        New-Item -ItemType SymbolicLink -Path $profileDest -Target $profileSrc | Out-Null
        Write-Ok "Profile symlinked: $profileDest → $profileSrc"
    }
}

# --------------------------------------------------------------------------
# 6. Set DOTFILES_DIR environment variable (user scope)
# --------------------------------------------------------------------------
Write-Step 'Setting DOTFILES_DIR environment variable'
[System.Environment]::SetEnvironmentVariable('DOTFILES_DIR', $DotfilesDir, 'User')
Write-Ok "DOTFILES_DIR set to: $DotfilesDir"

# --------------------------------------------------------------------------
# Done
# --------------------------------------------------------------------------
Write-Host ''
Write-Host '============================================================' -ForegroundColor Green
Write-Host '  Installation complete!' -ForegroundColor Green
Write-Host '============================================================' -ForegroundColor Green
Write-Host ''
Write-Host '  Next steps:' -ForegroundColor White
Write-Host '  1. Open a ' -NoNewline; Write-Host 'new PowerShell window' -ForegroundColor Cyan
Write-Host '  2. In Windows Terminal, set the font to:'
Write-Host '     JetBrainsMono Nerd Font Mono' -ForegroundColor Yellow
Write-Host '     (Settings → Profile → Appearance → Font face)'
Write-Host '  3. Verify the prompt renders Nerd Font icons'
Write-Host '  4. Test: ' -NoNewline; Write-Host 'kctx' -ForegroundColor Cyan -NoNewline
Write-Host ' and ' -NoNewline; Write-Host 'azsub' -ForegroundColor Cyan -NoNewline
Write-Host ' fzf pickers'
Write-Host ''
