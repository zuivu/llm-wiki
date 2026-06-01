# Ingest

Process every new/unprocessed file in `raw/`. Follow `AGENTS.md` and `.cursor/rules/llm-wiki.mdc`.

## Procedure

1. Read `config.yaml` and `AGENTS.md` for schema and rules.
2. Read `.discoveries/history.json` → list of already-processed files.
3. Scan `raw/` → find files not in history.
4. For each new file:
   a. Read full content (text directly, fetch for URLs, PDF reader for PDFs).
   b. Create source summary → `wiki/sources/`.
   c. Extract entities → create/update `wiki/entities/`.
   d. Extract concepts → create/update `wiki/concepts/`.
   e. Add `[[cross-references]]` to related pages.
   f. Flag contradictions with existing content explicitly.
5. Update `wiki/INDEX.md`.
6. Append to `wiki/LOG.md`.
7. Update `.discoveries/history.json`.

## Rules

- NEVER modify files in `raw/`.
- One source typically creates 5–15 wiki pages.
- New info contradicts existing → keep both, note the contradiction.
- Never fabricate — only write what is in the raw sources.
- Always cite: `[Source: filename](../raw/path)`.
- Respect `book_mode` spoiler protection and `change_detection` if enabled in config.
