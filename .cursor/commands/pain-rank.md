# Pain Rank

Rank pain points (from Reddit and other sources) by business opportunity. Follow `AGENTS.md`.

## Procedure

1. Read all files in `raw/reddit/`.
2. Read `wiki/concepts/ai-pain-points.md` and `wiki/concepts/micro-saas-pattern.md`.
3. Extract every collected pain point.
4. Score each one on 5 criteria.

## Scoring Framework (each 1–10, max 50)

| Criterion | Description | Weight |
|-----------|-------------|--------|
| **Urgency** | Need a solution now vs. nice-to-have? | x2 |
| **Market Size** | How many people/businesses have this problem? | x2 |
| **Willingness to Pay** | Willing to pay? Already paying for alternatives? | x3 |
| **AI Solvability** | Can AI/LLM solve it well? | x2 |
| **Competition** | Less competition = higher score | x1 |

## Output format

```markdown
# Pain Point Ranking — YYYY-MM-DD

## Top 10 Opportunities
| Rank | Pain Point | Domain | Score | Urgency | Market | WTP | AI-Fit | Comp |
|------|-----------|--------|-------|---------|--------|-----|--------|------|

## Details Top 3
### #1: [Name] — Score: X/50
- Problem / Target user / Proposed solution / Revenue model / Reddit source / Next step

## Idea-to-Spec Pipeline (for #1)
- Problem Statement / Target Persona / MVP Features (3-5) / Tech Stack / Estimated effort
```

Save to `outputs/pain-rank-YYYY-MM-DD.md`.

## Rules

- Only rank pain points present IN THE WIKI — do not invent.
- Explain the reasoning behind each score.
- Top 1 always includes the Idea-to-Spec pipeline.
- Cross-reference `[[micro-saas-pattern]]`, `[[saas-unbundling]]`, `[[ai-pain-points]]`.
