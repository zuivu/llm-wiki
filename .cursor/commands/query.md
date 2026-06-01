# Query

Answer a question using ONLY the wiki content. The text after the command is the question. Follow `AGENTS.md`.

## Procedure

1. Read `wiki/INDEX.md` → find relevant pages.
2. Read those wiki pages (enough context, not just 1–2 pages).
3. Synthesize an answer with `[[wiki-page]]` citations.
4. If the answer has analytical value (comparison, analysis) → save to `wiki/syntheses/` or `outputs/`.
5. Append to `wiki/LOG.md`.

## Rules

- Answer ONLY from wiki content, not from external knowledge.
- If the wiki lacks info → say so and suggest what to discover.
- Comparisons/analyses → automatically save as a synthesis page.
- Output format is flexible: prose, comparison tables, bullet points.
