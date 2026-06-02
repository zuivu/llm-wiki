# FAQ — Frequently Asked Questions

## 1. As the wiki grows large, how does querying work?

**Currently the system uses neither a graph database nor vector search.** Here's how it works:

```
Query comes in → read INDEX.md (the catalog) → find relevant pages → read those pages → follow [[wiki-links]] if more context is needed
```

By scale:

| Wiki scale | Query approach | Enough? |
|---|---|---|
| < 100 pages | Read INDEX.md → find relevant pages | More than enough |
| 100-500 pages | INDEX.md + grep by keywords | Still fine |
| 500+ pages | Need a search engine (qmd, ripgrep, or embeddings) | Time to upgrade |

There's no "central vault" or "layers." For each query, the LLM reads INDEX.md like a book's table of contents → picks the 3-10 most relevant pages → reads them in depth → follows cross-links if needed.

Obsidian's Graph View is just a **visualization** — it shows all the nodes, but when you click a single node, it highlights the local graph (1-2 hops). That's a UI feature, not how the LLM queries.

When the wiki gets too large, Karpathy suggests using [qmd](https://github.com/tobi/qmd) — a local search engine for markdown files, with hybrid BM25 + vector search. The LLM calls qmd via the CLI instead of reading INDEX.md.

---

## 2. As the schema changes over time, how does versioning work?

**The schema (`.cursor/rules/llm-wiki.mdc`) is a living file** — you and the LLM develop it together. As Karpathy puts it: "You and the LLM co-evolve this over time as you figure out what works for your domain."

How to handle it:

**a) Small schema changes** (adding a field, tweaking a rule)

Old wiki pages still work. The lint step will flag pages that don't match the new format → update them gradually.

**b) Large schema changes** (restructuring the directory layout, changing categories)

Run `/llm-wiki run` with the new schema — the LLM will recompile the wiki, move pages around, and update cross-links. This is exactly why config.yaml has `recompile: weekly`.

**c) Versioning in practice**

The wiki is just a folder of markdown files. Use **git** for version control:

```bash
cd llm-wiki
git init
git add wiki/ .cursor/ config.yaml
git commit -m "wiki snapshot v1"
```

Want to roll back to an old schema? A `git checkout` does it. Karpathy also notes: "The wiki is just a git repo of markdown files. You get version history, branching, and collaboration for free."

**d) Raw sources are always immutable**

No matter how the schema changes, `raw/` is never modified. Worst case: delete the entire `wiki/`, edit `.cursor/rules/llm-wiki.mdc`, run `/llm-wiki run` → the LLM rebuilds the wiki from scratch under the new schema. No data is lost.

---

## 3. Want to use it for internal documentation (Confluence) without wandering around the internet?

There are 3 ways:

### Option 1: Drop the documents into `raw/` (the simplest)

Export Confluence pages as markdown or copy-paste the content:

```
raw/
  notes/
    confluence-feature-abc.md
    confluence-feature-xyz.md
```

Then run `/llm-wiki ingest`. The LLM synthesizes only from the content you provide.

When querying, be explicit:

```
/llm-wiki query "Explain feature ABC — based only on internal documentation"
```

The wiki rule already covers this: "Answer BASED ON THE WIKI, do not use outside knowledge."

### Option 2: Turn off discovery (full control)

Edit `config.yaml`:

```yaml
# Disable all auto-discovery
discovery:
  strategies: []    # Don't search for sources automatically
```

Now the system only processes the files you put into `raw/` — it never reaches out to the internet.

Workflow:

```
Export Confluence → drop into raw/notes/ → /llm-wiki ingest → /llm-wiki query "..."
```

### Option 3: Connect Confluence via MCP (advanced)

If you use Atlassian Cloud, you can connect a Confluence MCP server — the LLM reads directly without manual exporting:

```
Confluence → MCP Server → Claude Code → LLM Wiki ingest
```

This approach is more involved and requires configuring an MCP connector.

**In short:** The simplest path is to export the docs → drop them into `raw/notes/` → `ingest`. Turn off `discovery.strategies` in the config if you don't want the LLM searching the internet.

---

## 4. Does running automatically cost a lot in tokens?

Each `/llm-wiki run` cycle (discover + ingest + lint) costs roughly **30K-80K tokens** depending on the number of new sources.

| Frequency | Times/day | Estimated tokens/day |
|---|---|---|
| Every 30 minutes | 48 | 1.5M-4M tokens |
| Every 1 hour | 24 | 720K-2M tokens |
| Every 2 hours | 12 | 360K-1M tokens |

Cursor has no background loop — you re-run `/llm-wiki run` manually when you want an update. You only spend tokens on the runs you actually trigger.

If you run it and there are no new sources → the system skips quickly and uses very few tokens.

---

## 5. Can it be used for a team / multiple people?

Right now it's designed for a **single user**. To use it with a team:

- Put the wiki in a **shared git repo** — everyone pulls/pushes
- Each person has their own `config.yaml` with different topics
- Use **git branches** for each research direction
- Obsidian supports sync via Git or Obsidian Sync

Karpathy also mentions the team use case: "An internal wiki maintained by LLMs, fed by Slack threads, meeting transcripts, project documents. Possibly with humans in the loop reviewing updates."

---

## 6. Can I use a model other than Cursor?

This version is packaged for **Cursor** (the `.cursor/skills/llm-wiki/` skill + the `.cursor/rules/llm-wiki.mdc` rule). But the LLM Wiki pattern is model-agnostic — the wiki is just a folder of markdown.

Want to use a different agent/tool? The Cursor skill follows the open **Agent Skills** standard (the same `SKILL.md` format), so many tools can read it directly. For tools that don't support skills, just feed the contents of `.cursor/rules/llm-wiki.mdc` (the schema) + `.cursor/skills/llm-wiki/SKILL.md` (the workflows) into that agent's context.

Karpathy says: "This is an idea file, designed to be copy pasted to your own LLM Agent."

---

## 7. Does the wiki hallucinate (make up information)?

The risk exists, but it's mitigated by:

1. **Hard rules**: "Don't make things up — only write what's in the raw sources"
2. **Mandatory citations**: every claim must link back to a raw source
3. **Immutable raw sources**: you can always verify against them
4. **Periodic linting**: catches claims with no source and contradictions
5. **Error-compounding warning**: when outputs are re-written, errors can accumulate → lint is the preventive mechanism

It's not 100% perfect, but it's far better than chat history vanishing into thin air.
