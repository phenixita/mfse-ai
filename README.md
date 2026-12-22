# mfse-ai

`mfse-ai` è un plugin per Claude Code, Codex e GitHub Copilot. Puoi anche installare le singole skill con `npx skills`. L’agent `docs-reviewer` è disponibile solo per GitHub Copilot.

## Skill

| Skill | Cosa fa |
|---|---|
| [`azdo-pr`](skills/azdo-pr/SKILL.md) | Crea o aggiorna una pull request in Azure DevOps a partire dalle differenze tra due branch. Su richiesta prepara solo il titolo e la descrizione. |
| [`azure-devops-cli`](skills/azure-devops-cli/SKILL.md) | Gestisce progetti, repository, pipeline e work item di Azure DevOps tramite Azure CLI. |
| [`azure-devops-code-search`](skills/azure-devops-code-search/SKILL.md) | Cerca simboli, messaggi di log e riferimenti in Azure Repos tramite API REST. |
| [`commit-message`](skills/commit-message/SKILL.md) | Propone un messaggio in formato Conventional Commits a partire dalle modifiche Git. |
| [`find-docs`](skills/find-docs/SKILL.md) | Cerca documentazione aggiornata ed esempi di codice con la CLI di Context7. |
| [`italiano-semplice`](skills/italiano-semplice/SKILL.md) | Scrive e rivede testi in italiano per renderli chiari e scorrevoli. |
| [`vertical-slice-development`](skills/vertical-slice-development/SKILL.md) | Suddivide lo sviluppo di una funzionalità in piccoli passi, ciascuno con un risultato completo e verificabile. |

## Agent per GitHub Copilot

[`docs-reviewer`](com.github.copilot/agents/docs-reviewer.agent.md) confronta la documentazione con il codice e segnala le incongruenze indicando file, riga e correzione proposta. Non modifica i file.

## Installazione

Il plugin si chiama `mfse-ai`, il marketplace `phenixita`.

### Solo skill, con `npx skills`

Richiede Node.js 22.20 o successivo.

```powershell
npx skills add phenixita/mfse-ai --list
npx skills add phenixita/mfse-ai            # nel progetto corrente
npx skills add phenixita/mfse-ai -g         # per l'utente
```

Per installare una sola skill, aggiungi il suo nome con `--skill`, ad esempio `npx skills add phenixita/mfse-ai --skill commit-message`.

### Claude Code

```powershell
claude plugin marketplace add phenixita/mfse-ai
claude plugin install mfse-ai@phenixita
```

Installa solo le skill. La skill si richiama con `/mfse-ai:commit-message`.

### GitHub Copilot CLI

```powershell
copilot plugin marketplace add phenixita/mfse-ai
copilot plugin install mfse-ai@phenixita
```

Installa skill e agent (`mfse-ai:docs-reviewer`). Aggiornamento: `copilot plugin update mfse-ai`.

### Codex

```powershell
codex plugin marketplace add phenixita/mfse-ai
codex plugin add mfse-ai@phenixita
```

Installa solo le skill.

## Limiti

- [skills.sh](https://skills.sh) non prevede registrazione: le skill compaiono grazie alla telemetria anonima delle installazioni fatte con la CLI `skills` da un repository pubblico. Con `DISABLE_TELEMETRY=1` o `DO_NOT_TRACK=1` l'installazione non viene conteggiata.
- Pubblicare il marketplace **non lo abilita** in Copilot cloud, Claude web o Codex cloud: ognuno richiede una configurazione separata.

## Struttura

```text
plugin.json                        manifest Agent Plugins (Copilot, Codex)
.claude-plugin/plugin.json         manifest Claude Code
.claude-plugin/marketplace.json    catalogo condiviso da Claude Code, Copilot e Codex
skills/<nome>/SKILL.md             istruzioni della skill (unica copia)
skills/azdo-pr/scripts/            script PowerShell per le pull request
skills/azure-devops-cli/references/ guide ed esempi per Azure DevOps
com.github.copilot/agents/         agent GitHub Copilot (unica copia)
templates/                         modelli per nuove skill e nuovi agent
```

## Aggiungere contenuti

**Skill:** copia `templates/skill/SKILL.md.template` in `skills/<nome>/SKILL.md`; `name` deve coincidere con la cartella.

**Agent GitHub Copilot:** copia `templates/agent/copilot.agent.md.template` in `com.github.copilot/agents/<nome>.agent.md`. Compila `name` (uguale a `<nome>`) e `description` su una riga ciascuno, poi scrivi le istruzioni nel corpo Markdown. Modifica direttamente questo file: non serve generare altre copie.

### Verifica delle skill

```powershell
npx skills add . --list
```

Per provare il plugin in locale, usa `.\` al posto di `phenixita/mfse-ai` nei comandi `marketplace add`.

I manifest non dichiarano `version`: Claude Code usa il commit come versione, quindi ogni commit è un aggiornamento.
