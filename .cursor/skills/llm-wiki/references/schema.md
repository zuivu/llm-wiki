# LLM Wiki — Schema & Operating Rules

> A personal knowledge base system based on Andrej Karpathy's pattern.
> The Agent (Cursor) builds and maintains the wiki from raw sources. Humans only read the wiki and ask questions.
> This is the complete schema document for the skill — detailed workflows for each command live in `SKILL.md` (same folder).

## Three-Layer Architecture

```
raw/        → Raw sources (immutable — READ ONLY, NEVER MODIFY)
wiki/       → Wiki written & maintained entirely by the Agent
outputs/    → Query results, reports, battlecards, briefs
config.yaml → Configuration for topics, feeds, run schedule
```

## Project Directory Structure (WIKI_ROOT)

```
<wiki-root>/
├── config.yaml                   ← System configuration
├── raw/                          ← Raw sources (MUST NOT BE MODIFIED)
│   ├── articles/                 ← Web articles (markdown, text)
│   ├── reddit/                   ← Reddit threads, pain points
│   ├── papers/                   ← PDFs, research papers
│   ├── notes/                    ← Personal notes
│   ├── media/                    ← Screenshots, diagrams
│   └── assets/                   ← Images downloaded from articles
├── wiki/                         ← Owned entirely by the Agent
│   ├── INDEX.md                  ← Catalog of every wiki page
│   ├── LOG.md                    ← Event timeline
│   ├── entities/                 ← People, organizations, tools, projects
│   ├── concepts/                 ← Concepts, patterns, methodologies
│   ├── sources/                  ← Summary of each raw source
│   └── syntheses/                ← Aggregate analysis, comparisons
├── outputs/                      ← Query results & reports
└── .discoveries/                 ← Metadata for auto-discovery
    ├── feeds.json                ← Sources being tracked
    ├── gaps.json                 ← Knowledge gaps to fill
    └── history.json              ← Sources already processed (avoid duplicates)
```

This skill is self-contained: the schema (this file), variant templates (`assets/variants/`), and the base config (`assets/config.example.yaml`) all live in the skill folder — usable for any project, even when installed at `~/.cursor/skills/`.

## Golden Rules

### 1. Raw sources are immutable
- NEVER modify, delete, or move files in `raw/`
- This is the source of truth — everything in the wiki must be traceable back to raw

### 2. The wiki is owned entirely by the Agent
- Humans do NOT edit the wiki by hand
- The Agent creates, updates, and deletes wiki pages
- Every change must be recorded in LOG.md

### 3. One file per topic
- Each entity, concept, and source summary is its own `.md` file
- File name: `kebab-case.md` (e.g., `andrej-karpathy.md`, `llm-agents.md`)
- Don't create overly long files — split into multiple files if > 500 lines

### 4. Cross-reference with wiki links
- Use the `[[file-name]]` format to link between pages
- Each page should have at least 2 links to other pages
- Orphan pages (nothing links to them) should be detected during lint

### 5. Keep INDEX.md up to date
- Every time a page is created/deleted → update INDEX.md
- Format: `- [Page title](path) — one-line description`
- Group by category: entities, concepts, sources, syntheses

### 6. LOG.md records every activity
- Format: `## [YYYY-MM-DD HH:mm] action | Description`
- Actions: `ingest`, `query`, `lint`, `discover`, `update`
- Each entry states clearly: files created/modified, number of pages affected

## Wiki Page Format

### Entity page (wiki/entities/)

```markdown
---
type: entity
category: person | organization | tool | project
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [list of raw sources]
---

# Entity Name

Short 1-2 sentence description.

## Overview
[Detailed description]

## Notable Points
- [Bullet points]

## Links
- [[related-concept]]
- [[related-entity]]

## Sources
- [Source 1](../raw/path)
- [Source 2](../raw/path)
```

### Concept page (wiki/concepts/)

```markdown
---
type: concept
domain: ai | engineering | business | ...
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [list of raw sources]
---

# Concept Name

Short 1-2 sentence description.

## Definition
[Clear explanation]

## How It Works
[Technical details if needed]

## Examples
[Concrete examples]

## Links
- [[related-concept]]
- [[related-entity]]

## Sources
- [Source 1](../raw/path)
```

### Source summary (wiki/sources/)

```markdown
---
type: source
format: article | paper | note | video | podcast
raw_path: raw/articles/file-name.md
ingested: YYYY-MM-DD
---

# Source Name

## Summary
[2-3 paragraphs summarizing the main content]

## Key takeaways
- [Bullet points — the most important points]

## Entities Mentioned
- [[entity-1]]
- [[entity-2]]

## Concepts Mentioned
- [[concept-1]]
- [[concept-2]]

## Notable Quotes
> "An important quote from the source"
```

### Synthesis page (wiki/syntheses/)

```markdown
---
type: synthesis
topic: analysis topic
created: YYYY-MM-DD
sources_count: N
---

# Analysis Title

## Original Question
[The question or purpose of the analysis]

## Analysis
[Aggregate analysis content]

## Conclusion
[Summary of conclusions]

## Sources Used
- [[source-1]]
- [[source-2]]
```

## Variant-specific rules

When `config.yaml` has `book_mode: true`:
- Check the frontmatter of each raw file → field `chapter: N`
- SKIP the file if `N > config.current_chapter` (spoiler protection)
- Write to LOG: `[SKIP] filename — chapter N > current_chapter M (spoiler protection)`
- Additionally extract: characters, locations, factions, events, themes, quotes
- Detailed schema extensions: `assets/variants/book-companion/schema-extension.md`

When `config.yaml` has `change_detection: true`:
- When re-ingesting an existing source, compare the new content against the current entity page
- If a significant change is detected (pricing, features, positioning) → create `wiki/changes/YYYY-MM-DD-<entity>.md`
- Mark the entity page with `⚡ CHANGED: [description]`
- Write to LOG with the tag `[CHANGE DETECTED]`
- Detailed schema extensions: `assets/variants/competitive-intel/schema-extension.md`

## Auto-Discovery

The system automatically finds new sources based on:

1. **Topics** in config.yaml — periodic web search
2. **Knowledge gaps** — lint detects what's missing → discover finds it automatically
3. **Feeds** — RSS, GitHub repos, Reddit, Hacker News
4. **Snowball** — read references in existing sources → follow links

Cursor has no background loop — re-run `/llm-wiki run` manually when you need to update.

## Language

- Wiki content follows `config.yaml → wiki.language` (default: **English**, keeping technical terms in English)
- File names: English, kebab-case
- Frontmatter: English

## Error Handling

- Web search/fetch fails → log the error to LOG.md, skip that source, continue
- Raw file can't be read (binary, corrupted) → skip, write to LOG
- Wiki too large for context → read INDEX.md first, only read the relevant pages
- config.yaml missing a field → use the default value from this file
