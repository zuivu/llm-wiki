# Digest

Generate a daily brief — summarize all wiki changes in the last 24h. Follow `AGENTS.md`.

## Procedure

1. Read `wiki/LOG.md` → filter entries from the last 24h.
2. Read the new/updated wiki pages in that window.
3. Synthesize a concise report.
4. Save to `outputs/digest-YYYY-MM-DD.md`.

## Output format

```markdown
# Daily Digest — YYYY-MM-DD

## New sources (N)
- [name] — one-line summary

## New wiki pages (N)
- [name] — one-line description

## Top 3 Insights
1. ...
2. ...
3. ...

## New Pain Points (from Reddit)
| Pain Point | Domain | Upvotes | Opportunity |
|------------|--------|---------|-------------|
| ... | ... | ... | ... |

## Knowledge Gaps to fill
- [gap 1]

## Stats
- Wiki: N pages (+X today)
- Sources: N (+Y today)
- Health: Good/Warning
```
