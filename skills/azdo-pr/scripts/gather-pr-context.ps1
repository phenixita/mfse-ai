#requires -Version 5.1
<#
.SYNOPSIS
    Deterministically gathers everything needed to draft an Azure DevOps PR title/description:
    branch info, commit log, diff stat, changed files, full diff, remote org/project/repo,
    and Azure CLI auth/extension status. Writes one markdown report so the caller only needs
    to run this script once instead of guessing which git/az commands to run.

.PARAMETER TargetBranch
    Mandatory. The PR target branch (e.g. release, master, develop). Never assume this — the
    caller must supply it explicitly.

.PARAMETER SourceBranch
    Optional. Defaults to the current checked-out branch (HEAD).

.PARAMETER OutFile
    Optional. Path to write the markdown report to. Defaults to a unique file under the system
    temp folder so repeated runs never clash.

.PARAMETER NoFetch
    Optional. Skip `git fetch origin` before resolving branch refs. By default the script fetches
    so the target branch comparison is not based on a stale local ref.

.PARAMETER MaxDiffLines
    Optional. Caps the number of lines captured in the full unified diff (default 4000). If the
    real diff is larger, the report notes the truncation and lists the file so the caller can
    fetch that one file's diff individually instead of re-running everything.

.EXAMPLE
    ./gather-pr-context.ps1 -TargetBranch release
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetBranch,

    [string]$SourceBranch,

    [string]$OutFile,

    [switch]$NoFetch,

    [int]$MaxDiffLines = 4000
)

$ErrorActionPreference = 'Stop'

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
    $output = & git @Args 2>&1
    [pscustomobject]@{
        ExitCode = $LASTEXITCODE
        Output   = ($output -join "`n")
    }
}

# --- Resolve repo root ---
$repoRootResult = Invoke-Git rev-parse --show-toplevel
if ($repoRootResult.ExitCode -ne 0) {
    throw "Not inside a git repository: $($repoRootResult.Output)"
}
$repoRoot = $repoRootResult.Output.Trim()
Push-Location $repoRoot
try {
    if (-not $OutFile) {
        $OutFile = Join-Path ([System.IO.Path]::GetTempPath()) "azdo-pr-context-$(Get-Date -Format 'yyyyMMdd-HHmmss')-$([guid]::NewGuid().ToString('N').Substring(0,8)).md"
    }

    if (-not $SourceBranch) {
        $SourceBranch = (Invoke-Git branch --show-current).Output.Trim()
        if (-not $SourceBranch) {
            throw "Could not determine current branch (detached HEAD?). Pass -SourceBranch explicitly."
        }
    }

    # --- Fetch (best-effort, non-fatal) ---
    $fetchNote = "Skipped (-NoFetch)."
    if (-not $NoFetch) {
        $fetchResult = Invoke-Git fetch origin --prune
        $fetchNote = if ($fetchResult.ExitCode -eq 0) { "OK" } else { "Failed (continuing with local refs): $($fetchResult.Output)" }
    }

    # --- Resolve target ref: prefer origin/<target>, fall back to local <target> ---
    $targetRef = $null
    if ((Invoke-Git rev-parse --verify --quiet "origin/$TargetBranch").ExitCode -eq 0) {
        $targetRef = "origin/$TargetBranch"
    } elseif ((Invoke-Git rev-parse --verify --quiet $TargetBranch).ExitCode -eq 0) {
        $targetRef = $TargetBranch
    } else {
        throw "Target branch '$TargetBranch' not found locally or as origin/$TargetBranch. Verify the branch name."
    }

    # --- Resolve source ref: local branch/ref as given ---
    if ((Invoke-Git rev-parse --verify --quiet $SourceBranch).ExitCode -ne 0) {
        throw "Source branch/ref '$SourceBranch' not found."
    }
    $sourceRef = $SourceBranch

    # --- Status ---
    $status = (Invoke-Git status -sb).Output

    # --- Commits unique to source (no merges) ---
    $commits = (Invoke-Git log --oneline --decorate --no-merges "$targetRef..$sourceRef").Output

    # --- Diffstat / changed files / full diff (merge-base diff via triple-dot) ---
    $diffRange = "$targetRef...$sourceRef"
    $diffStat = (Invoke-Git diff --stat $diffRange).Output
    $changedFiles = (Invoke-Git diff --name-only $diffRange).Output
    $fullDiffRaw = (Invoke-Git diff --unified=3 $diffRange).Output
    $fullDiffLines = $fullDiffRaw -split "`n"
    $truncated = $fullDiffLines.Count -gt $MaxDiffLines
    $fullDiff = if ($truncated) { ($fullDiffLines[0..($MaxDiffLines - 1)] -join "`n") } else { $fullDiffRaw }

    # --- Remote / Azure DevOps org-project-repo ---
    $remoteUrl = (Invoke-Git remote get-url origin).Output.Trim()
    $org = $null; $project = $null; $repo = $null
    if ($remoteUrl -match 'dev\.azure\.com/(?:[^@/]+@)?(?<org>[^/]+)/(?<project>[^/]+)/_git/(?<repo>[^/]+?)(?:\.git)?$') {
        $org = $Matches.org; $project = $Matches.project; $repo = $Matches.repo
    } elseif ($remoteUrl -match '(?<org>[^./@]+)\.visualstudio\.com/(?:DefaultCollection/)?(?<project>[^/]+)/_git/(?<repo>[^/]+?)(?:\.git)?$') {
        $org = $Matches.org; $project = $Matches.project; $repo = $Matches.repo
    } elseif ($remoteUrl -match 'ssh\.dev\.azure\.com:v3/(?<org>[^/]+)/(?<project>[^/]+)/(?<repo>[^/]+)$') {
        $org = $Matches.org; $project = $Matches.project; $repo = $Matches.repo
    }

    # --- Azure CLI auth + extension status (best-effort, non-fatal) ---
    $azAccountRaw = & az account show --only-show-errors 2>&1
    $azLoggedIn = $LASTEXITCODE -eq 0
    $azExtensionPresent = $false
    try {
        $azExtJson = & az extension list -o json 2>$null | ConvertFrom-Json
        $azExtensionPresent = [bool]($azExtJson | Where-Object { $_.name -eq 'azure-devops' })
    } catch { }

    # --- Compose report ---
    $sb = [System.Text.StringBuilder]::new()
    [void]$sb.AppendLine("# PR Context Report")
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("Generated: $(Get-Date -Format o)")
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## Branch Info")
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine("Repo root:      $repoRoot")
    [void]$sb.AppendLine("Source branch:  $sourceRef")
    [void]$sb.AppendLine("Target branch:  $TargetBranch (resolved ref: $targetRef)")
    [void]$sb.AppendLine("Fetch origin:   $fetchNote")
    [void]$sb.AppendLine("Status:")
    [void]$sb.AppendLine($status)
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## Commits ($targetRef..$sourceRef, no merges)")
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine($(if ($commits) { $commits } else { '(none)' }))
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## Diffstat ($diffRange)")
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine($(if ($diffStat) { $diffStat } else { '(no changes)' }))
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## Changed Files")
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine($(if ($changedFiles) { $changedFiles } else { '(no changes)' }))
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## Azure DevOps Remote")
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine("Remote URL: $remoteUrl")
    [void]$sb.AppendLine("Organization: $(if ($org) { $org } else { 'NOT PARSED - inspect remote URL manually' })")
    [void]$sb.AppendLine("Project:      $(if ($project) { $project } else { 'NOT PARSED' })")
    [void]$sb.AppendLine("Repository:   $(if ($repo) { $repo } else { 'NOT PARSED' })")
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## Azure CLI Status")
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine("Logged in:          $azLoggedIn")
    [void]$sb.AppendLine("azure-devops ext.:  $azExtensionPresent")
    if (-not $azLoggedIn) {
        [void]$sb.AppendLine("Account check output: $azAccountRaw")
    }
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("## Full Diff ($diffRange)$(if ($truncated) { " — TRUNCATED to $MaxDiffLines lines, re-run 'git diff $diffRange -- <file>' for full content of a specific file" })")
    [void]$sb.AppendLine('```diff')
    [void]$sb.AppendLine($(if ($fullDiff) { $fullDiff } else { '(no changes)' }))
    [void]$sb.AppendLine('```')

    Set-Content -Path $OutFile -Value $sb.ToString() -Encoding utf8

    # --- Short console summary so the caller doesn't need to open the file just to know what happened ---
    [pscustomobject]@{
        OutFile      = $OutFile
        SourceBranch = $sourceRef
        TargetRef    = $targetRef
        CommitCount  = ($commits -split "`n" | Where-Object { $_ }).Count
        ChangedFiles = ($changedFiles -split "`n" | Where-Object { $_ }).Count
        DiffTruncated = $truncated
        Organization = $org
        Project      = $project
        Repository   = $repo
        AzLoggedIn   = $azLoggedIn
        AzExtensionPresent = $azExtensionPresent
    } | Format-List | Out-String | Write-Output

    Write-Output "Full report written to: $OutFile"
}
finally {
    Pop-Location
}
