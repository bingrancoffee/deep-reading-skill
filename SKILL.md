---
name: deep-reading
description: "Generate a single-file HTML deep-reading annotation for academic papers. Dual-column layout: English paper text (left) + Chinese annotations (right). Two modes: Question-driven (color-coded by user questions) and Logic Analysis (5-dimension auto-coding). Integrates 9 annotation types (incl. paragraph translation), 3-act sense-making, prerequisite knowledge supply, and argument structure analysis. Trigger keywords: 精读, 深度阅读, 论文精读, deep reading, deep-reading, /deep-reading, annotate paper, 批注论文, close reading, 吃透论文."
argument-hint: "[paper source: PDF path | URL | pasted text] --mode question|logic --questions 'Q1;Q2;Q3' --course 'Course Name' --depth full|essential --output /path/to/output.html"
allowed-tools: Read,Grep,Glob,Write,Bash,WebFetch,WebSearch
---

# Deep Reading: Bilingual Paper Annotation System

Generate a single-file HTML artifact that transforms an academic paper into a deeply annotated, bilingual reading tool. Left column shows the original English text with color-coded highlights; right column shows comprehensive Chinese annotations — paragraph by paragraph.

**Installation:** This is a **global skill** at `~/.claude/skills/deep-reading/`. It is NOT installed in any project directory. The global path is the single canonical copy.

**Trigger:** This skill activates when the user says any of: `精读`, `深度阅读`, `deep reading`, `deep-reading`, `annotate paper`, `批注论文`, `close reading`, `吃透论文`, `论文精读`, `/deep-reading`. It does NOT auto-trigger on general paper reading or note-taking tasks.

**Scope:** This is a standalone comprehension tool. It does NOT modify or depend on any project-specific literature note system, analysis pipeline, or knowledge base. It produces one HTML file and nothing else.

**When to use this vs. `/analyze-paper --sensemaking`:**

| | `/deep-reading` | `/analyze-paper --sensemaking` |
|---|---|---|
| **Output** | Single HTML file (visual, interactive) | Markdown note in project's `literature/notes/` |
| **Focus** | Paragraph-by-paragraph comprehension | Project-integrated research friction |
| **Language** | Bilingual (EN text + CN annotations) | English only |
| **Coupling** | Zero — works in any context | Tied to project's paper-archetypes, RQ candidates |
| **Depth** | Every paragraph analyzed | Section-level analysis |
| **Best for** | Deep reading for comprehension, seminar prep | Integrating a paper into your research agenda |

Both can be used for the same paper. They serve different purposes and complement each other.

**Input:** `$ARGUMENTS` — paper source + mode + optional questions/course/output path.

---

## Quick Start

```bash
# Logic analysis mode (default) — auto-analyze argument structure
/deep-reading /path/to/paper.pdf

# Question-driven mode — color-code by seminar questions
/deep-reading /path/to/paper.pdf --mode question --questions "What is the main argument?;What evidence supports it?;What are the limitations?"

# With course info in header
/deep-reading /path/to/paper.pdf --mode logic --course "Strategy Seminar"

# Specify output location
/deep-reading /path/to/paper.pdf --output ~/Desktop/deep_reading_smith_2024.html

# From URL
/deep-reading https://doi.org/10.1002/smj.3456

# From pasted text (in conversation)
/deep-reading paste
```

---

## Parameters

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| `[source]` | Yes | — | Paper source: local PDF path, DOI URL, arXiv URL, or `paste` for text in conversation |
| `--mode` | No | `logic` | `question` (color by user questions) or `logic` (5-dimension auto-analysis) |
| `--questions` | Mode A only | — | Semicolon-separated questions: `'Q1;Q2;Q3'` (max 8) |
| `--course` | No | — | Course/seminar name displayed in header |
| `--output` | No | `~/Desktop/deep_reading_[author]_[year].html` | Output HTML file path |
| `--depth` | No | `full` | `full` (all 9 annotation types) or `essential` (TL;DR + structural label + argument only) |

---

## Two Modes

| Aspect | Mode A: Question (问题驱动) | Mode B: Logic (逻辑分析) |
|--------|---------------------------|------------------------|
| Input | `--questions 'Q1;Q2;...'` required | No questions needed |
| Highlights | N colors + Q-badges for N questions (max 8) | 5 fixed dimensions (thesis/concept/evidence/counter/method) |
| Right-column emphasis | Which question this paragraph answers, and how | Role in argument chain, logic technique, weaknesses |
| Bottom worksheet | Answer cards per question (核心论点 + 关键证据 + 反驳) | Argument skeleton + strongest/weakest points |
| Best for | Seminar prep, homework, qualifying exam | Research reading, paper review, self-study |

---

## Execution Backends

This skill supports two execution backends with the same output format:

### Backend A: Claude Code (native)

Claude Code reads the paper, generates annotations, and writes the HTML directly. Use when you want the skill's output inside the current Claude Code conversation (e.g., for iterative edits) or when Codex is unavailable.

Trigger: keyword or `/deep-reading` inside Claude Code chat. Claude Code follows the 6-step workflow below using its own Read/Write tools.

**Cost:** Uses Claude Code tokens (expensive for long papers).

### Backend B: Codex delegation (preferred for long papers)

Claude Code delegates the entire paper-reading-and-HTML-generation task to Codex (GPT-5.4 via `codex exec`). Claude Code becomes a lightweight dispatcher; all heavy lifting runs in Codex which has unlimited quota for this user.

**When Claude Code should pick this backend:**
1. Paper is longer than ~15 pages (saves Claude tokens proportionally)
2. User explicitly says "用 Codex 精读" / "delegate to Codex" / "Codex 跑"
3. Multiple papers in a batch (run Codex jobs in parallel via `--background`)
4. Context window is already tight in the current Claude session

**How Claude Code invokes the Codex backend:**

```bash
~/.claude/skills/deep-reading/bin/run-codex.sh \
  "/path/to/paper.pdf" \
  --mode logic \
  --output ~/Desktop/deep_reading_author_year.html \
  --background
```

Options match the skill's parameters (`--mode`, `--questions`, `--course`, `--depth`, `--output`). The `--background` flag runs Codex with `nohup` and returns immediately with a PID and log path. Typical runtime: 3–10 minutes per paper depending on length.

**What happens inside the Codex backend:**
1. The wrapper concatenates `CODEX_RUNNER.md` + a task section (paper path, mode, output path) into a single prompt
2. Pipes the prompt to `codex exec --dangerously-bypass-approvals-and-sandbox --ephemeral`
3. Codex reads the 3 spec files (`SKILL.md`, `references/annotation-type-guide.md`, `references/reading-frameworks.md`) from disk
4. Codex executes the same 6-step workflow below (but using Codex's own Read/Write tools)
5. Codex writes the HTML to the `--output` path and emits a completion report

**Files that make this work:**
- `~/.claude/skills/deep-reading/CODEX_RUNNER.md` — Self-contained Codex prompt template
- `~/.claude/skills/deep-reading/bin/run-codex.sh` — Shell wrapper for invocation

**Output is identical between backends** — both produce a single self-contained HTML file at the specified path following this exact spec.

---

## Workflow (6 Steps)

### Step 1: Input Acquisition

1. Parse `$ARGUMENTS` for paper source, mode, questions, course, output path
2. Acquire paper content:
   - **Local PDF**: Read tool. For PDFs over ~40 pages, read in page ranges (1-20, 21-40, etc.) to avoid context limits
   - **DOI/URL**: WebFetch to resolve and extract. If paywalled, inform user — this skill does not handle downloads
   - **arXiv**: WebFetch the abstract page + download PDF via arXiv PDF URL
   - **Pasted text**: Use text directly from conversation
3. Determine output path:
   - If `--output` specified: use that path exactly
   - Default: `~/Desktop/deep_reading_[firstauthor]_[year].html`
   - If author/year can't be parsed: `~/Desktop/deep_reading_[timestamp].html`

### Step 2: Paper Segmentation and Text Normalization

**⚠️ SACRED RULE: VERBATIM SOURCE TEXT**

The left column (`class="paper-text"`) MUST contain the **COMPLETE, VERBATIM, WORD-FOR-WORD** original English text from each paragraph of the paper. This is non-negotiable:

- **DO NOT** summarize, paraphrase, shorten, or rewrite any paragraph
- **DO NOT** replace original text with your own descriptions of what the paragraph says
- Each academic paragraph is typically 500–2000+ characters. If your paragraphs average under 400 characters, you are almost certainly summarizing instead of copying verbatim
- The ONLY modifications allowed: de-hyphenation, line-break cleanup, HTML-escaping, and `<mark>` highlight insertion
- If running low on tokens or context, **drop optional annotation types** (Analogy, Q&A) rather than truncating English source text — the source text is sacred

**Validation threshold:** After assembly, compute average `paper-text` character count. If avg < 500 characters per paragraph, the output is DEFECTIVE and must be regenerated with full text.

1. Identify logical sections: Abstract, Introduction, Theory/Literature, Hypotheses, Methods, Results, Discussion, Conclusion, etc.
2. **Normalize extracted text:**
   - Strip repeated headers, footers, and page numbers
   - De-hyphenate wrapped lines (e.g., "impor-\ntant" → "important")
   - Merge continuation lines into full paragraphs
   - Handle multi-column layout by reading left-to-right, top-to-bottom
   - Separate figure captions and table content from body text (annotate separately if substantive)
   - Exclude reference list from annotation (keep as-is at the bottom)
3. Within each section, identify individual paragraphs (numbered P1, P2, P3... sequentially)
4. Assign section IDs for navigation anchors: `<section class="paper-section" id="sec-introduction">`
5. **HTML-escape all source text** before inserting into HTML. Only inject trusted markup like `<mark>` tags.
6. Note: Adapt to the paper's actual structure. Not all papers follow the standard format.

### Step 3: Context Loading and Annotation Generation

**Load reference files first:**
1. Read `~/.claude/skills/deep-reading/references/reading-frameworks.md` — apply Keshav/CERIC/Toulmin frameworks during analysis
2. Read `~/.claude/skills/deep-reading/references/annotation-type-guide.md` — follow quality criteria and trigger rules for each annotation type

**For each paragraph, generate applicable annotation types in Chinese (with bilingual key terms):**

**Always generated (always visible, not collapsible):**
1. **📖 一句话概括 (TL;DR)** — One-sentence plain-language Chinese summary
2. **🏷️ 段落功能 (Structural Label)** — Tag from canonical vocabulary (see annotation-type-guide.md for the full list of 15 labels)
3. **📝 论证分析 (Argument Analysis)** — Mode-specific:
   - Mode A: Which question(s) this paragraph addresses, how, and how strongly
   - Mode B: Role in argument chain, argumentation technique, logical strengths/weaknesses

**Always generated, collapsed by default (click to expand):**
4. **🀄 段落翻译 (Translation)** — Full Chinese translation of EVERY paragraph. Always present but hidden by default so readers who don't need it are not distracted. NOT a word-by-word translation — a natural, fluent Chinese rendering that preserves academic meaning. Bilingual key terms in parentheses on first occurrence.

**Generated when applicable (collapsed by default, click to expand). See annotation-type-guide.md for detailed trigger rules:**
5. **📚 前置知识 (Background Knowledge)** — When the paragraph references a theory, model, or concept the reader likely doesn't know. See Prerequisite Knowledge Protocol below.
6. **🔤 术语解释 (Glossary)** — When technical jargon or abbreviations appear that a graduate student outside this subfield might not know.
7. **🧮 公式拆解 (Formula Breakdown)** — When mathematical notation or formulas appear.
8. **🔗 通俗类比 (Real-world Analogy)** — When an abstract mechanism or theory could be made tangible through an everyday example. Only when genuinely clarifying.
9. **❓ 预判问题 (Anticipated Q&A)** — When the paragraph contains a methodological choice needing justification, a result needing contextualization, or a claim readers might challenge.

**Highlight generation (concurrent with annotations):**
- **Mode A**: Identify text spans relating to each question. Apply color highlight AND a visible badge (e.g., `[Q1]`, `[Q2]`) for accessibility. Use CSS class `q1-hl`, `q2-hl`, etc. When a span relates to multiple questions, use primary question's color + note others in annotation.
- **Mode B**: Classify substantive spans into 5 dimensions:
  - `hl-thesis` (黄/yellow): Core thesis, main arguments, key claims
  - `hl-concept` (红/red): Key concepts, technical terms, defined constructs
  - `hl-evidence` (蓝/blue): Empirical evidence, data, statistical results
  - `hl-counter` (绿/green): Concessions, counterarguments, limitations
  - `hl-method` (紫/purple): Methodology descriptions, research design

### Step 4: Sense-Making Section Generation

A static 3-act cognitive reconstruction section (adapted from paper-sense-making methodology). This is NOT an interactive dialogue — it's pre-computed from the full paper.

**Act 1: 理解 (Comprehension)**
- **核心主张**: 2-3 bullet points — the paper's most important claims. Write the content directly, never "the paper argues that..."
- **关键构念映射**: Table mapping the paper's key constructs to definitions and real-world meaning
- **读前直觉**: What a reader with limited domain knowledge likely assumed before reading

**Act 2: 碰撞 (Collision)**
- **认知摩擦**: Where the paper's findings might challenge common assumptions. Format: "你可能以为... → 但本文发现... → 摩擦点在于..."
- **论证薄弱处**: Where the paper's argument chain is weakest
- **未解问题**: Questions the paper raises but doesn't fully answer

**Act 3: 重构 (Reconstruction)**
- **认知变化**: Table: 常见认知 | 本文修正 | 变化核心
- **可迁移洞见**: Insights from this paper that generalize beyond its specific context
- **一句话收获**: Single sentence capturing the most important takeaway

### Step 5: Worksheet Generation

**Mode A (Question-driven):**
- Answer card per question with: 核心论点 + 关键证据 (with paragraph refs like P3, P17) + 反驳/局限

**Mode B (Logic Analysis):**
- Full argument skeleton: 问题提出 → 核心论点 → 论据链 → 反驳/让步 → 结论
- One-sentence core claim (一句话核心主张)
- Strongest argument point (最强论点, green badge)
- Weakest argument point (最弱论点, red badge)

### Step 6: HTML Assembly and Output

1. Assemble all sections into a single HTML file following the architecture spec below
2. All CSS and JS inline — sole external resource is Google Fonts CDN (falls back to system fonts offline)
3. Write to the determined output path
4. Report to user: paragraph count, annotation count, mode, output path

---

## HTML Architecture

### Required DOM Structure

The generated HTML MUST use these exact class names for CSS and JS to work:

```html
<nav class="top-nav">             <!-- Paper metadata + color legend -->
<nav class="section-nav">         <!-- Sticky section anchors -->
  <a class="sec-link active" href="#sec-introduction">Introduction</a>
  ...
<main class="reading-body">       <!-- Dual-column paragraphs -->
  <section class="paper-section" id="sec-introduction">
    <h2>Introduction</h2>
    <div class="para-row" id="p1">
      <div class="paper-text">
        <span class="para-num">1</span>
        <p>Text with <mark class="hl-thesis">highlights</mark>...</p>
      </div>
      <div class="annotations">
        <div class="anno-card anno-always">          <!-- always visible -->
          <div class="anno-header anno-tldr">📖 一句话概括</div>
          <div class="anno-body">...</div>
        </div>
        <div class="anno-card anno-always">          <!-- always visible -->
          <div class="anno-header anno-label">🏷️ 提出问题</div>
          <div class="anno-body"></div>
        </div>
        <div class="anno-card anno-always">          <!-- always visible -->
          <div class="anno-header anno-argument">📝 论证分析</div>
          <div class="anno-body">...</div>
        </div>
        <div class="anno-card anno-collapsible collapsed">  <!-- collapsed -->
          <button type="button" aria-expanded="false" class="anno-header anno-trans" onclick="toggleAnno(this)">
            🀄 段落翻译
          </button>
          <div class="anno-body" hidden>...</div>
        </div>
        <div class="anno-card anno-collapsible collapsed">  <!-- collapsed -->
          <button type="button" aria-expanded="false" class="anno-header anno-bg" onclick="toggleAnno(this)">
            📚 前置知识
          </button>
          <div class="anno-body" hidden>...</div>
        </div>
      </div>
    </div>
  </section>
<section class="sensemaking">     <!-- 3-act cognitive reconstruction -->
<section class="worksheet">       <!-- Mode-specific summary -->
<footer class="gen-footer">       <!-- Generation metadata -->
```

### Annotation Card Behavior

- `.anno-always` cards: TL;DR (📖), Structural Label (🏷️), Argument Analysis (📝) — **always visible**, not collapsible
- `.anno-collapsible` cards: all others (🀄📚🔤🧮🔗❓) — **collapsed by default**, use `<button>` + `hidden` attribute

### Key CSS Design Tokens

```css
:root {
  --navy: #1a2744;
  --cream: #f5f0e8;
  --white: #ffffff;
  --text-primary: #2c2c2c;
  --text-secondary: #555;
  --border: #e0d8cc;

  /* 5-dimension highlights (Mode B) */
  --hl-thesis: #fff3cd;
  --hl-concept: #f8d7da;
  --hl-evidence: #cce5ff;
  --hl-counter: #d4edda;
  --hl-method: #e8daef;

  /* Question palette (Mode A) — 8 pastel colors */
  --q1: #FFE0B2; --q2: #B2DFDB; --q3: #E1BEE7; --q4: #BBDEFB;
  --q5: #F8BBD0; --q6: #C8E6C9; --q7: #D7CCC8; --q8: #B3E5FC;

  /* Sense-making act borders */
  --act1: #2874a6; --act2: #e67e22; --act3: #1e8449;

  /* Fonts */
  --font-body: 'Lora', Georgia, serif;
  --font-ui: 'IBM Plex Sans', -apple-system, sans-serif;
  --font-cn: 'Noto Sans SC', 'PingFang SC', sans-serif;
}
```

### Google Fonts (sole external resource)

```html
<link href="https://fonts.googleapis.com/css2?family=Lora:ital,wght@0,400;0,600;1,400&family=IBM+Plex+Sans:wght@400;500;600&family=Noto+Sans+SC:wght@300;400;500&display=swap" rel="stylesheet">
```

Falls back to system fonts if offline. The file remains fully functional without the CDN.

### Responsive Layout

- Desktop (>1024px): `grid-template-columns: 65fr 35fr`
- Tablet (768-1024px): `grid-template-columns: 60fr 40fr`
- Mobile (<768px): single column, annotations below each paragraph

### Inline JavaScript

```javascript
// Toggle annotation expansion (uses hidden attribute, not style.display)
function toggleAnno(btn) {
  const body = btn.nextElementSibling;
  if (!body) return;
  const isHidden = body.hasAttribute('hidden');
  if (isHidden) body.removeAttribute('hidden');
  else body.setAttribute('hidden', '');
  btn.parentElement.classList.toggle('collapsed', !isHidden);
}

// Section nav active state via IntersectionObserver
document.addEventListener('DOMContentLoaded', () => {
  const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        document.querySelectorAll('.sec-link').forEach(l => l.classList.remove('active'));
        const link = document.querySelector(`.sec-link[href="#${entry.target.id}"]`);
        if (link) link.classList.add('active');
      }
    });
  }, { rootMargin: '-80px 0px -70% 0px' });

  document.querySelectorAll('.paper-section').forEach(s => observer.observe(s));

  // Smooth scroll for section nav
  document.querySelectorAll('.sec-link').forEach(link => {
    link.addEventListener('click', e => {
      e.preventDefault();
      document.querySelector(link.getAttribute('href'))
        ?.scrollIntoView({ behavior: 'smooth', block: 'start' });
    });
  });
});
```

### Print CSS

```css
@media print {
  .top-nav, .section-nav { display: none; }
  .para-row { grid-template-columns: 1fr 1fr; }
  [hidden] { display: block !important; }
  mark {
    background: transparent !important;
    border-bottom: 1px solid currentColor;
    padding-bottom: 1px;
  }
  /* Preserve category labels in print */
  mark::after { font-size: 0.7em; vertical-align: super; }
  mark.hl-thesis::after { content: ' [论点]'; }
  mark.hl-concept::after { content: ' [概念]'; }
  mark.hl-evidence::after { content: ' [证据]'; }
  mark.hl-counter::after { content: ' [反驳]'; }
  mark.hl-method::after { content: ' [方法]'; }
}
```

---

## Chinese Annotation Strategy

### Principles

1. **Right column entirely in Chinese** — paper text (left) is already in English
2. **Bilingual key terms on first occurrence**: "资源基础观 (Resource-Based View, RBV)"
3. **Division of labor between Translation and other annotations**:
   - **🀄 Translation** is the ONLY annotation type that provides a faithful paragraph rendering. Its job is "作者说了什么" (what the author literally says).
   - All other annotations (📖 TL;DR, 📝 Argument Analysis, 📚 Background, etc.) are COMPREHENSION AIDS: "这段到底在说什么，为什么重要" (what it means and why it matters). They should NOT restate the translation — they should explain, contextualize, and critique.
4. **Chinese for understanding, English for precision** — explain intuition in Chinese, keep English terms for academic precision

### Quality Standards

| Type | Good Example | Bad Example |
|------|-------------|------------|
| TL;DR | "这段论证了团队共事经验通过降低协调成本来提升绩效" | "这段讨论了团队方面的内容" |
| Background | "上层梯队理论 (Upper Echelons): Hambrick & Mason (1984) 提出，高管的认知基础和价值观影响战略决策" | "上层梯队理论是关于管理者的理论" |
| Glossary | "内生性 (endogeneity): 解释变量与误差项相关导致估计有偏。常见来源：遗漏变量、反向因果、测量误差" | "内生性就是变量有问题" |

---

## Prerequisite Knowledge Protocol

Detailed trigger rules, skip conditions, and quality criteria for all 9 annotation types are in `references/annotation-type-guide.md`. The summary rules below apply specifically to 📚 Background Knowledge:

### When to Generate

1. **Paper cites a theory by name** the reader may not know → originator, core claim, key prediction
2. **Paper references a seminal paper** as foundation → 2-sentence summary
3. **Paper uses a methodological concept** requiring domain knowledge → explain what and why
4. **Paper invokes a cross-disciplinary framework** → bridge to plain language

### When NOT to Generate

- Common academic vocabulary (hypothesis, regression, p-value)
- Concept already explained in an earlier paragraph's card (say: "参见P3的前置知识")
- Paper itself provides a clear definition in this paragraph

---

## Output

### Default File Naming

```
deep_reading_[firstauthor]_[year].html
```

- Default output: `~/Desktop/deep_reading_[firstauthor]_[year].html`
- If `--output` specified: use that path exactly
- If author/year can't be parsed: `~/Desktop/deep_reading_[timestamp].html`

### Completion Report

```
Deep Reading Complete:
- Paper: [Title] ([Author Year])
- Mode: [Logic/Question]
- Paragraphs: [N] analyzed
- Annotations: [N] total (TL;DR: N, Labels: N, Arguments: N, Background: N, Glossary: N, ...)
- Highlights: [N] spans
- Sense-making: 3 acts, [N] friction points
- Output: [file path]
```

---

## Post-Generation Checklist

1. [ ] HTML opens in browser without errors
2. [ ] Fonts render (Lora for English body, Noto Sans SC for Chinese)
3. [ ] Top nav shows paper metadata + color legend
4. [ ] Section nav links scroll correctly
5. [ ] Every paragraph has TL;DR + structural label + argument analysis (always visible)
6. [ ] Expand/collapse works on collapsible annotation cards
7. [ ] Highlights use correct colors per mode; Mode A has Q-badges
8. [ ] Chinese text is legible and well-formatted
9. [ ] Sense-making section has all 3 acts
10. [ ] Responsive at desktop/tablet/mobile
11. [ ] Source text is properly HTML-escaped (no broken markup from &, <, > in source)
12. [ ] No external dependencies except Google Fonts (which has system font fallback)
13. [ ] **Verbatim text check**: Average `paper-text` character count ≥ 500 (run validation script below)

---

## Post-Generation Validation (Claude Code — for Codex backend)

When Claude Code dispatches to Codex (Backend B), it MUST run this validation after each HTML is generated, before declaring success. This catches the two most common Codex failure modes.

### Automated validation script

```python
import re, os

def validate_deep_reading(html_path: str) -> dict:
    """Validate a deep-reading HTML file. Returns dict with pass/fail and details."""
    html = open(html_path, 'r').read()
    
    # Extract paper-text blocks
    texts = re.findall(r'class="paper-text">(.*?)</div>\s*<div class="annotations"', html, re.DOTALL)
    if not texts:
        texts = re.findall(r'class="paper-text">(.+?)</div>', html, re.DOTALL)
    
    lengths = [len(re.sub(r'<[^>]+>', '', t).strip()) for t in texts]
    avg_len = sum(lengths) / len(lengths) if lengths else 0
    total_len = sum(lengths)
    short_count = sum(1 for l in lengths if l < 300)
    
    # Check structural elements
    paras = len(re.findall(r'para-row', html))
    always = len(re.findall(r'anno-always', html))
    sm = len(re.findall(r'class="sensemaking"', html))
    ws = len(re.findall(r'class="worksheet"', html))
    
    issues = []
    if avg_len < 500:
        issues.append(f"VERBATIM_FAIL: avg {avg_len:.0f}ch < 500 threshold (text likely summarized)")
    if short_count > len(lengths) * 0.3:
        issues.append(f"SHORT_PARAS: {short_count}/{len(lengths)} paragraphs under 300 chars")
    if sm < 1:
        issues.append("MISSING_SENSEMAKING")
    if ws < 1:
        issues.append("MISSING_WORKSHEET")
    if always < paras * 2:
        issues.append(f"LOW_ANNOTATION_COUNT: {always} always-cards for {paras} paragraphs")
    
    return {
        "path": html_path,
        "paragraphs": paras,
        "avg_text_len": avg_len,
        "total_text_len": total_len,
        "short_paragraphs": short_count,
        "sensemaking": sm,
        "worksheet": ws,
        "pass": len(issues) == 0,
        "issues": issues,
    }
```

### When to run

- **Single paper**: Run immediately after Codex writes the HTML
- **Batch mode**: Run on all HTMLs after all Codex instances complete
- **On failure**: Re-dispatch to Codex with the "VERBATIM_FIX" prompt (include the specific issue in the task section)

### Batch validation one-liner

```bash
python3 -c "
import re, os, glob
for f in sorted(glob.glob('OUTPUT_DIR/*.html')):
    html = open(f).read()
    texts = re.findall(r'class=\"paper-text\">(.*?)</div>\s*<div class=\"annotations\"', html, re.DOTALL)
    lengths = [len(re.sub(r'<[^>]+>', '', t).strip()) for t in texts]
    avg = sum(lengths)/len(lengths) if lengths else 0
    status = 'OK' if avg > 500 else 'FAIL'
    print(f'{os.path.basename(f):50s} | avg:{avg:5.0f}ch | {status}')
"
```

### Unicode filename handling (batch mode)

When building batch launchers, **never hardcode filenames** that contain non-ASCII characters (e.g., Unicode curly quotes U+2019 `'`). Instead, use `ls | grep` to get exact filenames from the filesystem:

```bash
PDF_NAME=$(ls "$PAPER_DIR/" | grep "^Multin")  # Gets exact Unicode filename
```

---

## Relationship to Other Skills

This skill is **standalone and global**. It does NOT:
- Modify or depend on any project's `literature/notes/` directory
- Reference project-specific files (paper-archetypes.md, domain-profile.md, etc.)
- Interfere with `/analyze-paper` or any project note-taking workflow
- Auto-trigger on general paper reading tasks

It CAN coexist with project-specific analysis workflows:
- **`/deep-reading`** = bilingual comprehension artifact (HTML, standalone, any context)
- **`/analyze-paper`** = structured analysis note (Markdown, project-integrated, research-oriented)
- **`/analyze-paper --sensemaking`** = project-specific cognitive friction note (tied to RQ candidates)

Use this skill for **comprehension** (understanding what a paper says and means); use project-specific tools for **integration** (connecting a paper to your research agenda).

---

## Design Principles

1. **Comprehension over decoration**: Every visual element serves understanding. No ornament.
2. **Progressive disclosure**: Show TL;DR + labels + argument first, let reader expand for depth. Mirrors Keshav's 3-pass model.
3. **Bilingual bridge**: Chinese annotations explain and contextualize, not translate word-by-word.
4. **Prerequisite-first**: Supply background knowledge BEFORE the reader struggles, not after.
5. **Argument transparency**: Make the paper's logic structure visible — where claims are, what supports them, where chains are weak.
6. **Cognitive reconstruction**: The sense-making section isn't a summary — it's about what CHANGED in understanding.
7. **Single-file artifact**: One HTML file, any browser, offline-capable with system font fallback. Save, share, print.
8. **Zero project coupling**: No dependencies on any project infrastructure. Works in any context.
9. **Accessibility**: Color is never the sole differentiator — always paired with labels, badges, or text.

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.5 | 2026-04-11 | **Codex production hardening** from 9-paper JIBS batch. (1) Added "SACRED RULE: Verbatim Source Text" to Step 2 — Codex was summarizing/paraphrasing paragraphs instead of including full original text; now enforced with avg≥500ch validation threshold. (2) Added "Post-Generation Validation" section with Python script for Claude Code to auto-verify text completeness after Codex finishes. (3) Added anti-overthinking protocol to CODEX_RUNNER.md — Codex instances were entering infinite planning loops (considering Python generators, pickle, base64) without writing HTML. (4) Added Unicode filename handling guidance for batch mode. (5) Updated post-generation checklist with verbatim text check. |
| 1.4 | 2026-04-11 | Added Codex execution backend. Claude Code can now delegate the full deep-reading task to `codex exec` via `~/.claude/skills/deep-reading/bin/run-codex.sh`, saving Claude tokens on long papers. New files: `CODEX_RUNNER.md` (self-contained Codex prompt template) and `bin/run-codex.sh` (shell wrapper with arg parsing, `--background` mode, log-file output). New "Execution Backends" section documents when to use Claude Code native vs Codex delegation. Both backends produce identical output. |
| 1.3 | 2026-04-11 | Codex R1 review fixes for translation addition: (1) frontmatter sync — added missing aliases (deep-reading, 论文精读, /deep-reading) and --depth flag to argument-hint; (2) stale "8 annotation types" references updated to 9; (3) translation grouping fix — moved to new "Always generated, collapsed by default" category; rewrote Chinese Annotation Strategy to explicitly separate Translation (faithful rendering) from comprehension aids (TL;DR, Argument, etc.); (4) DOM example updated to include type="button" and aria-expanded="false" on collapsible buttons. |
| 1.2 | 2026-04-11 | Added 🀄 段落翻译 (Translation) as 9th annotation type. Collapsible, always generated for every paragraph. Natural Chinese rendering with bilingual key terms. CSS class: anno-trans. |
| 1.1 | 2026-04-11 | Codex R1 review fixes: JS toggle bug (hidden attr), DOM contract spec, visibility consistency (3 always-visible), Q-badges for accessibility, text normalization step, HTML-escaping, print labels, structural label canonical list ref, output path default to ~/Desktop/, decision table vs /analyze-paper --sensemaking. |
| 1.0 | 2026-04-11 | Initial creation. Global installation. Two modes, 8 annotation types (later expanded to 9 in v1.2), 3-act sense-making, bilingual design, keyword-triggered. |
