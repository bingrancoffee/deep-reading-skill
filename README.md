# Deep Reading — Bilingual Paper Annotation for Claude Code

A Claude Code skill that transforms any academic PDF into a richly annotated, bilingual HTML reading tool. Left column shows the original English text with color-coded highlights; right column provides comprehensive Chinese annotations — paragraph by paragraph.

> **中文说明见下方 / Chinese documentation below.**

---

## What It Does

Given a PDF (or DOI/URL/pasted text), this skill generates a **single self-contained HTML file** with:

- **Dual-column layout**: Original English text (left) + Chinese annotations (right)
- **9 annotation types per paragraph**: TL;DR, structural label, argument analysis, full translation, background knowledge, glossary, formula breakdown, real-world analogy, and anticipated Q&A
- **Color-coded highlights**: 5 semantic dimensions (thesis/concept/evidence/counter/method) or up to 8 user-defined question colors
- **3-act sense-making section**: Comprehension → Collision → Reconstruction
- **Mode-specific worksheet**: Argument skeleton or per-question answer cards
- **Two execution backends**: Claude Code native (fast) or Codex delegation (saves Claude tokens on long papers)

---

## Quick Start

```bash
# Logic analysis mode (auto-analyze argument structure)
/deep-reading /path/to/paper.pdf

# Question-driven mode (color-code by seminar questions)
/deep-reading /path/to/paper.pdf --mode question \
  --questions "What is the main argument?;What evidence supports it?;What are the limitations?"

# From DOI or URL
/deep-reading https://doi.org/10.1002/smj.3456

# With course name in header
/deep-reading /path/to/paper.pdf --course "Strategy Seminar"

# Custom output path
/deep-reading /path/to/paper.pdf --output ~/Documents/reading.html
```

---

## Installation

### Requirements

- [Claude Code](https://github.com/anthropics/claude-code) (any version with skill support)
- The skill installs to `~/.claude/skills/deep-reading/`

### One-command install (recommended)

```bash
git clone https://github.com/bingrancoffee/deep-reading-skill.git ~/.claude/skills/deep-reading
```

That's it. Claude Code will auto-discover skills in `~/.claude/skills/`.

### Manual install

1. Download or clone this repository
2. Copy the entire directory to `~/.claude/skills/deep-reading/`
3. Restart Claude Code (or start a new session)

### Verify installation

In Claude Code, type any trigger phrase:
```
/deep-reading
精读
深度阅读
论文精读
```

The skill will activate and ask for a paper source.

---

## Usage

### Trigger keywords

The skill activates on any of:
- `/deep-reading`
- `精读`
- `深度阅读`
- `论文精读`
- `deep reading`
- `annotate paper`
- `批注论文`
- `close reading`
- `吃透论文`

### Parameters

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| `[source]` | Yes | — | Local PDF path, DOI URL, arXiv URL, or `paste` for text in conversation |
| `--mode` | No | `logic` | `question` (color by questions) or `logic` (5-dimension auto-analysis) |
| `--questions` | Mode A only | — | Semicolon-separated: `'Q1;Q2;Q3'` (max 8) |
| `--course` | No | — | Course/seminar name for the header |
| `--output` | No | `~/Desktop/deep_reading_[author]_[year].html` | Output HTML path |
| `--depth` | No | `full` | `full` (all 9 types) or `essential` (TL;DR + label + argument only) |

### Two Modes

| | Mode A: Question-driven | Mode B: Logic Analysis |
|---|---|---|
| **Input** | `--questions 'Q1;Q2;...'` | None |
| **Highlights** | N colors + Q-badges per question | 5 fixed dimensions (thesis/concept/evidence/counter/method) |
| **Worksheet** | Per-question answer cards | Argument skeleton + strongest/weakest |
| **Best for** | Seminar prep, homework, qualifying exams | Research reading, paper review, self-study |

---

## Output

One self-contained HTML file:
- All CSS and JS inline — no build step, no server
- Only external dependency: Google Fonts CDN (falls back to system fonts offline)
- Fully functional offline after first load
- Print-friendly: highlights render as underline variants when printed

Default filename: `~/Desktop/deep_reading_[firstauthor]_[year].html`

---

## Codex Backend (optional)

For papers longer than ~15 pages, Claude Code can delegate the heavy lifting to [Codex](https://github.com/openai/codex) (GPT-5.4), saving Claude tokens proportionally.

### Requirements

- Codex CLI installed: `npm install -g @openai/codex`
- OpenAI API key with access to GPT-5.4

### Usage

```bash
# Foreground
~/.claude/skills/deep-reading/bin/run-codex.sh /path/to/paper.pdf --mode logic

# Background (returns immediately; check log when done)
~/.claude/skills/deep-reading/bin/run-codex.sh /path/to/paper.pdf --mode logic --background

# Batch: run multiple papers in parallel
~/.claude/skills/deep-reading/bin/run-codex.sh paper1.pdf --mode logic --background \
  --output ~/Desktop/paper1.html
~/.claude/skills/deep-reading/bin/run-codex.sh paper2.pdf --mode logic --background \
  --output ~/Desktop/paper2.html
```

The script is self-contained and works from any install location — no path configuration needed.

### Reader profile in CODEX_RUNNER.md

The `CODEX_RUNNER.md` file contains a reader profile used to calibrate Codex's annotation style. The default is:

> "A Chinese-speaking management PhD student in strategic management at a US university..."

**Edit this to match your own profile.** Changing the reader description improves annotation relevance significantly. Open `~/.claude/skills/deep-reading/CODEX_RUNNER.md` and update the "Who the reader is" section.

---

## How It Works

The skill follows a 6-step workflow:

1. **Acquire** — Read PDF, fetch URL, or accept pasted text
2. **Segment** — Normalize text, de-hyphenate, identify sections, number paragraphs
3. **Annotate** — Generate all 9 annotation types per paragraph using 3 reading frameworks (Keshav, CERIC, Toulmin)
4. **Sense-make** — Build the 3-act cognitive reconstruction section
5. **Worksheet** — Generate mode-specific summary
6. **Assemble** — Write single-file HTML to output path

Reference frameworks used: Keshav's 3-pass method, CERIC model, Toulmin's argument structure, Five-Layer Reading, and management research reading specifics (AMJ/ASQ/SMJ/MS/OS lens).

---

## Files

```
deep-reading/
├── SKILL.md                    # Main skill specification (Claude reads this)
├── CODEX_RUNNER.md             # Codex execution prompt template
├── bin/
│   └── run-codex.sh            # Codex delegation wrapper script
└── references/
    ├── annotation-type-guide.md    # 9 annotation types: triggers, examples, pitfalls
    └── reading-frameworks.md       # Keshav, CERIC, Toulmin, Five-Layer, management lens
```

---

## Customization

- **Reader profile**: Edit the "Who the reader is" section in `CODEX_RUNNER.md`
- **Annotation depth**: Use `--depth essential` for faster, lighter output
- **HTML style**: The CSS design tokens are in the `:root` block in `SKILL.md` — edit colors, fonts, and spacing there

---

## Version

Current: **v1.5** (2026-04-11)

Key milestones:
- v1.5: Verbatim text enforcement + Codex validation script
- v1.4: Codex execution backend
- v1.3: Translation annotation (9th type)
- v1.2: Codex review pass
- v1.0: Initial release

---

## 中文说明

### 这是什么

这是一个 Claude Code 技能，把学术论文 PDF 转化为**双栏 HTML 精读工具**：
- 左栏：原文英文（带颜色高亮）
- 右栏：每段中文批注（TL;DR、段落功能、论证分析、段落翻译、前置知识、术语解释、公式拆解、通俗类比、预判问答）

### 安装

```bash
git clone https://github.com/bingrancoffee/deep-reading-skill.git ~/.claude/skills/deep-reading
```

安装完重启 Claude Code 即可。

### 使用方法

在 Claude Code 中输入任意触发词：

```
/deep-reading /path/to/论文.pdf
精读 /path/to/论文.pdf
深度阅读 https://doi.org/10.1002/smj.3456
```

两种模式：
- **逻辑分析模式**（默认）：自动分析论证结构，5维高亮（论点/概念/证据/反驳/方法）
- **问题驱动模式**：按你的问题配色，适合研讨课备课

### 自定义读者背景

`CODEX_RUNNER.md` 里的"Who the reader is"部分描述了读者背景，改成你自己的情况会让批注更有针对性。

---

## License

MIT — use, modify, and share freely.
