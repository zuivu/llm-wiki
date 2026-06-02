# Book Companion Wiki — Schema Extensions

> Extends the base schema in `.cursor/rules/llm-wiki.mdc` with book-specific entity types.
> Merged automatically by: /llm-wiki setup book-companion

## Additional Entity Types

### character (wiki/entities/)

```markdown
---
type: entity
category: character
book: "Book Title"
first_appearance: chapter N
status: alive | dead | unknown
faction: faction-name
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [chapter-notes-files]
---

# Character Name

Short 1-2 sentence description: role, background.

## Profile
- **Full name:** [full name if available]
- **Age:** [estimated age]
- **Faction:** [[faction-name]]
- **Role:** [role in the story]
- **Status:** Alive / Dead / Unknown (as of current chapter)

## Personality & Motivations
[Personality, motivations, goals]

## Key Relationships
- [[character-1]]: [relationship]
- [[character-2]]: [relationship]

## Key Moments
- Chapter N: [Important event]
- Chapter N: [Important event]

## Notable Quotes
> "Quote" — Chapter N

## Links
- [[faction-name]]
- [[location-name]]

## Sources
- [Chapter N notes](../raw/articles/chapter-N-notes.md)
```

### location (wiki/entities/)

```markdown
---
type: entity
category: location
book: "Book Title"
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []
---

# Location Name

Short 1-2 sentence description.

## Overview
[Description of the place, climate, characteristics]

## Significance
[Why this place is important in the story]

## Key Events Here
- Chapter N: [Event that happened here]

## Residents / Factions
- [[character-name]]
- [[faction-name]]

## Links
- [[related-location]]

## Sources
- [Chapter N notes](../raw/articles/chapter-N-notes.md)
```

### faction (wiki/entities/)

```markdown
---
type: entity
category: faction
book: "Book Title"
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []
---

# Faction Name

Short 1-2 sentence description: the faction, its goals.

## Overview
[Goals, ideology, power base]

## Members
- [[character-1]] — [role]
- [[character-2]] — [role]

## Alliances & Enemies
- Allies: [[faction-2]]
- Enemies: [[faction-3]]

## Key Actions (as of current chapter)
- Chapter N: [Important action]

## Links
- [[location-name]]

## Sources
- [Chapter N notes](../raw/articles/chapter-N-notes.md)
```

### event (wiki/concepts/)

```markdown
---
type: concept
domain: event
book: "Book Title"
chapter: N
created: YYYY-MM-DD
sources: []
---

# Event Name

Short description.

## Context
[Why the event happened]

## What Happened
[Brief summary]

## Consequences
[Impact on the story]

## Related Characters
- [[character-1]]

## Links
- [[related-event]]

## Sources
- [Chapter N notes](../raw/articles/chapter-N-notes.md)
```

### theme (wiki/concepts/)

```markdown
---
type: concept
domain: theme
book: "Book Title"
created: YYYY-MM-DD
sources: []
---

# Theme Name

Short description of the theme.

## Manifestations in the Story
- Chapter N: [Specific example]
- Chapter N: [Specific example]

## Significance
[Why this theme is important to the work]

## Links
- [[related-theme]]
- [[character-embodying-theme]]

## Sources
- [Chapter N notes](../raw/articles/chapter-N-notes.md)
```

## Ingest Rules (book_mode)

1. **Spoiler protection:** Each raw file should have frontmatter `chapter: N`. If `N > config.current_chapter` → skip.
2. **Character extraction:** Each character name appearing for the first time → create a character page
3. **Location extraction:** Each new location → create a location page
4. **Quote capture:** Memorable quotes → add to the character page + wiki/concepts/quotes.md
5. **Timeline:** Each important event → add to the event page and LOG
6. **Cross-reference:** Each character page links to the faction, location, and related characters

## Sample File Naming

```
raw/articles/
├── ch01-opening-test.md          # chapter: 1
├── ch02-arrakis-briefing.md      # chapter: 2
├── ch03-departure.md             # chapter: 3
├── characters-master-list.md     # chapter: 0 (safe, no spoilers)
└── world-building-notes.md       # chapter: 0 (general notes)
```
