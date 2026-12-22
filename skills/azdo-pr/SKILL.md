---
name: azdo-pr
description: 'Draft or create Azure DevOps pull requests from a source branch against an explicit target branch. Use when the user asks to open, create, or update an Azure DevOps PR or MR, wants a PR title and description from the current branch diff, references az repos pr create or az repos pr update, or provides an Azure DevOps repository URL.'
argument-hint: 'target branch (e.g. release, master, develop)'
compatibility: 'Requires a git repository with an origin remote, PowerShell 5.1+, git, Azure CLI with the azure-devops extension, network access to the remote when fetching, and PAT-based Azure DevOps auth via AZDO_DEVOPS_EXT_PAT for create or update operations.'

---

# Azure DevOps Pull Request Creator

Summarize branch changes into a reviewer-ready PR title and description, then create or update the pull request in Azure DevOps by default unless the user explicitly asks for draft content only.

## What This Skill Produces

- A Conventional Commits style PR title aligned with the branch diff and applicable repository guidance
- A short PR description with exactly two sections:
  - `## Outcome / benefits of the change`
  - `## Relevant technical details`
- By default, a created or updated Azure DevOps PR plus its human URL

## Activation Rules

- Assume the user wants the Azure DevOps PR to be created or updated unless they explicitly ask for draft content only.
- If the user explicitly asks only for draft PR content, stop after drafting the title and description.

## Required Input

**Target branch is mandatory.** If the user did not explicitly state it, ask before doing anything else. The source branch defaults to the current checked-out branch unless the user says otherwise.

## Fast Deterministic Workflow

Use this sequence. Do not perform exploratory `git` or standalone `az repos` commands outside it.

### 1. Gather context once

Run the bundled [gather-pr-context.ps1](./scripts/gather-pr-context.ps1) from the directory containing this `SKILL.md`; do not assume a workspace-local `.github/skills` path.

```powershell
& '<skill-directory>\scripts\gather-pr-context.ps1' -TargetBranch <target> [-SourceBranch <source>]
```

- It fetches `origin`, resolves source/target, and writes one markdown report. Read the report with the file-reading tool; if its default read rejects the file as too large, retry with the tool's full-file option because the full diff is needed to draft accurately. If a full read is unavailable, use bounded ranges of the same report for the branch status, commits, diffstat, remote, and relevant diff sections rather than dumping oversized output or rerunning the gather step.
- Use `-NoFetch` only when offline. If the report says the diff is truncated, inspect only the necessary file with a targeted `git diff`.
- If the report has no changes, stop. If its target cannot be resolved, correct the input and rerun the script; do not reconstruct the context manually.

### 2. Draft from the report

Use the report's branch status, commits, diffstat, full diff, and Azure DevOps remote. Describe behaviour and operational impact, not just files changed.

- Title: one Conventional Commits line, for example `feat: ...` or `fix: ...`.
- Description: exactly these two headings, with concise bullets only:

```markdown
## Outcome / benefits of the change
- <benefit>

## Relevant technical details
- <implementation detail>
```

For a draft-only request, return those two items in separate fenced `markdown` blocks and stop.

### 3. Publish through the bundled script

Run [publish-pr.ps1](./scripts/publish-pr.ps1) with the organization, project, repository, source, and target from the report and the title/description drafted above. Pass the description as a PowerShell string array.

Do not regenerate or inline the publishing logic. The script checks `AZDO_DEVOPS_EXT_PAT`, finds an active PR, creates or updates it, handles a concurrent creation, verifies the stored title and description headings, and returns JSON including the human PR URL. If it fails, surface the error; do not report success.

```powershell
& '<skill-directory>\scripts\publish-pr.ps1' `
  -Organization 'https://dev.azure.com/<org>' -Project '<project>' -Repository '<repo>' `
  -SourceBranch '<source>' -TargetBranch '<target>' -Title '<title>' -Description @(
  '## Outcome / benefits of the change',
  '- <benefit>',
  '## Relevant technical details',
  '- <technical detail>'
)
```

Use only `AZDO_DEVOPS_EXT_PAT`; do not run `az login`, push, force-push, or alter branches.

### 4. Return the result

- Draft-only: title and description blocks only.
- Otherwise: `https://dev.azure.com/<org>/<project>/_git/<repo>/pullRequest/<id>`, followed by the final title and description.

## Example Outcomes

### Example draft response

```markdown
feat: align helm validation workflow with chart-specific linting
```

```markdown
## Outcome / benefits of the change
- Makes chart validation easier to run consistently before PR submission
- Reduces review noise by standardizing the validation path

## Relevant technical details
- Added chart-specific lint and template guidance to the workflow skill
- Clarified when to fall back to targeted diff reads after report truncation
```

## Notes

- If the report's status/branch info shows uncommitted changes or the branch behind the target, mention it but proceed with the diff as requested unless it clearly invalidates the PR.
- Never fabricate commit history or file changes — always base the summary on the script's report.
