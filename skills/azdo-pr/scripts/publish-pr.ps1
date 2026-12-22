#requires -Version 5.1
<#
.SYNOPSIS
    Creates or updates an Azure DevOps PR and verifies its stored fields.
.DESCRIPTION
    Uses the supplied repository context and generated title/description. Requires
    AZDO_DEVOPS_EXT_PAT, never logs in, and never modifies or pushes git branches.
.EXAMPLE
    ./publish-pr.ps1 -Organization https://dev.azure.com/example -Project Example `
        -Repository Example -SourceBranch feature/example -TargetBranch release `
        -Title 'fix: describe the change' -Description @(
            '## Outcome / benefits of the change', '- Benefit',
            '## Relevant technical details', '- Implementation detail'
        )
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Organization,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Project,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Repository,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$SourceBranch,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$TargetBranch,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Title,

    [Parameter(Mandatory = $true)]
    [AllowEmptyString()]
    [string[]]$Description
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($env:AZDO_DEVOPS_EXT_PAT)) {
    throw 'AZDO_DEVOPS_EXT_PAT is not set.'
}

$requiredHeadings = @('## Outcome / benefits of the change', '## Relevant technical details')
foreach ($heading in $requiredHeadings) {
    if ($Description -notcontains $heading) {
        throw "PR description is missing '$heading'."
    }
}

function Invoke-AzJson([string[]]$Arguments) {
    $output = & az @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) { throw ($output -join [Environment]::NewLine) }
    $output | ConvertFrom-Json
}

function Get-ActivePullRequests {
    Invoke-AzJson @(
        'repos', 'pr', 'list', '--organization', $Organization,
        '--project', $Project, '--repository', $Repository,
        '--source-branch', $SourceBranch, '--target-branch', $TargetBranch,
        '--status', 'active', '--output', 'json'
    )
}

function Update-PullRequest($Id) {
    Invoke-AzJson (@(
        'repos', 'pr', 'update', '--organization', $Organization,
        '--id', $Id, '--title', $Title, '--description'
    ) + $Description + @('--output', 'json'))
}

$existing = @(Get-ActivePullRequests)
if ($existing.Count -gt 1) {
    throw "Multiple active PRs found for $SourceBranch -> $TargetBranch."
}

if ($existing.Count -eq 1) {
    $result = Update-PullRequest $existing[0].pullRequestId
} else {
    try {
        $result = Invoke-AzJson (@(
            'repos', 'pr', 'create', '--organization', $Organization,
            '--project', $Project, '--repository', $Repository,
            '--source-branch', $SourceBranch, '--target-branch', $TargetBranch,
            '--title', $Title, '--description'
        ) + $Description + @('--output', 'json'))
    } catch {
        if ($_ -notmatch 'TF401179') { throw }
        $existing = @(Get-ActivePullRequests)
        if ($existing.Count -ne 1) {
            throw 'Unable to resolve the concurrently created pull request.'
        }
        $result = Update-PullRequest $existing[0].pullRequestId
    }
}

$verified = Invoke-AzJson @(
    'repos', 'pr', 'show', '--organization', $Organization,
    '--id', $result.pullRequestId, '--output', 'json'
)
if ($verified.title -cne $Title) { throw 'PR title verification failed.' }
foreach ($heading in $requiredHeadings) {
    if ($verified.description -notlike "*$heading*") {
        throw "PR description is missing '$heading'."
    }
}

$verified | Select-Object pullRequestId, title, description, status, sourceRefName, targetRefName,
    @{Name = 'url'; Expression = {
        "$($Organization.TrimEnd('/'))/$Project/_git/$Repository/pullRequest/$($_.pullRequestId)"
    }} | ConvertTo-Json
