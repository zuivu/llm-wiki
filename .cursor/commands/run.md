# Run full cycle

Run the full LLM Wiki cycle: discover → ingest → lint. Follow `AGENTS.md` and `.cursor/rules/llm-wiki.mdc`.

## Procedure

1. Read `config.yaml` → understand topics, feeds, and settings.
2. Run **discover** (`/discover`): find new sources based on topics/gaps.
3. Run **ingest** (`/ingest`): process all new files in `raw/`.
4. Run **lint** (`/lint`): health-check the wiki.
5. If lint finds critical gaps → run one more discover+ingest round.
6. Save a summary report → `outputs/run-YYYY-MM-DD.md`.
7. Append to `wiki/LOG.md`.

**Limit:** max 2 discover-ingest rounds to avoid infinite loops.
