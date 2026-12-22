---
name: commit-message
description: Scrive un messaggio di commit in formato Conventional Commits a partire dalle modifiche git. Usala quando l'utente chiede un messaggio di commit o di preparare un commit.
---

# Messaggio di commit

1. Leggi le modifiche in staging con `git diff --staged`; se non ce ne sono, usa `git diff`.
2. Scrivi la riga di oggetto come `<tipo>(<scope>): <descrizione>`, massimo 72 caratteri.
   - Tipi: `feat`, `fix`, `docs`, `refactor`, `test`, `build`, `ci`, `chore`.
   - Lo scope è facoltativo.
3. Aggiungi un corpo solo se serve spiegare il perché della modifica.
4. Se le modifiche riguardano argomenti indipendenti, proponi commit separati.
5. Mostra il messaggio e non eseguire il commit senza una richiesta esplicita.

Rispetta la lingua usata nella cronologia del repository (`git log -10 --oneline`).
