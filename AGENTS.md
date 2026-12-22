# Istruzioni per i coding agent

Repository di personalizzazioni (skill e agent custom), distribuito come un unico plugin dalla radice.

- Le skill esistono in una sola copia: `skills/<nome>/SKILL.md`. Il `name` nel frontmatter coincide con la cartella.
- Ogni agent ha tre file mantenuti a mano, con stesso nome e stessa `description`; aggiornali insieme:
  - `agents/<nome>.md` (Claude Code)
  - `com.github.copilot/agents/<nome>.agent.md` (GitHub Copilot)
  - `codex/agents/<nome>.toml` (Codex)
- Il nome del plugin (`mfse-ai`) è uguale in `plugin.json`, `.claude-plugin/plugin.json` e `.claude-plugin/marketplace.json`.
- `plugin.json` segue lo schema chiuso Agent Plugins: non aggiungere campi sconosciuti.
- I file in `templates/` terminano in `.template`.
- Non aggiungere generatori o un secondo catalogo marketplace senza che uno strumento lo richieda.

Prima di consegnare:

```powershell
node scripts/validate.mjs
npx skills add . --list
```
