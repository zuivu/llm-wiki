# LLM Wiki

**A personal knowledge base that builds and maintains itself.**

Drop articles, notes, PDFs, or Reddit threads into a folder. Your AI reads everything, builds a structured wiki with cross-references, detects contradictions between sources, and keeps it all up to date — automatically.

You just read and ask questions.

> Inspired by [Andrej Karpathy's LLM Wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f). Extended with auto-discovery, Reddit scanning, GitHub tracking, and ready-made variants for common use cases.

---

## Why not just use RAG?

| | Traditional RAG | LLM Wiki |
|---|---|---|
| Knowledge | Re-retrieved fresh every query | Compiled once, maintained continuously |
| Cross-references | None | Built and maintained automatically |
| Contradictions | Not detected | Flagged immediately on ingest |
| Compounding | Flat | Grows richer over time |
| Infrastructure | Vector DB + embeddings | Just folders + markdown |

---

## Quick Start

### Option A — Start with a ready-made variant (recommended)

Don't configure from scratch. Pick a variant that matches your use case — config, schema, and demo data are pre-tuned:

```bash
git clone https://github.com/mduongvandinh/llm-wiki.git my-wiki
```

Open the folder in **Cursor** — the `/llm-wiki` skill is auto-discovered (no install). Then in Agent chat:

```
/llm-wiki setup book-companion      # 📚 Reading companion
/llm-wiki setup competitive-intel   # 🎯 Track competitors
/llm-wiki setup job-search          # 💼 Job search research
```

### Option B — Start from scratch

```bash
git clone https://github.com/mduongvandinh/llm-wiki.git my-wiki
cd my-wiki

cp config.example.yaml config.yaml
# Edit config.yaml: set your topics, keywords, feeds
```

Then drop content into `raw/articles/` and run your first cycle.

---

## Variants

Pre-configured templates for specific use cases. One command setup, includes demo data.

| | Variant | Use Case | Key Command |
|---|---------|----------|-------------|
| 📚 | [book-companion](variants/book-companion/README.md) | Build a companion wiki as you read — characters, timeline, factions, lore auto-extracted | `book-summary` · [demo](demo/book-companion/) |
| 🎯 | [competitive-intel](variants/competitive-intel/README.md) | Track competitors, detect pricing/feature changes, generate battlecards | `competitive-brief "Linear"` |
| 💼 | [job-search](variants/job-search/README.md) | Research target companies, prep interview 1-pagers | `interview-prep "Stripe"` |

→ [See all variants →](variants/README.md)

---

## Using with Cursor

LLM Wiki ships as a **Cursor skill**. The wiki is just folders and markdown; Cursor reads the schema and rules, then operates on files.

- **Skill** — `.cursor/skills/llm-wiki/SKILL.md` exposes `/llm-wiki`. Cursor auto-discovers it when you open the repo (no install). It follows the open [Agent Skills](https://cursor.com/docs/context/skills) standard.
- **Rule** — `.cursor/rules/llm-wiki.mdc` holds the schema & golden rules and is loaded automatically (`alwaysApply: true`) in every Agent chat.

**Open the repo in Cursor, then in Agent chat:**
```
/llm-wiki setup book-companion     # Set up a variant
/llm-wiki run                       # Full cycle: discover → ingest → lint
/llm-wiki ingest                    # Process new files in raw/
/llm-wiki query "What is X?"        # Ask questions against the wiki
/llm-wiki discover                  # Auto-find new sources from the web
/llm-wiki lint                      # Health check: contradictions, orphans, gaps
/llm-wiki status                    # Overview of wiki state
/llm-wiki digest                    # Daily brief: new sources, insights, changes
/llm-wiki book-summary              # Structured book summary (book-companion variant)
/llm-wiki competitive-brief "Name"  # Battlecard for a competitor
/llm-wiki interview-prep "Company"  # Interview prep 1-pager
```

> Cursor has no background loop — re-run `/llm-wiki run` manually whenever you want fresh intel. If a run finds no new sources it skips fast and costs little.

### Install globally (all repos)

The skill is **self-contained** — the schema (`references/schema.md`) and all variant templates (`assets/variants/`) are bundled inside the skill folder. Copy it to your user-level skills directory and `/llm-wiki` works in **every** project, not just this repo:

```bash
./scripts/install-global-skill.sh        # copies .cursor/skills/llm-wiki → ~/.cursor/skills/llm-wiki
# or manually:
cp -r .cursor/skills/llm-wiki ~/.cursor/skills/llm-wiki
```

Restart Cursor. Now in any repo you can `cd` into a folder and run `/llm-wiki setup book-companion` (or `init`) to bootstrap a wiki there — the variant templates travel with the skill.

> Cursor loads skills from `~/.cursor/skills/` (global) and `<repo>/.cursor/skills/` (project). The project copy in this repo and a global copy can coexist; the global one applies everywhere.

---

## Keeping the Wiki Fresh

Cursor runs the skill on demand — there's no background scheduler. To keep the wiki current, just re-run `/llm-wiki run` in Agent chat whenever you've added sources or want fresh discovery:

```
/llm-wiki run        # discover → ingest → lint
/llm-wiki ingest     # if you only dropped files into raw/ yourself
```

A good habit: run it at the start of a session, or after clipping a batch of articles. Runs with no new sources skip fast and cost little.

---

## How It Works

```
┌─────────────────────────────────────────────────┐
│              YOU  (read & ask)                   │
├──────────────┬──────────────┬────────────────────┤
│   wiki/      │   outputs/   │   wiki-viewer.html │
│  (Obsidian)  │  (reports)   │   (browser view)   │
├──────────────┴──────────────┴────────────────────┤
│              LLM  (writes & maintains)            │
├──────────┬──────────┬──────────┬─────────────────┤
│ discover │  ingest  │  query   │      lint        │
│ (find)   │ (process)│ (answer) │  (health check)  │
├──────────┴──────────┴──────────┴─────────────────┤
│   raw/        │  config.yaml   │ .cursor/ skill   │
│  (sources)    │  (settings)    │  + schema rule   │
└───────────────┴────────────────┴──────────────────┘
```

**Main flow:** `discover` → `raw/` → `ingest` → `wiki/` → `query` → `outputs/`

**Self-improvement loop:** `lint` finds gaps → `discover` finds sources → `ingest` fills them → wiki grows richer

### Core Workflows

**`discover`** — Searches the web for new sources based on your topics in `config.yaml`. Can scan Reddit for pain points, track GitHub trending repos, follow RSS feeds, and snowball from references found in existing sources.

**`ingest`** — Reads each new file in `raw/`. Extracts entities, concepts, and key claims. Creates wiki pages. Adds cross-references. Flags contradictions with existing content. One source typically creates 5–15 wiki pages.

**`query`** — Reads `wiki/INDEX.md`, finds relevant pages, synthesizes an answer with citations. Valuable answers are automatically saved as synthesis pages.

**`lint`** — Scans the entire wiki for: contradictions, orphan pages, broken links, stale claims, and knowledge gaps. Updates `.discoveries/gaps.json` so `discover` knows what to find next.

---

## Adding Sources

### Drop a file manually

Create a markdown file in `raw/articles/` with frontmatter, then run `ingest`:

```markdown
---
title: "Article Title"
url: "https://example.com/article"
author: "Author Name"
discovered: 2026-04-14
topic: "your topic"
---

Article content here...
```

For **book notes** (book-companion variant), add `chapter: N`:
```markdown
---
title: "Dune Chapter 5 Notes"
chapter: 5
book: "Dune"
---
```

For **competitor data** (competitive-intel variant), add `competitor: "Name"`:
```markdown
---
title: "Linear — Pricing Page"
competitor: "Linear"
---
```

### Obsidian Web Clipper

1. Install [Obsidian Web Clipper](https://obsidian.md/clipper) browser extension
2. See an interesting article → click clip → save to `raw/articles/`
3. Run ingest

### Auto-discovery

Configure `config.yaml` with topics, Reddit subreddits, GitHub orgs, and RSS feeds — the `discover` command handles the rest.

---

## Viewing Your Wiki

**Obsidian** (recommended): `File → Open vault → select your wiki folder` → Graph View shows connections

**Browser**: Open `wiki-viewer.html` — mobile-first dark theme dashboard with graph view

**Any markdown editor**: All wiki pages are plain `.md` files

---

## Folder Structure

```
my-wiki/
├── .cursor/
│   ├── skills/llm-wiki/SKILL.md  ← The /llm-wiki skill (workflows)
│   └── rules/llm-wiki.mdc        ← Schema + golden rules (always-on)
├── config.yaml                  ← Your topics, feeds, schedule
├── config.example.yaml          ← Template to start from
├── wiki-viewer.html             ← Browser-based wiki viewer
│
├── variants/                    ← Ready-made use case templates
│   ├── book-companion/          ← 📚 Reading companion
│   ├── competitive-intel/       ← 🎯 Competitor tracking
│   └── job-search/              ← 💼 Job search research
│
├── raw/                         ← YOUR SOURCES (LLM never modifies these)
│   ├── articles/                ← Web articles, blog posts, papers
│   ├── reddit/                  ← Reddit threads, pain points
│   ├── notes/                   ← Personal notes
│   └── media/                   ← Screenshots, diagrams
│
├── wiki/                        ← LLM-maintained wiki (don't edit manually)
│   ├── INDEX.md                 ← Master catalog of all wiki pages
│   ← LOG.md                     ← Activity log
│   ├── entities/                ← People, orgs, tools, projects
│   ├── concepts/                ← Ideas, patterns, methodologies
│   ├── sources/                 ← Summary of each raw source
│   └── syntheses/               ← Analysis, comparisons, rankings
│
├── outputs/                     ← Query results, reports, battlecards, briefs
└── .discoveries/                ← Auto-discovery metadata
    ├── feeds.json               ← Sources being tracked
    ├── gaps.json                ← Knowledge gaps to fill
    └── history.json             ← Processed sources (dedup)
```

---

## Configuration

All behavior is controlled by `config.yaml`. Copy `config.example.yaml` to get started.

Key sections:

```yaml
wiki:
  name: "My Wiki"
  language: "en"   # Any language — wiki content will be in this language

topics:
  - name: "Topic Name"
    keywords: ["keyword1", "keyword2"]
    priority: high

feeds:
  reddit:
    enabled: true
    subreddits_pain_points:
      - sub: "r/SaaS"
  hackernews:
    enabled: true
    min_score: 50
  github_trending:
    enabled: true
    languages: ["python", "typescript"]

schedule:
  run:
    suggested_cadence: "1h"   # Reminder only — re-run /llm-wiki run manually
```

→ See `config.example.yaml` for the full reference with all options.

---

## Commands Reference

| Command | Description |
|---------|-------------|
| `setup <variant>` | Initialize wiki from a variant template (book-companion, competitive-intel, job-search) |
| `init "Topic"` | Add a new topic to an existing wiki |
| `ingest` | Process all new files in `raw/` |
| `query "..."` | Answer a question using the wiki; saves valuable answers |
| `discover` | Auto-find new sources from the web based on topics |
| `run` | Full cycle: discover → ingest → lint |
| `lint` | Health check: contradictions, orphans, gaps, stale content |
| `status` | Show wiki stats and health overview |
| `digest` | Daily brief: new sources, top insights, detected changes |
| `pain-rank` | Rank pain points by business opportunity (Reddit data) |
| `book-summary` | Structured book summary: cast, timeline, themes, mysteries |
| `competitive-brief "Name"` | Battlecard 1-pager for a specific competitor |
| `interview-prep "Company"` | Interview prep 1-pager for a target company |

In Cursor, invoke any of these by typing `/llm-wiki <command>` in Agent chat (e.g. `/llm-wiki query "..."`). The schema rule loads automatically, so you can also just describe what you want in plain language.

---

## FAQ

**What AI model do I need?**
Use Cursor with any capable model that has tool use (web search, file read/write). Larger frontier models give the best ingest/synthesis quality.

**How much does it cost to run?**
A typical `/llm-wiki run` cycle (discover + ingest 5 sources + lint) costs $0.10–0.40 depending on wiki size and source length. Since you re-run manually, you only pay for the runs you trigger.

**My wiki is getting large. How do I query it efficiently?**
The skill reads `wiki/INDEX.md` first to find relevant pages, then reads only those. Even large wikis (500+ pages) query efficiently because you never load everything at once.

**Can I use this for a team?**
Yes — put the wiki folder in a shared Git repo. Each team member runs ingest on their own sources; the wiki is a shared output. Conflicts are resolved by `lint`.

**Does it hallucinate?**
The query and ingest commands only use information from your `raw/` sources. They cannot add claims not supported by your sources. If something is uncertain, the wiki page will say so.

**Can I write in a language other than English?**
Yes. Set `wiki.language` in `config.yaml`. The AI will write all wiki content in that language while keeping file names and frontmatter in English. (The bundled skill and rule are written in Vietnamese, matching the default.)

---

## Credits

- Original pattern: [Andrej Karpathy — LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)
- Inspiration: [Nick Spisak — How to Build Your Second Brain](https://x.com/NickSpisak_/status/2040448463540830705)
- Built for: [Cursor](https://cursor.com) — packaged as a Cursor skill + rule
- Wiki viewer: [Obsidian](https://obsidian.md/)

## License

MIT — use it, fork it, build variants, share back.
