---
name: azure-devops-code-search
description: "Search Azure Repos code through the Azure DevOps REST API. Use to find symbols, log messages, and references by repository, branch, path, or file type."
---

# Azure DevOps Code Search

Use the REST API directly with existing authorized credentials. Never print tokens.

## Prerequisites

- Confirm organization, project, repository, and branch from the request or existing configuration.
- Check for an available Azure DevOps access token: prefer Microsoft Entra ID; alternatively use an unexpired PAT with **Code (Read)** scope and repository read access.
- Authenticate the HTTP request explicitly: `Authorization: Bearer <access-token>` for Entra ID, or `Authorization: Basic <base64(:PAT)>` for a PAT. An existing CLI login does not automatically authenticate a separate HTTP client.
- If credentials are missing or rejected, ask the user to sign in or configure a token securely; never ask them to paste secrets into chat.

## Search code (Azure DevOps Services)

```http
POST https://almsearch.dev.azure.com/{organization}/{project}/_apis/search/codesearchresults?api-version=7.1
Content-Type: application/json
```

```json
{
  "searchText": "\"connection reset\"",
  "$skip": 0,
  "$top": 10,
  "filters": { "Repository": ["<repository>"], "Branch": ["<branch>"] },
  "includeSnippet": true,
  "includeFacets": false
}
```

Replace placeholders with the requested scope. URL-encode URL components. In PowerShell, preserve literal `$skip`/`$top` keys. Increase `$skip` to paginate only when needed.

## Query examples

```text
"connection reset" ext:cs
RetryPolicy proj:Platform repo:Services
Initialize path:src/network file:*.cs
class:RetryPolicy
Retry AND (timeout OR failure)
```

Search is case-insensitive; `AND` is implicit. Quote filter values containing spaces. Wildcards `*` and `?` cannot lead plain keywords. Code filters such as `class:`, `def:`, and `ref:` depend on language support; do not combine them with phrases or wildcards.

## Results and limits

- Return repository, branch/revision, path, and a short relevant excerpt. Read source before citing line numbers: search offsets are character offsets.
- Check HTTP errors and `infoCode`; empty results do not prove absence. Only the default branch is indexed by default; uncommitted changes are never included.

[REST API and infoCode reference](https://learn.microsoft.com/en-us/rest/api/azure/devops/search/code-search-results/fetch-code-search-results?view=azure-devops-rest-7.1)