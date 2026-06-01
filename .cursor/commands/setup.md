# Setup

Initialize the wiki from a prebuilt variant template in `variants/`. The text after the command is the variant name. Follow `AGENTS.md`.

**Available variants:** `book-companion`, `competitive-intel`, `job-search`

## Procedure

1. Verify `variants/<variant-name>/` exists. If not → list available variants.
2. If `config.yaml` does not exist → copy `variants/<variant-name>/config.yaml` to repo root.
   (If it already exists → ask before overwriting; default is NO.)
3. Read `variants/<variant-name>/AGENTS.md` → merge schema extensions into `AGENTS.md` (and reflect any new entity/concept types in `.cursor/rules/llm-wiki.mdc` so they stay always-on).
4. Create full folder structure if missing: `raw/`, `wiki/entities/`, `wiki/concepts/`, `wiki/sources/`, `wiki/syntheses/`, `outputs/`, `.discoveries/`.
5. Copy `variants/<variant-name>/sample-data/*` → `raw/articles/`.
6. Run `/ingest` automatically on the copied sample data.
7. Report results and suggest first queries.

## Rules

- Always run ingest after copying sample data so the wiki has content immediately.
- For book-companion, remind the user to update `current_chapter` in config.yaml as they read.
