# LLM Wiki Variants — Top 5 Use Cases Analysis

> Purpose: A detailed evaluation of the 5 highest-potential use cases to decide build order.
> Date: 2026-04-14

---

## Scoring Framework

| Criteria | Description | Weight |
|----------|-------------|--------|
| **Market size** | How many people have this pain point | x3 |
| **Pain intensity** | How painful is it? Are they using a bad solution? | x3 |
| **Viral potential** | Easy to share, demo, create a wow moment? | x2 |
| **Build effort** | Less customization = higher score | x2 |
| **Community fit** | Will the GitHub/HN/Reddit audience share it? | x2 |
| **Monetization** | Can it turn into a SaaS later? | x1 |

**Maximum total score: 130**

---

## #1 — Job Search Intel Wiki

### Overview
Job seekers research dozens of companies, save JDs, take interview notes, and track follow-ups — today they use Google Sheets, Notion, or simply have no system at all. After each application, everything they learned about that company disappears.

### Target audience
- Junior to senior candidates on the job hunt (happens 3-7 times in a lifetime)
- Headhunters / recruiters tracking many companies
- Career switchers who need deep research into a new industry

### Market size
- ~70 million job seekers per year in the US alone
- Vietnam: millions of people per year (LinkedIn VN is growing fast)
- **Score: 9/10**

### Current Solutions & Drawbacks
| Solution | Drawbacks |
|----------|-----------|
| Google Sheets | No context, no synthesis |
| Notion job tracker | Manual, doesn't auto-discover company news |
| LinkedIn | Tracking only, no knowledge synthesis |
| Your brain | Forgotten after 2 weeks |

### Fit with llm-wiki

**What's needed:**
- Entity schema for `Company`, `Role`, `Interviewer`
- Feed config: track LinkedIn Jobs, Glassdoor, news about target companies
- New command: `/llm-wiki interview-prep "Company Name"` → synthesize everything known about a company into a 1-pager before the interview
- Pain-rank variant: `offer-rank` to compare multiple offers

**What's not needed:**
- Core ingest/query/lint/discover already work
- Only a suitable config.yaml template is required

**Config.yaml changes:**
```yaml
wiki:
  name: "Job Search Intel"
  schema_extensions:
    - company  # new entity type
    - role
    - interviewer

topics:
  - name: "Target Company Research"
    keywords: ["company culture", "engineering culture", "layoffs", "funding"]
  - name: "Role Research"
    keywords: ["software engineer salary", "product manager career"]

feeds:
  reddit:
    subreddits_pain_points:
      - sub: "r/cscareerquestions"
      - sub: "r/jobs"
  hackernews:
    keywords: ["hiring", "layoffs", "engineering culture"]
```

### Demo potential
- Users see it instantly: drop 5 JDs into raw/ → the wiki auto-generates a comparison table across companies
- Killer feature: before an interview, ask `/llm-wiki query "Tell me everything about Stripe"` → out comes a prep 1-pager
- Easy to screenshot, easy to share on LinkedIn and Reddit r/cscareerquestions

### Viral potential
- LinkedIn: very high — a post like "I built a personal wiki to track job search" will go viral
- Reddit r/cscareerquestions: active community, clear pain point
- **Score: 8/10**

### Build effort
- Config.yaml template: 1-2 hours
- `interview-prep` command: add to SKILL.md, ~1 hour
- Sample data: create 5 fake companies, 3 JDs → demo-ready
- **Score: 9/10** (few engine changes required)

### Monetization path
- SaaS: $9/month "AI job tracker that thinks for you"
- B2B: sell to career coaches, bootcamps

### Total Score
| Criteria | Score | x Weight | Total |
|----------|-------|----------|-------|
| Market size | 9 | x3 | 27 |
| Pain intensity | 8 | x3 | 24 |
| Viral potential | 8 | x2 | 16 |
| Build effort | 9 | x2 | 18 |
| Community fit | 8 | x2 | 16 |
| Monetization | 7 | x1 | 7 |
| **TOTAL** | | | **108/130** |

---

## #2 — Competitive Intelligence Wiki

### Overview
Every startup, product manager, and founder needs to track competitors — but it's usually done manually (Google Alerts, bookmarks, a Notion page nobody keeps updated). The wiki automatically discovers when a competitor ships a new feature, changes pricing, hires, or does layoffs.

### Target audience
- Startup founders & product managers (B2B/B2C)
- Marketing teams tracking competitor messaging
- VCs tracking portfolio companies + competitors
- Analysts

### Market size
- Every company with > 1 competitor needs this (= most companies)
- ~33 million SMBs in the US, millions of startups globally
- **Score: 9/10**

### Current Solutions & Drawbacks
| Solution | Drawbacks |
|----------|-----------|
| Crayon / Klue | $$$, enterprise only, not AI-native |
| Google Alerts | High noise, no synthesis |
| Manual Notion | Doesn't self-update, decays fast |
| ChatGPT search | Not persistent, no cross-referencing |

### Fit with llm-wiki

**What's needed:**
- Entity schema for `Competitor`, `Product`, `Pricing`, `Feature`
- Feed: track competitor websites (WebFetch diff), GitHub repos, job postings, ProductHunt, G2 reviews
- New command: `/llm-wiki competitive-brief "CompanyName"` → battlecard format
- Special lint feature: **change detection** — compare old vs. new state → alert on important changes

**Config.yaml changes:**
```yaml
wiki:
  name: "Competitive Intel"

topics:
  - name: "Competitor Tracking"
    competitors:
      - name: "Linear"
        website: "https://linear.app"
        github: "linear"
        track: ["pricing", "features", "jobs", "funding"]

feeds:
  github_orgs:
    - org: "competitor-org"
      watch: ["new_repos", "releases"]
  product_hunt:
    enabled: true
    keywords: ["project management", "productivity"]
```

### Demo potential
- Killer demo: drop 3 competitor URLs → the wiki auto-crawls → builds a features/pricing/positioning comparison table
- "My wiki noticed Linear changed their pricing before their blog post" → viral tweet
- Easy to demo with a short video

### Viral potential
- Twitter/X: the founder & PM community is very active and will share
- ProductHunt: could be submitted as a tool
- **Score: 9/10**

### Build effort
- Change detection logic: needs ~2-3 hours added to the discover command
- competitor-brief command: 1-2 hours
- Sample data: 3 fake competitors → demo
- **Score: 7/10** (change detection needs to be added)

### Monetization path
- SaaS tier: $29-49/month (B2B is willing to pay)
- Highest monetization potential of the 5
- Could pivot into a full product

### Total Score
| Criteria | Score | x Weight | Total |
|----------|-------|----------|-------|
| Market size | 9 | x3 | 27 |
| Pain intensity | 9 | x3 | 27 |
| Viral potential | 9 | x2 | 18 |
| Build effort | 7 | x2 | 14 |
| Community fit | 8 | x2 | 16 |
| Monetization | 10 | x1 | 10 |
| **TOTAL** | | | **112/130** |

---

## #3 — Academic Literature Review Wiki

### Overview
PhD students, researchers, and lifelong learners read hundreds of papers — they use Zotero to store citations, but have no way to synthesize, detect contradictions between studies, or ask "what has been firmly established about X?"

### Target audience
- PhD students (especially years 2-4, during the literature review)
- Independent researchers
- Knowledge workers who read a lot of reports (analysts, consultants)
- Curious people following a field

### Market size
- ~7 million PhD students globally
- Tens of millions of academics/researchers
- **Score: 7/10** (more niche than the two above)

### Current Solutions & Drawbacks
| Solution | Drawbacks |
|----------|-----------|
| Zotero | Citation management only, no synthesis |
| Notion/Obsidian | Fully manual |
| Elicit / Consensus | Search only, doesn't build a wiki |
| ChatGPT | Not persistent, hallucinates citations |

### Fit with llm-wiki

**What's needed:**
- PDF ingest support (read arxiv papers, PDFs)
- Entity schema for `Author`, `Study`, `Claim`, `Methodology`
- Special lint: **contradiction detection** between studies ("Study A claims X, Study B claims ¬X")
- Citation graph: visualize connections between papers
- Command: `/llm-wiki literature-map "topic"` → summarize the state of the field

**Config.yaml changes:**
```yaml
wiki:
  name: "Literature Review — [Topic]"
  schema_extensions:
    - study
    - claim
    - author

feeds:
  arxiv:
    enabled: true
    categories: ["cs.AI", "cs.LG"]
    keywords: ["your research topic"]
  semantic_scholar:
    enabled: true
```

### Demo potential
- "Drop 20 PDFs → wiki maps contradictions between studies" → impressive demo for academic Twitter
- Niche but passionate community
- **Score: 6/10** (fewer people relate)

### Viral potential
- Academic Twitter: could go viral within the niche
- HN: researchers on HN will upvote
- **Score: 6/10**

### Build effort
- PDF reading: need to test Claude's ability to read PDFs (already in the tools)
- literature-map command: 2-3 hours
- Contradiction detection: partly already in lint
- **Score: 7/10**

### Monetization path
- Hard to monetize directly (academics are poor + cheap)
- But it's a gateway into enterprise research tools

### Total Score
| Criteria | Score | x Weight | Total |
|----------|-------|----------|-------|
| Market size | 7 | x3 | 21 |
| Pain intensity | 9 | x3 | 27 |
| Viral potential | 6 | x2 | 12 |
| Build effort | 7 | x2 | 14 |
| Community fit | 7 | x2 | 14 |
| Monetization | 4 | x1 | 4 |
| **TOTAL** | | | **92/130** |

---

## #4 — Chronic Condition Management Wiki

### Overview
People with chronic conditions (diabetes, hypertension, lupus, IBS, ADHD, etc.) have to manage information from many sources themselves: test results, doctor's notes, medical articles, symptom journals. Right now it's all scattered. The wiki helps synthesize it, detect patterns, and have full context for appointments.

### Target audience
- ~133 million Americans with at least 1 chronic condition
- Caregivers looking after family members (aging parents, children with rare diseases)
- Health-conscious people who want to track wellness data

### Market size
- 40%+ of the population in developed countries
- **Score: 10/10**

### Current Solutions & Drawbacks
| Solution | Drawbacks |
|----------|-----------|
| Apple Health / Samsung Health | Metrics only, no synthesis with the medical literature |
| MyChart / hospital apps | Siloed, doesn't integrate with research |
| Notion health tracker | Manual, doesn't discover new guidelines |
| Memory | Forgotten, no patterns |

### Fit with llm-wiki

**What's needed:**
- Entity schema for `Symptom`, `Medication`, `Lab Result`, `Doctor`
- Ingest support: PDF lab results, medical records
- Strict **privacy mode**: no discovery from the internet (ingest local files only)
- Special lint: **timeline analysis** — "did symptom X get worse after starting medication Y?"
- Command: `/llm-wiki health-brief` → summarize a 1-pager for the next appointment

**IMPORTANT — Privacy concerns:**
- Health data is the most sensitive of all
- Local-only: no cloud uploads, no external API calls
- Must be clear in the README: "Runs 100% locally via Claude Code"

**Config.yaml changes:**
```yaml
wiki:
  name: "Personal Health Wiki"
  privacy_mode: strict  # no web discovery, local only

discovery:
  strategies:
    - gap_fill  # only search for medical info when explicitly asked
  medical_disclaimer: true
```

### Demo potential
- Hard to demo publicly (privacy concern)
- Anonymized demo: fake patient data → show pattern detection
- The caregiver use case is easier to relate to: "I built this to track my dad's diabetes"
- **Score: 5/10** (hard to demo, sensitive topic)

### Viral potential
- Health communities: strong but private (Facebook groups, not public)
- Reddit r/ChronicIllness, r/diabetes: active but not viral in the tech sense
- **Score: 5/10**

### Build effort
- Privacy mode: add a config flag, disable web discovery
- health-brief command: 2 hours
- Medical disclaimer UI: 1 hour
- **Score: 8/10** (mostly config + 1 new command)

### Monetization path
- Highest willingness to pay (health = priority)
- $15-25/month subscriptions are viable
- But regulatory risk (FDA, HIPAA if built as a SaaS)

### Total Score
| Criteria | Score | x Weight | Total |
|----------|-------|----------|-------|
| Market size | 10 | x3 | 30 |
| Pain intensity | 9 | x3 | 27 |
| Viral potential | 5 | x2 | 10 |
| Build effort | 8 | x2 | 16 |
| Community fit | 5 | x2 | 10 |
| Monetization | 7 | x1 | 7 |
| **TOTAL** | | | **100/130** |

---

## #5 — Book Companion Wiki

### Overview
Readers of long books — complex novels (Dune, ASOIAF, Mistborn), deep non-fiction, or multi-volume series — lose track of characters, timelines, foreshadowing, and themes. The wiki auto-builds like a personal fan wiki as you read chapter by chapter.

### Target audience
- Serious readers (the average book reader reads 12-15 books/year)
- Book club members (need a shared discussion context)
- Non-fiction learners who want to retain knowledge after reading
- Students reading academic texts

### Market size
- ~40 million avid readers in the US
- The online book community is huge (BookTok, Goodreads, r/books)
- **Score: 8/10**

### Current Solutions & Drawbacks
| Solution | Drawbacks |
|----------|-----------|
| Fandom.com wikis | Only exist for bestsellers, not personalized |
| Notion book notes | Manual, no relationships |
| Kindle highlights | Passive, no synthesis |
| Memory | 80% forgotten after a week |

### Fit with llm-wiki

**What's needed:**
- Entity schema for `Character`, `Location`, `Event`, `Theme`, `Quote`
- Special ingest workflow: drop text per chapter → the wiki updates incrementally (no need to finish the book before ingesting)
- Spoiler protection: mark chapters already read, don't reveal info from unread chapters
- Command: `/llm-wiki book-summary` → a structured summary of everything
- Timeline visualization: export as an Obsidian canvas

**Config.yaml changes:**
```yaml
wiki:
  name: "Dune — Reading Companion"
  book_mode: true
  current_chapter: 24  # spoiler protection

topics:
  - name: "Characters"
    auto_extract: true
  - name: "Factions & Politics"
    auto_extract: true
  - name: "Themes"
    auto_extract: true
```

### Demo potential
- **Highest viral potential** of the 5
- Demo: "I'm reading Game of Thrones and the AI auto-builds a character wiki for me" → impressive screenshot
- Short 60s demo video: drop chapter text → watch the wiki build in real time
- BookTok / Bookstagram: high visual content potential
- **Score: 10/10**

### Viral potential
- The book community = content creator heaven (BookTok 100B+ views)
- r/Fantasy, r/books, r/scifi: millions of subscribers
- Could share pre-built wikis for famous books → community contribution
- **Score: 10/10**

### Build effort
- Spoiler protection logic: needs ~2 hours added
- book-summary command: 1-2 hours
- Chapter-by-chapter ingest workflow: mostly README/docs
- **Score: 8/10**

### Monetization path
- Hard to monetize directly (readers don't pay much)
- But viral → funnels users back to the main llm-wiki
- Book club tier: shared wiki for a group

### Total Score
| Criteria | Score | x Weight | Total |
|----------|-------|----------|-------|
| Market size | 8 | x3 | 24 |
| Pain intensity | 7 | x3 | 21 |
| Viral potential | 10 | x2 | 20 |
| Build effort | 8 | x2 | 16 |
| Community fit | 10 | x2 | 20 |
| Monetization | 3 | x1 | 3 |
| **TOTAL** | | | **104/130** |

---

## Summary Table & Priority Order

| Rank | Variant | Score | Priority Rationale |
|------|---------|-------|--------------------|
| 🥇 #1 | **Competitive Intelligence** | 112/130 | Highest pain intensity + monetization, strong community fit |
| 🥈 #2 | **Job Search Intel** | 108/130 | Large market, easy to build, viral on LinkedIn/Reddit |
| 🥉 #3 | **Book Companion Wiki** | 104/130 | Highest viral potential → growth flywheel |
| 4 | Chronic Condition | 100/130 | Enormous market but hard to demo & make viral |
| 5 | Academic Literature | 92/130 | Niche, hard to monetize, but technically impressive |

---

## Recommended Strategy

### Phase 1 — Viral First (weeks 1-2)
Build the **Book Companion Wiki** first — because it has the highest viral potential, is easy to demo, and easy to share.
Goal: 500 GitHub stars, shared on r/Fantasy and BookTok.
→ Create brand awareness for the entire llm-wiki ecosystem.

### Phase 2 — Monetization (weeks 3-4)
Build the **Competitive Intelligence Wiki** — clear pain point, B2B willing to pay.
Goal: the first 10 paying users.
→ Validate product-market fit.

### Phase 3 — Breadth (month 2)
Build **Job Search Intel** — mass market, LinkedIn virality.
→ Expand the user base.

### Phase 4 — Long-term
- Academic (prestige, attracts smart users)
- Health (regulatory research needed first)

---

*This file was auto-generated from the brainstorming session on 2026-04-14*
