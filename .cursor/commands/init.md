# Init

Initialize a new wiki or add a new topic. The text after the command is the topic name. Follow `AGENTS.md`.

## Procedure

1. Read `AGENTS.md` (and `.cursor/rules/llm-wiki.mdc`) and `config.yaml`.
2. If the argument is a new topic → add it to `config.yaml → topics` (auto-generate keywords).
3. If the wiki has no folder structure yet → create it: `raw/`, `wiki/entities/`, `wiki/concepts/`, `wiki/sources/`, `wiki/syntheses/`, `outputs/`, `.discoveries/`, plus `wiki/INDEX.md` and `wiki/LOG.md`.
4. Append to `wiki/LOG.md`.

## Example

`/init Rust Programming`
→ adds topic "Rust Programming" to config.yaml
→ keywords: ["Rust language", "Rust programming", "cargo", "rustc"]
