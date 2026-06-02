---
name: llm-wiki
description: Build and maintain a personal knowledge base following the LLM Wiki pattern (Karpathy). Supports init, ingest, query, lint, discover, run, digest, pain-rank, setup, book-summary, competitive-brief, interview-prep.
---

# LLM Wiki — Cursor Skill

A personal knowledge base system. The agent builds and maintains a wiki from raw sources.
Based on Andrej Karpathy's pattern, extended with auto-discovery.

> Full schema & rules: `references/schema.md` (read when needed). This skill contains detailed workflows for each command.
> **Self-contained:** the schema, variant templates (`assets/variants/`), and base config (`assets/config.example.yaml`) all live in the skill folder — copy this folder into `~/.cursor/skills/` to use `/llm-wiki` across ANY repo.

## How to Invoke

Type `/llm-wiki` in Cursor Agent chat, followed by a sub-command and arguments in the text — e.g. `/llm-wiki ingest` or `/llm-wiki query "Compare RAG vs Wiki"`. Parse the text after `/llm-wiki` to determine the sub-command.

## Sub-commands

This skill supports the following sub-commands:

| Command | Description | Example |
|---------|-------------|---------|
| `init` | Create a new wiki for a topic | `/llm-wiki init "AI Agents"` |
| `ingest` | Process new sources in raw/ | `/llm-wiki ingest` |
| `query` | Q&A based on the wiki | `/llm-wiki query "Compare RAG vs Wiki"` |
| `lint` | Check wiki health | `/llm-wiki lint` |
| `discover` | Automatically find new sources | `/llm-wiki discover` |
| `run` | Run the full cycle: discover → ingest → lint | `/llm-wiki run` |
| `status` | View wiki status | `/llm-wiki status` |
| `digest` | Daily brief — summarize wiki changes from the last 24h | `/llm-wiki digest` |
| `pain-rank` | Rank pain points by business opportunity | `/llm-wiki pain-rank` |
| `setup` | Initialize a wiki from a built-in variant template | `/llm-wiki setup book-companion` |
| `book-summary` | Structured summary of an entire book wiki | `/llm-wiki book-summary` |
| `competitive-brief` | 1-pager battlecard for a competitor | `/llm-wiki competitive-brief "Linear"` |
| `interview-prep` | 1-pager interview prep for a company | `/llm-wiki interview-prep "Stripe"` |

If no sub-command is given → display the status and ask the user what they want to do.

## Working Directory

```
WIKI_ROOT = <current working directory>
```

WIKI_ROOT is the current project directory (where `config.yaml` + `wiki/` + `raw/` live). If this structure doesn't exist yet → run `setup <variant>` or `init` to initialize it.

Before running a command: read `references/schema.md` (in the skill folder — page schema & format) and the project's `config.yaml`. If the project has `.cursor/rules/llm-wiki.mdc`, it is already loaded always-on.

## Command: init

**Purpose:** Initialize a new wiki or add a new topic to the existing wiki.

**Workflow:**
1. Read `references/schema.md` and `config.yaml`
2. If the argument is a new topic → add it to `config.yaml` → topics
3. If the wiki has no folder structure yet → create it per the schema in `references/schema.md`
4. Write to LOG.md

**Example:**
```
/llm-wiki init "Rust Programming"
→ Add the topic "Rust Programming" to config.yaml
→ Auto-generated keywords: ["Rust language", "Rust programming", "cargo", "rustc"]
```

## Command: ingest

**Purpose:** Process every new/unprocessed file in `raw/`.

**Workflow:**
1. Apply the schema & rules in `references/schema.md`
2. Read `.discoveries/history.json` → get the list of processed files
3. Scan `raw/` → find files not yet in the history
4. For each new file:
   a. Read the content (use Read for text, WebFetch for URLs, a PDF reader for PDFs)
   b. Create a source summary → `wiki/sources/`
   c. Extract entities → create/update `wiki/entities/`
   d. Extract concepts → create/update `wiki/concepts/`
   e. Add cross-references `[[links]]` to related pages
   f. Detect contradictions → note them on the relevant pages
5. Update `wiki/INDEX.md`
6. Write to `wiki/LOG.md`
7. Update `.discoveries/history.json`

**IMPORTANT rules:**
- NEVER modify files in `raw/`
- Each source can affect 5-15 wiki pages
- Always cite the source: `[Source: filename](../raw/path)`
- If new information contradicts old information → keep both and note it clearly
- Don't fabricate information — only write what's in the raw sources
- Batch size follows config.yaml → `schedule.ingest.batch_size`

## Command: query

**Purpose:** Q&A based on the wiki content.

**Workflow:**
1. Read `wiki/INDEX.md` → find pages relevant to the question
2. Read the relevant wiki pages (read enough context, not just 1-2 pages)
3. Synthesize an answer with citations `[[wiki-page]]`
4. If the answer has analytical value → save it to `wiki/syntheses/` or `outputs/`
5. Write to LOG.md

**Rules:**
- Answer BASED ON THE WIKI, don't use outside knowledge
- If the wiki lacks information → say so clearly and suggest a topic to discover
- Comparisons and analyses → automatically save as a synthesis page
- Flexible output format: markdown, comparison tables, bullet points

**Example:**
```
/llm-wiki query "Compare traditional RAG vs the LLM Wiki pattern"
→ Read INDEX.md → find pages about RAG, LLM Wiki
→ Read the relevant pages
→ Create a comparison table
→ Save to wiki/syntheses/rag-vs-llm-wiki.md
```

## Command: lint

**Purpose:** Check wiki health and detect problems.

**Workflow:**
1. Read all of `wiki/INDEX.md`
2. Scan every file in `wiki/`
3. Check for:
   - **Contradictions**: conflicting information across pages
   - **Orphans**: pages nothing links to
   - **Missing pages**: a `[[link]]` pointing to a page that doesn't exist yet
   - **Stale claims**: old information refuted by newer sources
   - **Broken links**: links to a raw source that no longer exists
   - **Gaps**: important areas lacking coverage
   - **Quality**: pages that are too short, lack sources, or lack cross-refs
4. Create a report → `outputs/lint-YYYY-MM-DD.md`
5. Update `.discoveries/gaps.json` (for discover to use)
6. Write to LOG.md
7. If `config.yaml → schedule.lint.auto_fix = true` → automatically fix simple issues

**Output format:**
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
### Recommendations
- Create new pages: [list]
- Find sources for: [list of gaps]
```

## Command: discover

**Purpose:** Automatically find new sources from the internet.

**Workflow:**
1. Read `config.yaml` → topics, feeds, discovery settings
2. Read `.discoveries/gaps.json` → knowledge gaps to fill
3. Read `.discoveries/history.json` → avoid duplicates
4. Run the strategies in the config:
   a. **reddit_scan**: WebSearch `site:reddit.com` by the subreddits + keywords in config.yaml → find pain points, use cases, ideas. Save to `raw/reddit/YYYY-MM-DD-slug.md`. Extract: the root problem, the proposed solution, upvotes, sentiment.
   b. **github_trending**: WebSearch GitHub trending repos filtered by languages/topics
   c. **github_watch**: Check the repos/orgs/people in the config → new releases, new repos
   d. **web_search**: WebSearch by each topic's keywords
   e. **feed_poll**: Check RSS feeds, Hacker News
   f. **gap_fill**: WebSearch by the gaps from lint
   g. **snowball**: Read references in the wiki → follow links not yet captured
5. For each source found:
   a. Check for dedup (URL, title)
   b. WebFetch the content
   c. Save to `raw/articles/YYYY-MM-DD-slug.md` with frontmatter:
      ```yaml
      ---
      title: "Title"
      url: "https://..."
      discovered: YYYY-MM-DD
      topic: "topic name"
      ---
      ```
6. Update `.discoveries/history.json`
7. Write to LOG.md
8. **Automatically trigger ingest** for the new sources

**Rules:**
- Max sources per `config.yaml → schedule.discover.max_sources`
- Priority: gaps > reddit pain points > trending > feeds
- Only capture quality content (in-depth articles, papers, guides, high-upvote posts)
- Skip: ads, shallow listicles, duplicate content
- Reddit posts: extract the pain point + solution, categorize by domain (business, dev, consumer)
- Save reddit to `raw/reddit/` (separate from `raw/articles/`)

## Command: run

**Purpose:** Run the full cycle automatically.

**Workflow:**
```
discover → ingest → lint → (if new gaps appear → discover again)
```

1. Run `discover` → find new sources (Reddit, GitHub trending, web search)
2. Run `ingest` → process every new file in raw/
3. Run `lint` → check health
4. If lint detects critical gaps → run one more discover+ingest round
5. Create a summary report → `outputs/run-YYYY-MM-DD.md`
6. Write to LOG.md

**Limit:** At most 2 discover-ingest rounds to avoid infinite loops.

## Command: status

**Purpose:** Display the current wiki status.

**Output:**
```
LLM Wiki Status
═══════════════
Wiki: My LLM Wiki
Topics: 3 (LLM Agents, Claude Code, AI Engineering)
Raw sources: N files
Wiki pages: N pages (E entities, C concepts, S sources, Y syntheses)
Last ingest: YYYY-MM-DD
Last lint: YYYY-MM-DD
Last discover: YYYY-MM-DD
Knowledge gaps: N
Orphan pages: N
Health: Good | Warning | Needs Attention
```

## Command: digest

**Purpose:** Create a daily brief — summarize every wiki change in the last 24h and highlight new insights.

**Workflow:**
1. Read `wiki/LOG.md` → filter entries from the last 24h
2. Read the wiki pages created/updated during that window
3. Synthesize into a concise report

**Output format:**
```markdown
# Daily Digest — YYYY-MM-DD

## New Sources (N)
- [source name] — 1-line summary

## New Wiki Pages (N)
- [page name] — 1-line description

## Top 3 Insights
1. [Most important insight — drawn from syntheses or new cross-references]
2. [Second insight]
3. [Third insight]

## Newly Discovered Pain Points (from Reddit)
| Pain Point | Domain | Upvotes | Opportunity |
|------------|--------|---------|-------------|
| ... | ... | ... | ... |

## Knowledge Gaps to Fill
- [gap 1]
- [gap 2]

## Stats
- Wiki: N pages (+X today)
- Sources: N (+Y today)
- Health: Good/Warning
```

Save to: `outputs/digest-YYYY-MM-DD.md`

## Command: pain-rank

**Purpose:** Rank pain points from Reddit and other sources by business potential.

**Workflow:**
1. Read all files in `raw/reddit/`
2. Read `wiki/concepts/ai-pain-points.md` and `wiki/concepts/micro-saas-pattern.md`
3. Extract every collected pain point
4. Score each pain point against 5 criteria

**Scoring Framework (each criterion 1-10, max total 50):**

| Criterion | Description | Weight |
|-----------|-------------|--------|
| **Urgency** | Do users need a solution now? Or is it "nice to have"? | x2 |
| **Market Size** | How many people/businesses have this problem? | x2 |
| **Willingness to Pay** | Willing to pay? Already paying for alternatives? | x3 |
| **AI Solvability** | Can AI/LLM solve this well? | x2 |
| **Competition** | Less competition = higher score | x1 |

**Output format:**
```markdown
# Pain Point Ranking — YYYY-MM-DD

## Top 10 Opportunities

| Rank | Pain Point | Domain | Score | Urgency | Market | WTP | AI-Fit | Comp |
|------|-----------|--------|-------|---------|--------|-----|--------|------|
| 1 | ... | B2B | 42/50 | 9 | 8 | 9 | 8 | 8 |
| 2 | ... | Consumer | 38/50 | 7 | 9 | 7 | 9 | 6 |

## Top 3 Details

### #1: [Pain Point Name] — Score: 42/50
- **Problem:** [Specific description]
- **Target user:** [Who has this problem]
- **Proposed solution:** [MVP concept]
- **Revenue model:** [How it makes money]
- **Reddit source:** [Links/upvotes]
- **Next step:** [Specific next action]

### #2: ...
### #3: ...

## Idea-to-Spec Pipeline (for #1)
- Problem Statement: ...
- Target User Persona: ...
- MVP Features (3-5): ...
- Tech Stack Suggestion: ...
- Estimated effort: ... (human) / ... (CC)
```

Save to: `outputs/pain-rank-YYYY-MM-DD.md`

**Rules:**
- Only rank pain points that ARE IN THE WIKI — don't fabricate any
- The scoring must explain the reasoning for each score
- The #1 entry always includes an Idea-to-Spec pipeline
- Cross-reference with [[micro-saas-pattern]], [[saas-unbundling]], [[ai-pain-points]]

## Language & Format

- Wiki content: follow `config.yaml → wiki.language` (default **English**); technical terms stay in English
- File names: English, kebab-case
- Frontmatter: English
- Wiki links: `[[kebab-case-name]]`
- Cross-refs: each page has at least 2 links to other pages
- Citations: `[Source: filename](../raw/path)`

## Command: setup

**Purpose:** Initialize a wiki from a built-in variant template in the skill (`assets/variants/`). Works in ANY folder — the templates ship with the skill.

**Syntax:** `/llm-wiki setup <variant-name>`

**Available variants (in `assets/variants/`):** `book-companion`, `competitive-intel`, `job-search`

**Workflow:**
1. Check that `assets/variants/<variant-name>/` exists in the skill folder. If not → list the available variants.
2. If `WIKI_ROOT/config.yaml` doesn't exist yet → copy `assets/config.example.yaml` → `WIKI_ROOT/config.yaml`, then set the appropriate variant flag (e.g. `book_mode: true` for book-companion, `change_detection: true` for competitive-intel).
3. Create the project rule `WIKI_ROOT/.cursor/rules/llm-wiki.mdc` (so the project has the schema always-on): content = the golden rules summary + `assets/variants/<variant-name>/schema-extension.md` (merge the extension types in).
4. Create the full folder structure if it doesn't exist: `raw/articles/`, `wiki/entities/`, `wiki/concepts/`, `wiki/sources/`, `wiki/syntheses/`, `outputs/`, `.discoveries/`
5. Copy `assets/variants/<variant-name>/sample-data/*` → `WIKI_ROOT/raw/articles/`
6. Automatically run `ingest` on the sample data just copied
7. Report the results and suggest the first queries to try

**Example output (book-companion):**
```
Setting up book-companion variant...
✓ Config copied → config.yaml
✓ Schema extensions merged → .cursor/rules/llm-wiki.mdc
✓ Folder structure created
✓ Sample data: 3 files → raw/articles/
✓ Ingest complete: 12 wiki pages created
  - 5 characters (Paul, Jessica, Duncan, Gurney, Stilgar)
  - 3 locations (Caladan, Arrakis, Giedi Prime)
  - 2 factions (Atreides, Harkonnen)
  - 2 concepts (The Spice, Bene Gesserit)

Wiki ready! Try:
  /llm-wiki query "Who is Paul Atreides?"
  /llm-wiki query "What is the relationship between House Atreides and Arrakis?"
  /llm-wiki book-summary
```

**Rules:**
- If `config.yaml` already exists → ask the user whether to overwrite, default is NO
- If the variant doesn't exist → list the available variants
- Always run ingest after copying sample data so the wiki has content right away

---

## Command: book-summary

**Purpose:** Create a structured summary of an entire book wiki — characters, timeline, themes, mysteries.

**Requirement:** The wiki must have `book_mode: true` in config.yaml

**Workflow:**
1. Read `config.yaml` → get the book title, `current_chapter`
2. Read `wiki/INDEX.md` → identify all pages
3. Read all of `wiki/entities/` (characters, locations, factions)
4. Read all of `wiki/concepts/` (themes, events, quotes)
5. Synthesize into a structured summary

**Output format:**
```markdown
# [Book Title] — Book Summary (through Chapter N)

## Cast of Characters
| Character | Role | Faction | Status |
|-----------|------|---------|--------|
| Paul Atreides | Protagonist | House Atreides | Alive |
| ... | | | |

## Timeline of Key Events
1. [Event 1] — Chapter N
2. [Event 2] — Chapter N
...

## Major Factions
- **House Atreides:** [short description, members, goals]
- **House Harkonnen:** [short description, members, goals]

## Key Locations
- **Arrakis:** [description, significance]
- **Caladan:** [description, significance]

## Major Themes
1. [Theme 1] — [short explanation]
2. [Theme 2] — [short explanation]

## Unresolved Mysteries / Open Questions
- [Question 1 still unanswered as of the current chapter]
- [Question 2]

## Notable Quotes
> "[Quote 1]" — [Character], Chapter N

> "[Quote 2]" — [Character], Chapter N
```

Save to: `outputs/book-summary-YYYY-MM-DD.md`

**Rules:**
- Only include information through `current_chapter` in the config (spoiler protection)
- Don't add information from outside knowledge — only from the wiki
- If the wiki is too small (< 5 pages) → suggest the user ingest more chapters

---

## Command: competitive-brief

**Purpose:** Create a 1-pager battlecard for a specific competitor.

**Syntax:** `/llm-wiki competitive-brief "<Competitor Name>"`

**Workflow:**
1. Find the competitor's entity page in `wiki/entities/`
2. Read all related pages (products, pricing, features)
3. Read `wiki/changes/` if present (recent changes detected)
4. Synthesize into the battlecard format

**Output format:**
```markdown
# Competitive Brief: [Competitor Name]
*Generated: YYYY-MM-DD | Sources: N wiki pages*

## One-Line Positioning
[Tagline or how they describe themselves]

## Pricing
| Tier | Price | Key Limits |
|------|-------|-----------|
| Free | $0 | [limits] |
| Pro | $X/mo | [limits] |
| Enterprise | Custom | [limits] |

## Top Features
- [Feature 1]: [short description]
- [Feature 2]: [short description]
- [Feature 3]: [short description]

## Recent Moves (last 30 days)
- [Date]: [Change/announcement]

## Known Weaknesses (from reviews & Reddit)
- [Weakness 1]
- [Weakness 2]

## Job Postings Signal
[What roles they're hiring for → a signal about their roadmap]

## How We Differ
[What sets us apart from them]
```

Save to: `outputs/battlecard-<competitor>-YYYY-MM-DD.md`

**Rules:**
- Only use information that IS IN THE WIKI — don't fabricate
- If the competitor isn't found in the wiki → suggest: `Drop competitor info into raw/ and run /llm-wiki ingest`
- If change detection data exists → highlight changes with `⚡ CHANGED`

---

## Command: interview-prep

**Purpose:** Compile a 1-pager interview prep for a specific company.

**Syntax:** `/llm-wiki interview-prep "<Company Name>"`

**Workflow:**
1. Find the company's entity page in `wiki/entities/`
2. Read all related pages (roles, culture, tech stack, news)
3. Read the `wiki/sources/` related to that company
4. Synthesize into the interview prep format

**Output format:**
```markdown
# Interview Prep: [Company Name]
*Generated: YYYY-MM-DD | Sources: N wiki pages*

## Company Overview
[3-4 sentences: business model, stage, size]

## Tech Stack
[What's known about their tech stack]

## Engineering Culture
- [Culture signal 1 — from reviews/blogs]
- [Culture signal 2]
- [Culture signal 3]

## Recent News (last 30 days)
- [Date]: [News item]

## The Role
[Summary of the JD collected, if any]

## Interview Process (from Glassdoor/Reddit)
1. [Round 1]: [format, duration, focus]
2. [Round 2]: [format]
...

## Known Interview Questions
- [Question 1 — commonly asked]
- [Question 2]

## Green Flags
- [Positive signal 1]
- [Positive signal 2]

## Red Flags / Watch Out For
- [Warning 1 — from reviews]

## Questions to Ask Them
- [Question 1 — meaningful, shows research]
- [Question 2]
- [Question 3]
```

Save to: `outputs/interview-prep-<company>-YYYY-MM-DD.md`

**Rules:**
- Only use information that IS IN THE WIKI
- If data is missing → note it clearly: "No data — consider adding [source type]"
- Questions to Ask must be specific, not generic — based on the information already researched

---

## Ingest: Spoiler Protection (book_mode)

When `book_mode: true` in config.yaml, apply the following additional logic in the ingest command:

**Additional workflow after the file-reading step:**
1. Read the raw file's frontmatter → look for the field `chapter: N`
2. Read `config.yaml → current_chapter`
3. If `chapter > current_chapter` → SKIP this file
4. Write to LOG.md: `[SKIP] raw/articles/[filename] — chapter N > current_chapter M (spoiler protection)`
5. Continue with the next file

**If there's no `chapter` field in the frontmatter** → ingest normally (treat it as safe)

**Updating current_chapter:** The user manually edits `config.yaml → current_chapter` when they reach a new chapter.
Add this suggestion to setup: "Update `current_chapter` in config.yaml as you read each chapter."

---

## Discover: Change Detection (competitive-intel)

When `change_detection: true` in config.yaml, apply the following additional logic in the discover command:

**Additional workflow when fetching a source already in the history:**
1. Read the new content from the website/feed
2. Read the corresponding wiki entity page (if any)
3. Compare the important fields: pricing, features, positioning
4. If a change is detected:
   a. Create a file `wiki/changes/YYYY-MM-DD-<entity-name>.md` with the diff
   b. Update the entity page, writing `⚡ CHANGED: [change description]` at the top
   c. Write to LOG.md with the tag `[CHANGE DETECTED]`
   d. Include it in the digest report

**Change file format:**
```markdown
---
type: change
entity: competitor-name
detected: YYYY-MM-DD
---

# Change Detected: [Competitor Name] — YYYY-MM-DD

## What Changed
[Specific change description]

## Old Value
[Old value]

## New Value
[New value]

## Significance
[Why this change matters]
```

---

## Error Handling

- If WebFetch/WebSearch fails → log the error in LOG.md, skip that source, continue
- If a raw file can't be read (binary, corrupted) → skip it, write to LOG
- If the wiki is too large for context → read INDEX.md first, only read the relevant pages
- If config.yaml is missing a field → use the default value in `references/schema.md`
