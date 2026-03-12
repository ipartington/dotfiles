# =============================================================================
# Microsoft.PowerShell_profile.ps1 — PowerShell profile
# oh-my-posh + PSReadLine + aliases + functions
# =============================================================================

# -----------------------------------------------------------------------------
# oh-my-posh prompt
# -----------------------------------------------------------------------------
$dotfilesDir = if ($env:DOTFILES_DIR) { $env:DOTFILES_DIR } else { "$HOME\dotfiles" }
$ompTheme = Join-Path $dotfilesDir 'theme.omp.json'

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config $ompTheme | Invoke-Expression
}

# -----------------------------------------------------------------------------
# PSReadLine configuration
# -----------------------------------------------------------------------------
if (Get-Module -ListAvailable -Name PSReadLine) {
    Import-Module PSReadLine

    # Use history-based arrow key search
    Set-PSReadLineOption -PredictionSource HistoryAndPlugin
    Set-PSReadLineOption -PredictionViewStyle ListView
    Set-PSReadLineKeyHandler -Key UpArrow   -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key Tab       -Function MenuComplete
    Set-PSReadLineKeyHandler -Key Ctrl+d    -Function DeleteCharOrExit

    # Emacs-style word navigation (familiar from bash/zsh)
    Set-PSReadLineKeyHandler -Key Alt+b  -Function BackwardWord
    Set-PSReadLineKeyHandler -Key Alt+f  -Function ForwardWord
    Set-PSReadLineKeyHandler -Key Ctrl+LeftArrow  -Function BackwardWord
    Set-PSReadLineKeyHandler -Key Ctrl+RightArrow -Function ForwardWord

    # Syntax colouring
    Set-PSReadLineOption -Colors @{
        Command            = '#61afef'
        Parameter          = '#56b6c2'
        String             = '#98c379'
        Operator           = '#c678dd'
        Variable           = '#e06c75'
        Number             = '#e5c07b'
        Type               = '#56b6c2'
        Comment            = '#5c6370'
        Keyword            = '#c678dd'
        Error              = '#e06c75'
        InlinePrediction   = '#5c6370'
        ListPrediction     = '#5c6370'
    }

    # History settings
    Set-PSReadLineOption -MaximumHistoryCount 10000
    Set-PSReadLineOption -HistoryNoDuplicates:$true
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd:$true
}

# -----------------------------------------------------------------------------
# Aliases & Functions
# -----------------------------------------------------------------------------
$profileDir = Join-Path $dotfilesDir 'powershell'
$aliasFile   = Join-Path $profileDir 'aliases.ps1'
$funcFile    = Join-Path $profileDir 'functions.ps1'

if (Test-Path $aliasFile)  { . $aliasFile }
if (Test-Path $funcFile)   { . $funcFile  }

# -----------------------------------------------------------------------------
# kubectl autocomplete
# -----------------------------------------------------------------------------
if (Get-Command kubectl -ErrorAction SilentlyContinue) {
    kubectl completion powershell | Out-String | Invoke-Expression
    # Re-register completion for the 'k' alias
    Register-ArgumentCompleter -Native -CommandName @('k') -ScriptBlock {
        param($wordToComplete, $commandAst, $cursorPosition)
        $fullLine = $commandAst.ToString() -replace '^k\b', 'kubectl'
        $subAst = [System.Management.Automation.Language.Parser]::ParseInput(
            $fullLine, [ref]$null, [ref]$null)
        & (Get-Command kubectl) completion powershell |
            Out-String | Invoke-Expression
        kubectl ($fullLine.Split(' ') | Select-Object -Skip 1) 2>$null
    }
}

# -----------------------------------------------------------------------------
# az autocomplete (via az CLI tab completion)
# -----------------------------------------------------------------------------
if (Get-Command az -ErrorAction SilentlyContinue) {
    # az CLI exposes native PowerShell completion via its extension mechanism
    Register-ArgumentCompleter -Native -CommandName az -ScriptBlock {
        param($commandName, $wordToComplete, $cursorPosition)
        $env:ARGCOMPLETE_USE_TEMPFILES = 1
        $env:_ARGCOMPLETE_SUPPRESS_SPACE = 0
        $env:COMP_LINE = $wordToComplete
        $env:COMP_POINT = $cursorPosition
        az 2>&1 | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new(
                $_, $_, 'ParameterValue', $_)
        }
    }
}

# -----------------------------------------------------------------------------
# Useful environment defaults
# -----------------------------------------------------------------------------
$env:DOTFILES_DIR = $dotfilesDir

# Set UTF-8 output (important for Nerd Font glyphs in pipeline output)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
