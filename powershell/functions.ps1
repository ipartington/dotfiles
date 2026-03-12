# =============================================================================
# functions.ps1 — PowerShell helper functions
# Mirroring .zsh_functions; sourced from Microsoft.PowerShell_profile.ps1
# =============================================================================

# -----------------------------------------------------------------------------
# kubectl context switcher (fzf)
# Usage: kctx [context-name]
#        Without arg: interactive fzf picker
# -----------------------------------------------------------------------------
function kctx {
    param([string]$Context)

    if ($Context) {
        kubectl config use-context $Context
        return
    }

    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) {
        Write-Warning 'fzf not found. Usage: kctx <context>'
        kubectl config get-contexts --output=name
        return
    }

    $ctx = kubectl config get-contexts --output=name 2>$null |
        fzf --prompt='kubectl context> ' `
            --preview='kubectl config get-contexts {}' `
            --preview-window=down:5 `
            --height=40% `
            --border

    if ($ctx) {
        kubectl config use-context $ctx
    }
}

# -----------------------------------------------------------------------------
# kubectl namespace switcher (fzf)
# Usage: kns [namespace]
#        Without arg: interactive fzf picker
# -----------------------------------------------------------------------------
function kns {
    param([string]$Namespace)

    if ($Namespace) {
        kubectl config set-context --current --namespace=$Namespace
        return
    }

    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) {
        Write-Warning 'fzf not found. Usage: kns <namespace>'
        kubectl get namespaces --output=name | ForEach-Object { $_ -replace '^namespace/', '' }
        return
    }

    $ns = kubectl get namespaces --output=name 2>$null |
        ForEach-Object { $_ -replace '^namespace/', '' } |
        fzf --prompt='namespace> ' `
            --height=40% `
            --border

    if ($ns) {
        kubectl config set-context --current --namespace=$ns
    }
}

# -----------------------------------------------------------------------------
# Azure subscription switcher (fzf)
# Usage: azsub [subscription-name-or-id]
#        Without arg: interactive fzf picker
# -----------------------------------------------------------------------------
function azsub {
    param([string]$Subscription)

    if ($Subscription) {
        az account set --subscription $Subscription
        az account show --output table
        return
    }

    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) {
        Write-Warning 'fzf not found. Usage: azsub <subscription>'
        az account list --query '[].{Name:name, ID:id}' --output table
        return
    }

    $subs = az account list --output json 2>$null | ConvertFrom-Json
    if (-not $subs) {
        Write-Warning 'Not logged in to Azure. Run: az login --use-device-code'
        return
    }

    $lines = $subs | ForEach-Object {
        $default = if ($_.isDefault) { '*' } else { ' ' }
        '{0,-60} {1}  {2}' -f $_.name, $_.id, $default
    }

    $selection = $lines |
        fzf --prompt='az subscription> ' `
            --height=40% `
            --border `
            --with-nth=1

    if ($selection) {
        # Extract subscription ID (second token)
        $subId = ($selection -split '\s{2,}')[1]
        az account set --subscription $subId
        az account show --output table
    }
}

# -----------------------------------------------------------------------------
# Docker context switcher (fzf)
# Usage: dctx [context-name]
#        Without arg: interactive fzf picker
# -----------------------------------------------------------------------------
function dctx {
    param([string]$Context)

    if ($Context) {
        docker context use $Context
        return
    }

    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) {
        Write-Warning 'fzf not found. Usage: dctx <context>'
        docker context ls
        return
    }

    $ctx = docker context ls --format '{{.Name}}' 2>$null |
        fzf --prompt='docker context> ' `
            --height=40% `
            --border

    if ($ctx) {
        docker context use $ctx
    }
}

# -----------------------------------------------------------------------------
# Terraform workspace switcher (fzf)
# Usage: tfws [workspace-name]
#        Without arg: interactive fzf picker
# -----------------------------------------------------------------------------
function tfws {
    param([string]$Workspace)

    if ($Workspace) {
        terraform workspace select $Workspace
        return
    }

    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) {
        Write-Warning 'fzf not found. Usage: tfws <workspace>'
        terraform workspace list
        return
    }

    $ws = terraform workspace list 2>$null |
        ForEach-Object { $_ -replace '^\*?\s+', '' } |
        Where-Object { $_ } |
        fzf --prompt='tf workspace> ' `
            --height=40% `
            --border

    if ($ws) {
        terraform workspace select $ws
    }
}

# -----------------------------------------------------------------------------
# mkcd — create a directory and cd into it
# -----------------------------------------------------------------------------
function mkcd {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )
    New-Item -ItemType Directory -Force -Path $Path | Out-Null
    Set-Location $Path
}

# -----------------------------------------------------------------------------
# extract — universal archive extractor
# -----------------------------------------------------------------------------
function extract {
    param(
        [Parameter(Mandatory)]
        [string]$Archive
    )

    if (-not (Test-Path $Archive)) {
        Write-Error "'$Archive' does not exist."
        return
    }

    switch -Wildcard ($Archive) {
        '*.zip'     { Expand-Archive -Path $Archive -DestinationPath '.' }
        '*.tar.gz'  { tar -xzf $Archive }
        '*.tar.bz2' { tar -xjf $Archive }
        '*.tar.xz'  { tar -xJf $Archive }
        '*.tar'     { tar -xf $Archive }
        '*.7z'      { 7z x $Archive }
        '*.rar'     { unrar x $Archive }
        default     { Write-Error "'$Archive' cannot be extracted — unsupported format." }
    }
}

# -----------------------------------------------------------------------------
# portcheck — show what's listening on a given port
# -----------------------------------------------------------------------------
function portcheck {
    param(
        [Parameter(Mandatory)]
        [int]$Port
    )
    netstat -ano | Select-String ":$Port "
}

# -----------------------------------------------------------------------------
# kubeforward — port-forward shorthand
# Usage: kubeforward <pod-prefix> <local-port> <remote-port> [namespace]
# -----------------------------------------------------------------------------
function kubeforward {
    param(
        [Parameter(Mandatory)][string]$PodPrefix,
        [Parameter(Mandatory)][int]$LocalPort,
        [Parameter(Mandatory)][int]$RemotePort,
        [string]$Namespace
    )

    $nsArgs = if ($Namespace) { @('-n', $Namespace) } else { @() }
    $pod = kubectl get pods @nsArgs -o name 2>$null |
        Where-Object { $_ -match $PodPrefix } |
        Select-Object -First 1

    if (-not $pod) {
        Write-Error "No pod found matching '$PodPrefix'"
        return
    }

    Write-Host "Forwarding $LocalPort -> ${pod}:$RemotePort"
    kubectl port-forward @nsArgs $pod "${LocalPort}:${RemotePort}"
}

# -----------------------------------------------------------------------------
# which — PowerShell equivalent of unix which
# -----------------------------------------------------------------------------
function which {
    param([Parameter(Mandatory)][string]$Command)
    Get-Command $Command -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty Source
}
