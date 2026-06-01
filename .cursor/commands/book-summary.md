# Book Summary

Generate a structured summary of the entire book wiki — characters, timeline, themes, mysteries. Requires `book_mode: true` in config.yaml. Follow `AGENTS.md`.

## Procedure

1. Read `config.yaml` → book name and `current_chapter`.
2. Read `wiki/INDEX.md` to identify all pages.
3. Read all of `wiki/entities/` (characters, locations, factions).
4. Read all of `wiki/concepts/` (themes, events, quotes).
5. Synthesize a structured summary.

## Output format

```markdown
# [Book] — Book Summary (up to Chapter N)

## Cast of Characters
| Character | Role | Faction | Status |

## Timeline of Key Events
1. [Event] — Chapter N

## Major Factions
- **Name:** description, members, goals

## Key Locations
- **Name:** description, significance

## Major Themes
1. [Theme] — short explanation

## Unresolved Mysteries / Open Questions
- [Question unanswered up to current chapter]

## Notable Quotes
> "[Quote]" — [Character], Chapter N
```

Save to `outputs/book-summary-YYYY-MM-DD.md`.

## Rules

- Only include info up to `current_chapter` (spoiler protection).
- No outside knowledge — only from the wiki.
- If the wiki is too small (< 5 pages) → suggest ingesting more chapters.
