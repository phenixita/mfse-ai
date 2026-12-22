# mfse-ai

Le mie personalizzazioni per i coding agent (skill e agent custom), in un unico repository utilizzabile con `npx skills`, Claude Code, Codex e GitHub Copilot.

## Cosa contiene

| Nome | Tipo | Cosa fa |
|---|---|---|
| `commit-message` | skill | Scrive messaggi di commit in formato Conventional Commits |
| `docs-reviewer` | agent | Controlla che la documentazione sia coerente con il codice |

## Installazione

Il plugin si chiama `mfse-ai`, il marketplace `phenixita`.

### Qualsiasi agent, con `npx skills`

Richiede Node.js 22.20 o successivo.

```powershell
npx skills add phenixita/mfse-ai --list
npx skills add phenixita/mfse-ai            # nel progetto corrente
npx skills add phenixita/mfse-ai -g         # per l'utente
```

**Installa solo le skill, non gli agent.**

### Claude Code

```powershell
claude plugin marketplace add phenixita/mfse-ai
claude plugin install mfse-ai@phenixita
```

Installa skill e agent. La skill si richiama con `/mfse-ai:commit-message`.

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

**Il plugin installa solo le skill.** Gli agent vanno copiati a mano da un clone del repository, e ricopiati dopo ogni modifica:

```powershell
git clone https://github.com/phenixita/mfse-ai.git
New-Item -ItemType Directory -Force "$HOME\.codex\agents" | Out-Null
Copy-Item mfse-ai\codex\agents\*.toml "$HOME\.codex\agents\"
```

La copia sovrascrive eventuali agent personali con lo stesso nome. Per usarli solo in un progetto, copiali in `.codex\agents\` del progetto.

## Limiti

- `npx skills` installa soltanto le skill: per gli agent serve il plugin (Claude Code, Copilot) o la copia manuale (Codex).
- [skills.sh](https://skills.sh) non prevede registrazione: le skill compaiono grazie alla telemetria anonima delle installazioni fatte con la CLI `skills` da un repository pubblico. Con `DISABLE_TELEMETRY=1` o `DO_NOT_TRACK=1` l'installazione non viene conteggiata.
- Pubblicare il marketplace **non lo abilita** in Copilot cloud, Claude web o Codex cloud: ognuno richiede una configurazione separata.

## Struttura

```text
plugin.json                        manifest Agent Plugins (Copilot, Codex)
.claude-plugin/plugin.json         manifest Claude Code
.claude-plugin/marketplace.json    catalogo condiviso da Claude Code, Copilot e Codex
skills/<nome>/SKILL.md             skill (unica copia)
agents/<nome>.md                   agent per Claude Code
com.github.copilot/agents/         agent per GitHub Copilot
codex/agents/                      agent per Codex
templates/                         modelli per nuove skill e nuovi agent
scripts/validate.mjs               controlli di coerenza
```

## Aggiungere contenuti

**Skill:** copia `templates\skill\SKILL.md.template` in `skills\<nome>\SKILL.md`; `name` deve coincidere con la cartella.

**Agent:** copia i tre modelli di `templates\agent\` in `agents\<nome>.md`, `com.github.copilot\agents\<nome>.agent.md` e `codex\agents\<nome>.toml`, con lo stesso `name` e la stessa `description`.

Poi verifica:

```powershell
node scripts/validate.mjs
npx skills add . --list
```

Per provare il plugin in locale, usa `.\` al posto di `phenixita/mfse-ai` nei comandi `marketplace add`.

I manifest non dichiarano `version`: Claude Code usa il commit come versione, quindi ogni commit è un aggiornamento.
