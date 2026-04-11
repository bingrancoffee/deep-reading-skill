# Academic Deep Reading Frameworks

Reference document for the deep-reading skill. Claude loads this when generating annotations to ensure analytical rigor and appropriate depth.

---

## 1. Keshav's Three-Pass Method

**Source:** S. Keshav, "How to Read a Paper" (ACM SIGCOMM CCR, 2007; widely used at Harvard, Stanford, MIT)

### Pass 1: Bird's Eye View (5-10 min)
- Read: title, abstract, introduction, section headings, conclusion, scan references
- Answer the 5 C's:
  - **Category**: What type of paper? (empirical, theoretical, methodological, review)
  - **Context**: What conversation does it join?
  - **Correctness**: Do the claims seem valid?
  - **Contributions**: What's novel?
  - **Clarity**: Is it well-written?
- Outcome: Decide whether to read further

### Pass 2: Content Understanding (~1 hour)
- Read carefully but skip proofs and complex derivations
- Study figures, tables, and illustrations intensively
- Note key points, mark unfamiliar references
- Outcome: Can summarize the paper's main thrust with evidence to someone else

### Pass 3: Mastery (4+ hours)
- Virtually re-derive or re-implement the work
- Challenge every assumption
- Identify what the authors did NOT do
- Outcome: Can reconstruct the paper's contribution from memory; can identify flaws and extensions

**Application in deep-reading skill:**
- TL;DR annotations = Pass 1 output
- Argument Analysis + Background Knowledge = Pass 2 support
- Sense-Making section = Pass 3 level analysis

---

## 2. CERIC Framework

**Source:** Research-based critical reading framework used in doctoral training

| Component | Question | Deep-Reading Annotation Type |
|-----------|----------|------------------------------|
| **C**laim | What is the author asserting? | 📝 Argument Analysis |
| **E**vidence | What data/examples support it? | Mode B: hl-evidence highlights |
| **R**easoning | Why does this evidence support the claim? | 📝 Argument Analysis (logic chain) |
| **I**mplications | What follows from this reasoning? | Act 3 Reconstruction |
| **C**ontext | What's the broader scholarly conversation? | 📚 Background Knowledge |

**Application:** When generating Argument Analysis annotations in Mode B (Logic), structure the analysis around CERIC components.

---

## 3. Toulmin's Argument Model

**Source:** Stephen Toulmin, "The Uses of Argument" (1958)

```
Claim ← supported by → Data/Evidence
  ↑
Warrant (general principle connecting data to claim)
  ↑
Backing (support for the warrant itself)
  ↓
Qualifier (degree of certainty: "likely", "in most cases")
  ↓
Rebuttal (conditions under which the claim fails)
```

**Application:** In Mode B (Logic Analysis), the argument skeleton in the worksheet section should map to Toulmin's model:
- 问题提出 = Context/Motivation
- 核心论点 = Claim
- 论据链 = Data + Warrant + Backing
- 反驳/让步 = Rebuttal + Qualifier
- 结论 = Qualified Claim

---

## 4. Five-Layer Reading Model

Academic reading operates on five distinct layers. Deep reading requires engaging all five:

| Layer | Question | Annotation Support |
|-------|----------|-------------------|
| **Content** | What is being claimed? | 📖 TL;DR, 📝 Argument Analysis |
| **Methodology** | How was it proven? | 🧮 Formula Breakdown, Mode B hl-method highlights |
| **Structure/Logic** | How is the argument organized? | 🏷️ Structural Label, Argument Skeleton |
| **Writing Craft** | How well is it written? | (implicit in annotation quality) |
| **Contribution** | Where does it fit in the field? | 📚 Background Knowledge, Sense-Making |

**Application:** Ensure annotations cover multiple layers, not just content summarization. A paragraph about methodology should get 🧮 Formula Breakdown and hl-method highlights, not just a TL;DR.

---

## 5. Three Mastery Stages

| Stage | Comprehension | Time | Verification |
|-------|--------------|------|-------------|
| **Gist** | ~30% — basic idea, main question, rough method | 5-20 min | Can state the paper's topic in one sentence |
| **Understanding** | ~70-80% — claims, evidence, method, logic | 1-4 hours | Can explain the paper to a peer with examples |
| **Mastery** | ~95%+ — assumptions, limitations, extensions, craft | 4-10+ hours | Can re-derive results, identify flaws, extend the work |

**Application:** The deep-reading HTML is designed for progressive depth:
- Always-visible annotations (TL;DR + labels + argument analysis) → Gist stage
- Expanded annotations (argument, background, glossary) → Understanding stage
- Sense-Making section → Mastery stage

---

## 6. Ragins 2012 Insight

**Source:** Ragins, B.R. (2012). "Editor's Comments: Reflections on the Craft of Clear Writing." Academy of Management Review, 37(4), 493-501.

> "Clear writing is based on clear thinking." — Robert Gunning

**Key principle:** Reading for writing craft reveals not just WHAT authors say, but HOW they think. Understanding WHY an argument is structured a particular way, WHY specific evidence is chosen, WHY sections are ordered this way — reveals deeper insights than understanding content alone.

**Application:** In the Argument Analysis annotation, occasionally note the rhetorical technique or structural choice the author is making (e.g., "作者先让步再反驳，这是一种先抑后扬的论证策略"). This builds the reader's writing craft alongside their comprehension.

---

## 7. Management Research Reading Specifics

When reading management papers (SMJ, AMJ, ASQ, MS, OS), pay special attention to:

### Theory Section
- **Construct definitions**: Are they precise? Map construct → operationalization
- **Boundary conditions**: Where does the theory claim to apply? Where does it NOT?
- **Mechanism**: What's the causal chain from X to Y? Is it specified or hand-waved?

### Methods Section
- **Identification strategy**: What provides causal leverage? (DID, IV, RDD, matching, etc.)
- **Assumptions**: What must be true for the identification to work?
- **Threats**: What are the most serious threats to causal identification?

### Results Section
- **Effect sizes**: Not just statistical significance — is the effect economically meaningful?
- **Robustness**: How sensitive are results to specification changes?
- **Heterogeneity**: Does the effect vary across subgroups?

### Discussion Section
- **Contribution framing**: What exactly is new? Validation, augmentation, or expansion?
- **Alternative explanations**: Are they addressed seriously or dismissed?
- **Generalizability**: Beyond this specific empirical context, where does this apply?

**Application:** When generating annotations for management papers, use these field-specific lenses to deepen the analysis beyond generic reading.
