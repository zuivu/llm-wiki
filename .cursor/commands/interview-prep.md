# Interview Prep

Generate a 1-page interview prep brief for a company. The text after the command is the company name. Follow `AGENTS.md`.

## Procedure

1. Find the company's entity page in `wiki/entities/`.
2. Read all related pages (roles, culture, tech stack, news).
3. Read related `wiki/sources/` for that company.
4. Synthesize into interview-prep format.

## Output format

```markdown
# Interview Prep: [Company Name]
*Generated: YYYY-MM-DD | Sources: N wiki pages*

## Company Overview
[business model, stage, size]

## Tech Stack
[what is known]

## Engineering Culture
- [signal]

## Recent News (last 30 days)
- [Date]: news item

## The Role
[JD summary if collected]

## Interview Process (from Glassdoor/Reddit)
1. [Round]: format, duration, focus

## Known Interview Questions
- [Question]

## Green Flags
- [Positive signal]

## Red Flags / Watch Out For
- [Warning]

## Questions to Ask Them
- [Specific, research-based question]
```

Save to `outputs/interview-prep-<company>-YYYY-MM-DD.md`.

## Rules

- Only use info present IN THE WIKI.
- Missing data → note "No data — consider adding [source type]".
- Questions to Ask must be specific (not generic), grounded in your research.
