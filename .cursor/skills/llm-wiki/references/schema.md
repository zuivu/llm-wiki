# LLM Wiki — Schema & Quy tắc vận hành

> Hệ thống knowledge base cá nhân dựa trên pattern của Andrej Karpathy.
> Agent (Cursor) xây dựng và duy trì wiki từ nguồn thô. Con người chỉ đọc wiki và hỏi đáp.
> Đây là tài liệu schema đầy đủ của skill — workflows chi tiết cho từng command nằm trong `SKILL.md` (cùng folder).

## Kiến trúc 3 lớp

```
raw/        → Nguồn thô (bất biến — CHỈ ĐỌC, KHÔNG BAO GIỜ SỬA)
wiki/       → Wiki do Agent viết & duy trì hoàn toàn
outputs/    → Kết quả query, reports, battlecards, briefs
config.yaml → Cấu hình topics, feeds, lịch chạy
```

## Cấu trúc thư mục project (WIKI_ROOT)

```
<wiki-root>/
├── config.yaml                   ← Cấu hình hệ thống
├── raw/                          ← Nguồn thô (KHÔNG ĐƯỢC SỬA)
│   ├── articles/                 ← Web articles (markdown, text)
│   ├── reddit/                   ← Reddit threads, pain points
│   ├── papers/                   ← PDF, research papers
│   ├── notes/                    ← Ghi chú cá nhân
│   ├── media/                    ← Screenshots, diagrams
│   └── assets/                   ← Downloaded images từ articles
├── wiki/                         ← Agent sở hữu toàn bộ
│   ├── INDEX.md                  ← Catalog mọi trang wiki
│   ├── LOG.md                    ← Timeline sự kiện
│   ├── entities/                 ← Người, tổ chức, tool, project
│   ├── concepts/                 ← Khái niệm, pattern, methodology
│   ├── sources/                  ← Summary từng raw source
│   └── syntheses/                ← Phân tích tổng hợp, so sánh
├── outputs/                      ← Kết quả query & reports
└── .discoveries/                 ← Metadata cho auto-discovery
    ├── feeds.json                ← Nguồn đang theo dõi
    ├── gaps.json                 ← Knowledge gaps cần lấp
    └── history.json              ← Nguồn đã xử lý (tránh trùng)
```

Skill này tự chứa (self-contained): schema (file này), templates variant (`assets/variants/`), và base config (`assets/config.example.yaml`) đều nằm trong skill folder — dùng được cho mọi project, kể cả khi cài ở `~/.cursor/skills/`.

## Quy tắc vàng

### 1. Raw sources là bất biến
- KHÔNG BAO GIỜ sửa, xóa, hoặc di chuyển file trong `raw/`
- Đây là source of truth — mọi thứ trong wiki phải truy ngược được về raw

### 2. Wiki do Agent sở hữu hoàn toàn
- Con người KHÔNG sửa wiki bằng tay
- Agent tạo, cập nhật, xóa trang wiki
- Mỗi thay đổi phải được ghi vào LOG.md

### 3. Mỗi topic một file
- Mỗi entity, concept, source summary là một file `.md` riêng
- File name: `kebab-case.md` (VD: `andrej-karpathy.md`, `llm-agents.md`)
- Không tạo file quá dài — tách thành nhiều file nếu > 500 dòng

### 4. Cross-reference bằng wiki links
- Dùng format `[[tên-file]]` để liên kết giữa các trang
- Mỗi trang nên có ít nhất 2 liên kết đến trang khác
- Orphan pages (không ai liên kết đến) cần được phát hiện khi lint

### 5. INDEX.md luôn cập nhật
- Mỗi lần tạo/xóa trang → cập nhật INDEX.md
- Format: `- [Tên trang](path) — mô tả một dòng`
- Phân nhóm theo category: entities, concepts, sources, syntheses

### 6. LOG.md ghi nhận mọi hoạt động
- Format: `## [YYYY-MM-DD HH:mm] action | Mô tả`
- Actions: `ingest`, `query`, `lint`, `discover`, `update`
- Mỗi entry ghi rõ: files đã tạo/sửa, số trang bị ảnh hưởng

## Format trang wiki

### Entity page (wiki/entities/)

```markdown
---
type: entity
category: person | organization | tool | project
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [danh sách raw sources]
---

# Tên Entity

Mô tả ngắn 1-2 câu.

## Tổng quan
[Mô tả chi tiết]

## Điểm đáng chú ý
- [Bullet points]

## Liên kết
- [[concept-liên-quan]]
- [[entity-liên-quan]]

## Nguồn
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
sources: [danh sách raw sources]
---

# Tên Concept

Mô tả ngắn 1-2 câu.

## Định nghĩa
[Giải thích rõ ràng]

## Cách hoạt động
[Chi tiết kỹ thuật nếu cần]

## Ví dụ
[Ví dụ cụ thể]

## Liên kết
- [[concept-liên-quan]]
- [[entity-liên-quan]]

## Nguồn
- [Source 1](../raw/path)
```

### Source summary (wiki/sources/)

```markdown
---
type: source
format: article | paper | note | video | podcast
raw_path: raw/articles/ten-file.md
ingested: YYYY-MM-DD
---

# Tên Source

## Tóm tắt
[2-3 đoạn tóm tắt nội dung chính]

## Key takeaways
- [Bullet points — điểm quan trọng nhất]

## Entities được nhắc đến
- [[entity-1]]
- [[entity-2]]

## Concepts được nhắc đến
- [[concept-1]]
- [[concept-2]]

## Trích dẫn đáng chú ý
> "Quote quan trọng từ nguồn"
```

### Synthesis page (wiki/syntheses/)

```markdown
---
type: synthesis
topic: chủ đề phân tích
created: YYYY-MM-DD
sources_count: N
---

# Tiêu đề phân tích

## Câu hỏi gốc
[Câu hỏi hoặc mục đích phân tích]

## Phân tích
[Nội dung phân tích tổng hợp]

## Kết luận
[Tóm tắt kết luận]

## Nguồn sử dụng
- [[source-1]]
- [[source-2]]
```

## Variant-specific rules

Khi `config.yaml` có `book_mode: true`:
- Kiểm tra frontmatter mỗi file raw → field `chapter: N`
- SKIP file nếu `N > config.current_chapter` (spoiler protection)
- Ghi LOG: `[SKIP] filename — chapter N > current_chapter M (spoiler protection)`
- Trích xuất thêm: characters, locations, factions, events, themes, quotes
- Schema extensions chi tiết: `assets/variants/book-companion/schema-extension.md`

Khi `config.yaml` có `change_detection: true`:
- Khi re-ingest một nguồn đã có, so sánh nội dung mới với entity page hiện tại
- Nếu phát hiện thay đổi đáng kể (pricing, features, positioning) → tạo `wiki/changes/YYYY-MM-DD-<entity>.md`
- Đánh dấu entity page với `⚡ CHANGED: [mô tả]`
- Ghi LOG với tag `[CHANGE DETECTED]`
- Schema extensions chi tiết: `assets/variants/competitive-intel/schema-extension.md`

## Auto-Discovery

Hệ thống tự động tìm nguồn mới dựa trên:

1. **Topics** trong config.yaml — web search định kỳ
2. **Knowledge gaps** — lint phát hiện thiếu gì → discover tự tìm
3. **Feeds** — RSS, GitHub repos, Reddit, Hacker News
4. **Snowball** — đọc references trong sources đã có → follow links

Cursor không có background loop — chạy lại `/llm-wiki run` thủ công khi cần cập nhật.

## Ngôn ngữ

- Wiki content viết theo `config.yaml → wiki.language` (mặc định: **tiếng Việt có dấu**, giữ thuật ngữ kỹ thuật tiếng Anh)
- File names: tiếng Anh, kebab-case
- Frontmatter: tiếng Anh

## Error Handling

- Web search/fetch fail → ghi lỗi vào LOG.md, skip nguồn đó, tiếp tục
- File raw không đọc được (binary, corrupted) → skip, ghi LOG
- Wiki quá lớn cho context → đọc INDEX.md trước, chỉ đọc trang liên quan
- config.yaml thiếu field → dùng giá trị mặc định trong file này
