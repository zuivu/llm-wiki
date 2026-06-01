# Lint

Health-check the wiki and report issues. Follow `AGENTS.md`.

## Procedure

1. Read `wiki/INDEX.md`, then scan all files in `wiki/`.
2. Check for:
   - **Contradictions**: conflicting claims between pages.
   - **Orphans**: pages nobody links to.
   - **Missing pages**: `[[links]]` pointing to non-existent files.
   - **Stale claims**: old info contradicted by newer sources.
   - **Broken links**: links to raw sources that no longer exist.
   - **Gaps**: important areas with no coverage.
   - **Quality**: pages too short, missing sources, missing cross-refs.
3. Save report → `outputs/lint-YYYY-MM-DD.md`.
4. Update `.discoveries/gaps.json` (used by discover).
5. Append to `wiki/LOG.md`.
6. If `config.yaml → schedule.lint.auto_fix = true` → auto-fix simple issues.

## Report format

```markdown
# Lint Report — YYYY-MM-DD

## Summary
- Total pages: N
- Contradictions: N
- Orphans: N
- Missing pages: N
- Gaps: N

## Details
### Contradictions
...
### Suggestions
- New pages to create: [...]
- Sources to find for gaps: [...]
```
