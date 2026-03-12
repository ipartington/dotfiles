# =============================================================================
# aliases.ps1 — PowerShell aliases mirroring .zsh_aliases
# Sourced from Microsoft.PowerShell_profile.ps1
# =============================================================================

# PowerShell doesn't allow aliases with arguments, so argument-bearing shortcuts
# are implemented as functions in functions.ps1.  Pure command aliases live here.

# -----------------------------------------------------------------------------
# kubectl
# -----------------------------------------------------------------------------
Set-Alias -Name k       -Value kubectl       -Force -Option AllScope
Set-Alias -Name kgp     -Value _KubectlGetPods    -Force -Option AllScope

function _KubectlGetPods  { kubectl get pods @args }
function _KubectlGetNodes { kubectl get nodes @args }

# Inline wrappers (functions allow arguments; listed here for discoverability)
function kg    { kubectl get @args }
function kd    { kubectl describe @args }
function kdel  { kubectl delete @args }
function kl    { kubectl logs @args }
function klf   { kubectl logs -f @args }
function kex   { kubectl exec -it @args }
function kap   { kubectl apply -f @args }
function kgs   { kubectl get services @args }
function kgd   { kubectl get deployments @args }
function kgn   { kubectl get nodes @args }
function kga   { kubectl get all @args }
function kgpw  { kubectl get pods -w @args }

# -----------------------------------------------------------------------------
# terraform
# -----------------------------------------------------------------------------
Set-Alias -Name tf  -Value terraform -Force -Option AllScope

function tfi  { terraform init @args }
function tfp  { terraform plan @args }
function tfa  { terraform apply @args }
function tfaa { terraform apply -auto-approve @args }
function tfd  { terraform destroy @args }
function tfda { terraform destroy -auto-approve @args }
function tfo  { terraform output @args }
function tfs  { terraform show @args }
function tfv  { terraform validate @args }
function tff  { terraform fmt @args }
function tfwl { terraform workspace list @args }
function tfwn { terraform workspace new @args }

# -----------------------------------------------------------------------------
# azure
# -----------------------------------------------------------------------------
function azlogin  { az login --use-device-code @args }
function azlogout { az logout @args }
function azwho    { az account show @args }
function azlist   { az account list --output table @args }
function azset    { az account set --subscription @args }
function azrg     { az group list --output table @args }

# -----------------------------------------------------------------------------
# docker
# -----------------------------------------------------------------------------
Set-Alias -Name d -Value docker -Force -Option AllScope

function dps    { docker ps @args }
function dpsa   { docker ps -a @args }
function dex    { docker exec -it @args }
function di     { docker images @args }
function dip    { docker image prune -f @args }
function dvp    { docker volume prune -f @args }
function dsp    { docker system prune -f @args }
function dl     { docker logs @args }
function dlf    { docker logs -f @args }
function dcp    { docker-compose @args }
function dcup   { docker-compose up -d @args }
function dcdown { docker-compose down @args }
function dclogs { docker-compose logs -f @args }

# -----------------------------------------------------------------------------
# git
# -----------------------------------------------------------------------------
Set-Alias -Name g -Value git -Force -Option AllScope

function gs    { git status @args }
function ga    { git add @args }
function gaa   { git add --all @args }
function gc    { git commit @args }
function gcm   { git commit -m @args }
function gca   { git commit --amend @args }
function gco   { git checkout @args }
function gcob  { git checkout -b @args }
function gb    { git branch @args }
function gbd   { git branch -d @args }
function gbD   { git branch -D @args }
function gd    { git diff @args }
function gds   { git diff --staged @args }
function gf    { git fetch @args }
function gfa   { git fetch --all @args }
function gl    { git pull @args }
function gp    { git push @args }
function gpf   { git push --force-with-lease @args }
function gst   { git stash @args }
function gstp  { git stash pop @args }
function gstl  { git stash list @args }
function grb   { git rebase @args }
function grba  { git rebase --abort @args }
function grbc  { git rebase --continue @args }
function glog  { git log --oneline --decorate --graph --all @args }
function glogs { git log --oneline --decorate --graph @args }
function glogp { git log --pretty=format:"%C(yellow)%h%Creset %C(blue)%an%Creset %C(green)%ar%Creset %s" @args }

# -----------------------------------------------------------------------------
# navigation
# -----------------------------------------------------------------------------
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function .... { Set-Location ../../.. }

# ls equivalents (use Get-ChildItem; dir is already aliased)
function ll { Get-ChildItem -Force @args }
function la { Get-ChildItem -Force @args }

# grep equivalent
Set-Alias -Name grep -Value Select-String -Force -Option AllScope

# -----------------------------------------------------------------------------
# misc
# -----------------------------------------------------------------------------
function reload    { . $PROFILE }
function path      { $env:PATH -split ';' }
function myip      { (Invoke-RestMethod ifconfig.me).Trim() }
function dotfiles  { Set-Location ($env:DOTFILES_DIR ?? "$HOME\dotfiles") }
