# LLM Wiki — Cursor Skill

**A personal knowledge base that builds and maintains itself, packaged as a Cursor skill.**

Drop articles, notes, PDFs, or Reddit threads into a folder. Your AI reads everything, builds a structured wiki with cross-references, detects contradictions between sources, and keeps it up to date — automatically. You just read and ask questions.

This repo ships the `/llm-wiki` skill. The skill is **self-contained**: the schema, variant templates, and base config are all bundled inside the skill folder, so once installed it works in any project.

> Inspired by [Andrej Karpathy's LLM Wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f). Extended with auto-discovery, Reddit scanning, GitHub tracking, and ready-made variants for common use cases.

---

## Install

### Globally (recommended — works in every repo)

```bash
git clone https://github.com/zuivu/llm-wiki.git
cd llm-wiki
./scripts/install-global-skill.sh        # copies .cursor/skills/llm-wiki → ~/.cursor/skills/llm-wiki
# or manually:
cp -r .cursor/skills/llm-wiki ~/.cursor/skills/llm-wiki
```

Restart Cursor. Now `/llm-wiki` is available in **any** project.

### Per-project

Copy the skill folder into a single repo instead:

```bash
cp -r .cursor/skills/llm-wiki <your-repo>/.cursor/skills/llm-wiki
```

> Cursor loads skills from `~/.cursor/skills/` (global) and `<repo>/.cursor/skills/` (project). A global copy and a project copy can coexist; the global one applies everywhere.

---

## Quick Start

In any folder, open Cursor Agent chat and bootstrap a wiki:

```
/llm-wiki setup book-companion      # 📚 Reading companion
/llm-wiki setup competitive-intel   # 🎯 Track competitors
/llm-wiki setup job-search          # 💼 Job search research
/llm-wiki init "AI Agents"          # 🧩 Or start a blank topic-based wiki
```

`setup`/`init` scaffolds the project for you: it writes `config.yaml`, creates the `raw/` + `wiki/` structure, generates a project rule at `.cursor/rules/llm-wiki.mdc` (the golden rules + the variant's schema, loaded always-on for that project), and — for variants — drops in sample data so the wiki has content immediately. The variant templates travel with the skill, so this works in any repo.

Then drive it:

```
/llm-wiki run                       # Full cycle: discover → ingest → lint
/llm-wiki ingest                    # Process new files you dropped into raw/
/llm-wiki query "What is X?"        # Ask questions against the wiki
/llm-wiki discover                  # Auto-find new sources from the web
/llm-wiki lint                      # Health check: contradictions, orphans, gaps
/llm-wiki status                    # Overview of wiki state
```

> Cursor has no background loop — re-run `/llm-wiki run` whenever you want fresh intel. Runs with no new sources skip fast and cost little.

---

## What's in the skill

```
.cursor/skills/llm-wiki/
├── SKILL.md                       ← /llm-wiki entrypoint + per-command workflows
├── references/
│   └── schema.md                  ← Full schema, page formats, golden rules
└── assets/
    ├── config.example.yaml        ← Base config template (copied on setup/init)
    └── variants/                  ← Ready-made use-case templates
        ├── book-companion/        ← 📚 schema extension + sample data
        ├── competitive-intel/     ← 🎯 schema extension + sample data
        └── job-search/            ← 💼 schema extension + sample data
```

It follows the open [Agent Skills](https://cursor.com/docs/context/skills) standard, so other tools that read `SKILL.md` can use it too.

---

## How It Works

**Main flow:** `discover` → `raw/` → `ingest` → `wiki/` → `query` → `outputs/`

**Self-improvement loop:** `lint` finds gaps → `discover` finds sources → `ingest` fills them → the wiki grows richer over time.

- **`discover`** — Searches the web for new sources based on your topics in `config.yaml`. Can scan Reddit for pain points, track GitHub trending repos, follow RSS feeds, and snowball from references in existing sources.
- **`ingest`** — Reads each new file in `raw/`. Extracts entities, concepts, and key claims; creates wiki pages; adds cross-references; flags contradictions. One source typically creates 5–15 wiki pages.
- **`query`** — Reads `wiki/INDEX.md`, finds relevant pages, synthesizes an answer with citations. Valuable answers are saved as synthesis pages.
- **`lint`** — Scans for contradictions, orphan pages, broken links, stale claims, and knowledge gaps; updates `.discoveries/gaps.json` so `discover` knows what to find next.

The wiki is just folders of markdown — `raw/` (your immutable sources), `wiki/` (LLM-maintained), and `outputs/` (reports). View it in Obsidian, any markdown editor, or read the files directly.

---

## Variants

The skill bundles three ready-made templates. Each adds use-case-specific page types and ships with sample data so you can see it work immediately.

| | Variant | Use case | Key command |
|---|---------|----------|-------------|
| 📚 | book-companion | Build a companion wiki as you read — characters, timeline, factions, lore auto-extracted (with spoiler protection) | `book-summary` |
| 🎯 | competitive-intel | Track competitors, detect pricing/feature changes, generate battlecards | `competitive-brief "Linear"` |
| 💼 | job-search | Research target companies, prep interview 1-pagers | `interview-prep "Stripe"` |

---

## Commands Reference

| Command | Description |
|---------|-------------|
| `setup <variant>` | Initialize a wiki from a variant template (book-companion, competitive-intel, job-search) |
| `init "Topic"` | Create a new topic-based wiki or add a topic to an existing one |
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

Invoke any of these by typing `/llm-wiki <command>` in Cursor Agent chat (e.g. `/llm-wiki query "..."`).

---

## Configuration

`setup`/`init` copies the bundled `assets/config.example.yaml` into your project as `config.yaml`. Key sections:

```yaml
wiki:
  name: "My Wiki"
  language: "en"   # Any language — wiki content is written in this language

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
```

Wiki content is written in `wiki.language` (default English); file names and frontmatter always stay in English. See `.cursor/skills/llm-wiki/assets/config.example.yaml` for the full reference.

---

## Credits

- Original pattern: [Andrej Karpathy — LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)
- Built for: [Cursor](https://cursor.com) — packaged as an Agent Skill

## License

MIT — use it, fork it, build variants, share back.
