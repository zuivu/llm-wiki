# Competitive Brief

Generate a 1-page battlecard for a competitor. The text after the command is the competitor name. Follow `AGENTS.md`.

## Procedure

1. Find the competitor's entity page in `wiki/entities/`.
2. Read all related pages (products, pricing, features).
3. Read `wiki/changes/` if present (recent changes detected).
4. Synthesize into battlecard format.

## Output format

```markdown
# Competitive Brief: [Competitor Name]
*Generated: YYYY-MM-DD | Sources: N wiki pages*

## One-Line Positioning
[How they describe themselves]

## Pricing
| Tier | Price | Key Limits |

## Top Features
- [Feature]: short description

## Recent Moves (last 30 days)
- [Date]: change/announcement

## Known Weaknesses (from reviews & Reddit)
- [Weakness]

## Job Postings Signal
[What they are hiring → roadmap inference]

## How We Differ
[Our differentiation]
```

Save to `outputs/battlecard-<competitor>-YYYY-MM-DD.md`.

## Rules

- Only use info present IN THE WIKI — do not invent.
- If the competitor is not found → suggest: drop competitor info into `raw/` and run `/ingest`.
- If change-detection data exists → highlight changes with `⚡ CHANGED`.
