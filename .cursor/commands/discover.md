# Discover

Automatically find new sources from the internet. Follow `AGENTS.md`.

## Procedure

1. Read `config.yaml` → topics, feeds, discovery settings.
2. Read `.discoveries/gaps.json` → knowledge gaps to fill.
3. Read `.discoveries/history.json` → avoid re-processing.
4. Run the strategies enabled in config:
   - **reddit_scan**: search `site:reddit.com` for subreddits + keywords → pain points, use cases. Save to `raw/reddit/YYYY-MM-DD-slug.md`.
   - **github_trending**: trending repos by language/topic filter.
   - **github_watch**: watched repos/orgs/people → new releases/repos.
   - **web_search**: search each topic's keywords.
   - **feed_poll**: RSS feeds, Hacker News.
   - **gap_fill**: search for gaps from lint.
   - **snowball**: follow references inside existing wiki pages.
5. For each source found: dedup check (URL, title) → fetch → save to `raw/articles/YYYY-MM-DD-slug.md` with frontmatter:
   ```yaml
   ---
   title: "Title"
   url: "https://..."
   discovered: YYYY-MM-DD
   topic: "topic name"
   ---
   ```
6. Update `.discoveries/history.json`, append to `wiki/LOG.md`.
7. Automatically trigger `/ingest` on new sources.

## Rules

- Max sources per cycle: `config.yaml → schedule.discover.max_sources`.
- Priority: gaps > reddit pain points > trending > feeds.
- Quality only — skip ads, shallow listicles, duplicates.
- Never re-fetch URLs already in history.json.
- Save reddit posts to `raw/reddit/` (separate from `raw/articles/`).
