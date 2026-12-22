# Pipelines, Builds & Releases

## Table of Contents
- [Pipelines](#pipelines)
- [Run only selected YAML stages](#run-only-selected-yaml-stages)
- [Pipeline Runs](#pipeline-runs)
- [Builds](#builds)
- [Build Definitions](#build-definitions)
- [Releases](#releases)
- [Release Definitions](#release-definitions)
- [Universal Packages (Artifacts)](#universal-packages-artifacts)

---

## Pipelines

### List Pipelines

```bash
az pipelines list --output table
az pipelines list --query "[?name=='myPipeline']"
az pipelines list --folder-path 'folder/subfolder'
```

### Create Pipeline

```bash
# From local repository context (auto-detects settings)
az pipelines create --name 'ContosoBuild' --description 'Pipeline for contoso project'

# With specific branch and YAML path
az pipelines create \
  --name {pipeline-name} \
  --repository {repo} \
  --branch main \
  --yaml-path azure-pipelines.yml \
  --description "My CI/CD pipeline"

# For GitHub repository
az pipelines create \
  --name 'GitHubPipeline' \
  --repository https://github.com/Org/Repo \
  --branch main \
  --repository-type github

# Skip first run
az pipelines create --name 'MyPipeline' --skip-run true
```

### Show Pipeline

```bash
az pipelines show --id {pipeline-id}
az pipelines show --name {pipeline-name}
```

### Update Pipeline

```bash
az pipelines update --id {pipeline-id} --name "New name" --description "Updated description"
```

### Delete Pipeline

```bash
az pipelines delete --id {pipeline-id} --yes
```

### Run Pipeline

```bash
# Run by name
az pipelines run --name {pipeline-name} --branch main

# Run by ID
az pipelines run --id {pipeline-id} --branch refs/heads/main

# With parameters
az pipelines run --name {pipeline-name} --parameters version=1.0.0 environment=prod

# With variables
az pipelines run --name {pipeline-name} --variables buildId=123 configuration=release

# Open results in browser
az pipelines run --name {pipeline-name} --open
```

## Pipeline Runs

### Run only selected YAML stages

Use `az devops invoke` with the Pipelines Runs API. `az pipelines run` does
not expose a `--stages` switch. `stagesToSkip` contains stage **IDs**, not
display names: compute every stage outside the user's requested selection.
Never silently include prerequisite stages when the user requested only one.

Read the current entry YAML and templates from the intended branch first.
For expanded/template-generated stage IDs, use a `previewRun: true` request
without exclusions, then inspect `finalYaml` in memory. Preview does not queue
a build. Do not print the full expanded YAML or secret variables.

**Dependency constraint (observed 2026-12-02):** excluding all root stages
while the selected stage still has `dependsOn` can fail even in preview with:

```text
The pipeline must contain at least one stage with no dependencies.
```

`stagesToSkip` does not clear the selected stage's dependencies. Use an existing
pipeline parameter for standalone execution when available. Otherwise explain
the constraint; do not modify the pipeline, enable unrelated stages, or bypass
prerequisite checks without user authorization.

PowerShell recipe (fill in the verified identifiers; use the session artifact
directory for the JSON file, not the repository):

```powershell
$organization = 'https://dev.azure.com/ORG'
$project = 'PROJECT'
$pipelineId = 142
$branch = 'refs/heads/BRANCH'
$commit = 'FULL_PUSHED_COMMIT_SHA'
$requestPath = 'C:\session-artifacts\selected-stages.json'
$allStages = @('setup', 'deploy') # From current/expanded YAML, never guessed.
$selectedStages = @('deploy')

if (!$selectedStages.Count -or
    @($selectedStages | Where-Object { $_ -notin $allStages }).Count) {
    throw 'Requested selection is empty or contains an unknown stage.'
}
$request = @{
    previewRun = $true
    resources = @{ repositories = @{ self = @{
        refName = $branch
        version = $commit
    } } }
    stagesToSkip = @($allStages | Where-Object { $_ -notin $selectedStages })
    templateParameters = @{} # Set an existing standalone parameter if needed.
}
$request | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $requestPath -Encoding utf8
$previewJson = az devops invoke --organization $organization --area pipelines --resource runs `
    --route-parameters "project=$project" "pipelineId=$pipelineId" `
    --api-version 7.1 --http-method POST --in-file $requestPath --output json
if ($LASTEXITCODE -ne 0) { throw 'Preview rejected; no build was queued.' }
$preview = ($previewJson -join "`n") | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($preview.finalYaml)) {
    throw 'Preview returned no compiled YAML.'
}
```

Before queuing, inspect the preview: selected stage IDs, resolved dependencies,
agent pool, kubeconfig/secure-file **names**, and target environment must match
the request. `finalYaml` from a preview with `stagesToSkip` contains only the
remaining stages: compare that stage list directly with the requested selection,
not with the skip list. The remaining selected graph must be valid. A successful
preview does not prove the deployed application is healthy.

Azure may validate Secure File references from skipped stages at queue time.
For example, previewing only `{selected-stage}` may succeed, while the run
fails validation because Secure Files referenced by included and skipped
stages are missing or unauthorized. Inspect file names and authorization
metadata without downloading or exposing their contents.

After confirming the selection, change only `previewRun` to `$false`, serialize
the same request, and POST it once to the same endpoint. Capture the returned
`id`, repository `refName`/`version`, and `_links.web.href`. If the result is
uncertain (timeout or lost response), inspect recent runs before retrying;
never blindly queue a duplicate deployment.

Monitor the build and its timeline using the returned ID:

```powershell
az pipelines runs show --id $runId --organization $organization --project $project `
    --query '{id:id,status:status,result:result,sourceBranch:sourceBranch,sourceVersion:sourceVersion}' --output json
az devops invoke --organization $organization --area build --resource timeline `
    --route-parameters "project=$project" "buildId=$runId" --api-version 7.1 `
    --query 'records[?type==`Stage`].{stage:identifier,state:state,result:result}' --output json
```

Check that only requested stages ran and that excluded stages are skipped or
absent. Check the final result, not just queue acceptance. On failure, retrieve
only relevant failed-task logs and redact secrets. Keep monitoring read-only;
do not retry a deployment or change its scope without a clear reason.

**Repository example (placeholders)**

Entry: `{repository-name}\pipelines\{pipeline-path}\{pipeline-file}.yml`.
The `{selected-stage}` stage depends on `{dependency-stage-1}` and
`{dependency-stage-2}`; a preview skipping all other stages was rejected with
the dependency error above. The expected secure files are
`{secure-file-1}` and `{secure-file-2}`. Re-enumerate current stages instead
of copying a stale skip list, and always take the branch and commit from the
user request.

### List Runs

```bash
az pipelines runs list --pipeline {pipeline-id}
az pipelines runs list --name {pipeline-name} --top 10
az pipelines runs list --branch main --status completed
```

### Show Run Details

```bash
az pipelines runs show --run-id {run-id}
az pipelines runs show --run-id {run-id} --open
```

### Pipeline Artifacts

```bash
# List artifacts for a run
az pipelines runs artifact list --run-id {run-id}

# Download artifact
az pipelines runs artifact download \
  --artifact-name '{artifact-name}' \
  --path {local-path} \
  --run-id {run-id}

# Upload artifact
az pipelines runs artifact upload \
  --artifact-name '{artifact-name}' \
  --path {local-path} \
  --run-id {run-id}
```

### Pipeline Run Tags

```bash
# Add tag to run
az pipelines runs tag add --run-id {run-id} --tags production v1.0

# List run tags
az pipelines runs tag list --run-id {run-id} --output table
```

## Builds

### List Builds

```bash
az pipelines build list
az pipelines build list --definition {build-definition-id}
az pipelines build list --status completed --result succeeded
```

### Queue Build

```bash
az pipelines build queue --definition {build-definition-id} --branch main
az pipelines build queue --definition {build-definition-id} --parameters version=1.0.0
```

### Show Build Details

```bash
az pipelines build show --id {build-id}
```

### Cancel Build

```bash
az pipelines build cancel --id {build-id}
```

### Build Tags

```bash
# Add tag to build
az pipelines build tag add --build-id {build-id} --tags prod release

# Delete tag from build
az pipelines build tag delete --build-id {build-id} --tag prod
```

## Build Definitions

### List Build Definitions

```bash
az pipelines build definition list
az pipelines build definition list --name {definition-name}
```

### Show Build Definition

```bash
az pipelines build definition show --id {definition-id}
```

## Releases

### List Releases

```bash
az pipelines release list
az pipelines release list --definition {release-definition-id}
```

### Create Release

```bash
az pipelines release create --definition {release-definition-id}
az pipelines release create --definition {release-definition-id} --description "Release v1.0"
```

### Show Release

```bash
az pipelines release show --id {release-id}
```

## Release Definitions

### List Release Definitions

```bash
az pipelines release definition list
```

### Show Release Definition

```bash
az pipelines release definition show --id {definition-id}
```

## Universal Packages (Artifacts)

### Publish Package

```bash
az artifacts universal publish \
  --feed {feed-name} \
  --name {package-name} \
  --version {version} \
  --path {package-path} \
  --project {project}
```

### Download Package

```bash
az artifacts universal download \
  --feed {feed-name} \
  --name {package-name} \
  --version {version} \
  --path {download-path} \
  --project {project}
```
