# Annotation Type Guide

Detailed specifications for each of the 9 annotation types in the deep-reading skill. Includes quality criteria, bilingual examples, when to use/skip, and common pitfalls.

---

## Overview

| # | Emoji | Chinese Label | English Label | Visibility | Generate When |
|---|-------|--------------|---------------|------------|--------------|
| 1 | 📖 | 一句话概括 | TL;DR | Always visible | Every paragraph |
| 2 | 🏷️ | 段落功能 | Structural Label | Always visible | Every paragraph |
| 3 | 📝 | 论证分析 | Argument Analysis | Always visible | Every paragraph |
| 4 | 🀄 | 段落翻译 | Translation | Collapsed | Every paragraph |
| 5 | 📚 | 前置知识 | Background Knowledge | Collapsed | When unfamiliar theory/concept referenced |
| 6 | 🔤 | 术语解释 | Glossary | Collapsed | When jargon/abbreviation appears |
| 7 | 🧮 | 公式拆解 | Formula Breakdown | Collapsed | When math notation present |
| 8 | 🔗 | 通俗类比 | Real-world Analogy | Collapsed | When abstract concept needs grounding |
| 9 | ❓ | 预判问题 | Anticipated Q&A | Collapsed | When reader likely has a question |

---

## 1. 📖 一句话概括 (TL;DR)

**Purpose:** One-sentence plain-language Chinese summary of what this paragraph communicates.

**Quality Criteria:**
- Captures the paragraph's MAIN point, not a detail
- Written in natural Chinese, not translated English
- Specific enough to be useful, concise enough to scan
- Uses bilingual key terms on first occurrence

**Examples:**

| Paper Context | Good | Bad |
|--------------|------|-----|
| Paragraph introduces the research gap | "现有文献虽然研究了团队熟悉度 (team familiarity) 对绩效的影响，但忽略了竞争对手之间的熟悉度如何改变团队内部协调" | "这段讲了文献的不足之处" |
| Paragraph presents main regression results | "主回归显示：队友共事经验每增加一个标准差，团队胜率提高4.2个百分点 (p<0.01)，且效果在高压比赛中更强" | "回归结果是显著的" |
| Paragraph defines a construct | "作者将'战略柔性' (strategic flexibility) 定义为企业在竞争环境变化时重新配置资源和调整战略方向的能力" | "这段定义了一个概念" |

**Pitfalls to avoid:**
- ❌ "这段讨论了..." / "本段分析了..." — too meta, says nothing about content
- ❌ Longer than 2 sentences — defeats the purpose of TL;DR
- ❌ Missing key numbers/findings when the paragraph presents results
- ❌ English-only without Chinese explanation

---

## 2. 🏷️ 段落功能 (Structural Label)

**Purpose:** Tag each paragraph's functional role in the paper's overall structure.

**Label Vocabulary (use exactly these):**

| Chinese | English | When to Use |
|---------|---------|-------------|
| 提出问题 | Problem Statement | Paragraph identifies the research question or puzzle |
| 文献回顾 | Literature Review | Summarizing or citing prior work |
| 理论构建 | Theory Building | Developing theoretical arguments or frameworks |
| 假设推导 | Hypothesis Development | Deriving specific testable hypotheses |
| 研究设计 | Research Design | Describing the overall empirical approach |
| 数据描述 | Data Description | Presenting data sources, sample, variables |
| 实证结果 | Empirical Results | Reporting statistical findings |
| 稳健性检验 | Robustness Check | Alternative specifications, sensitivity tests |
| 讨论 | Discussion | Interpreting results, connecting back to theory |
| 结论 | Conclusion | Summarizing contributions and implications |
| 局限性 | Limitations | Acknowledging weaknesses or boundary conditions |
| 未来研究 | Future Research | Suggesting next steps for the field |
| 贡献陈述 | Contribution Statement | Explicitly stating what the paper adds |
| 引言概览 | Introduction Overview | Opening paragraph setting the stage |
| 过渡衔接 | Transition | Bridging between sections |

**Rule:** Every paragraph gets exactly ONE label. Choose the primary function. If a paragraph serves multiple functions (e.g., presents results AND discusses them), choose the dominant one.

---

## 3. 📝 论证分析 (Argument Analysis)

**Purpose:** Analyze the paragraph's role in the paper's argumentation. Mode-specific behavior.

### Mode A (Question-driven):
- State which question(s) this paragraph addresses (if any)
- Explain HOW it addresses the question: directly answers, provides supporting evidence, offers a counterpoint, etc.
- Rate relevance: 强相关 (strongly relevant) / 相关 (relevant) / 间接相关 (indirectly relevant) / 不相关 (not relevant)

**Example (Mode A):**
```
与Q2"论文如何处理内生性"强相关。
该段描述了工具变量策略：利用版本更新 (patch changes) 的时间差异作为外生冲击。
论证逻辑：版本更新改变了竞争环境但不直接影响团队人员变动 → 满足排他性约束 (exclusion restriction)。
潜在弱点：如果版本更新导致队员被替换，则排他性约束被违反。
```

### Mode B (Logic Analysis):
- State the paragraph's role in the argument chain (using Toulmin model concepts)
- Identify the argumentation technique used
- Note logical strengths and weaknesses

**Example (Mode B):**
```
论证角色：论据支撑 (Data/Evidence)。
该段为核心论点提供实证证据，通过面板固定效应回归展示共事经验与团队协调之间的正相关关系。
论证技巧：先展示基准结果，再逐步加入控制变量，证明效果的稳健性。
逻辑评价：论证结构合理，但未讨论潜在的反向因果：团队绩效好的队伍可能更稳定，从而共事时间更长。
```

---

## 4. 🀄 段落翻译 (Translation)

**Purpose:** Full Chinese translation of the paragraph, providing a fluent reading experience for Chinese-speaking readers who want to quickly grasp the content without struggling through dense English prose.

**Trigger:** Every paragraph. Always generated but collapsed by default — the reader expands when they need help understanding the original English.

**Quality Criteria:**
- Natural, fluent Chinese — NOT word-by-word machine translation
- Preserve the academic register and logical structure of the original
- Use bilingual key terms in parentheses on first occurrence: "资源基础观 (Resource-Based View, RBV)"
- Maintain the paragraph's internal logic flow (cause→effect, claim→evidence)
- Formulas and equations: keep in original notation, explain variable names in Chinese
- Citations: keep in original format "(Author, Year)" but translate surrounding text

**Examples:**

| Original | Good Translation | Bad Translation |
|----------|-----------------|-----------------|
| "This practice does not help the science of organizations and can hinder its progress" | "这种做法不仅无助于组织科学 (organization science) 的发展，反而可能阻碍其进步" | "这种实践不帮助组织的科学并且能够阻碍它的进展" |
| "A theory is commonly defined as an analytic structure that attempts to explain a particular set of empirical phenomena" | "理论 (theory) 通常被定义为一种试图解释特定经验现象的分析结构" | "一个理论被共同定义为一个试图解释一个特殊集合的经验现象的分析结构或系统" |

**Pitfalls to avoid:**
- ❌ 逐字翻译 (word-by-word translation) — 必须意译，保证中文读起来自然流畅
- ❌ 省略原文内容 — 翻译应覆盖段落的全部内容，不能只翻大意
- ❌ 丢失学术语气 — 保持原文的正式感和学术性
- ❌ 重复 TL;DR 的内容 — TL;DR 是一句话概括，翻译是全文忠实翻译，两者完全不同

**Relationship to other annotations:**
- **TL;DR** = 一句话概括（你自己的理解）
- **Translation** = 忠实翻译（作者说了什么）
- 两者互补：先看 TL;DR 快速了解大意，不确定时展开翻译看完整中文

---

## 5. 📚 前置知识 (Background Knowledge)

**Purpose:** Supply prerequisite knowledge the reader likely needs to understand this paragraph.

**Trigger conditions (generate when):**
1. Paragraph cites a theory by name (e.g., "upper echelons theory", "resource dependence theory")
2. Paragraph references a seminal paper as foundation ("Following Barney (1991)...")
3. Paragraph uses a methodological concept requiring domain knowledge ("parallel trends assumption")
4. Paragraph invokes a cross-disciplinary framework (economics, sociology, psychology)

**Skip conditions (do NOT generate when):**
- Concept is common academic vocabulary (hypothesis, regression, p-value, sample)
- Concept was already explained in an earlier paragraph's card (say: "参见P3的前置知识")
- Paper itself defines the concept clearly in this paragraph

**Format:**
```
📚 前置知识
[Theory/Concept Name in Chinese] ([English Name, Abbreviation]):
[Originator] ([Year]) 提出。[Core idea in 1-2 sentences].
[Why it matters for understanding THIS paragraph in 1 sentence].
```

**Example:**
```
📚 前置知识
印记理论 (Imprinting Theory): Stinchcombe (1965) 最初提出，
Marquis & Tilcsik (2013) 系统化发展。核心思想是组织在创立初期
的环境条件会被"印记"到组织结构和实践中，并持续影响后续行为。
本段作者借用印记理论来解释为什么创始成员的特征对团队后续绩效
有持续影响。
```

---

## 6. 🔤 术语解释 (Glossary)

**Purpose:** Define technical jargon, abbreviations, or field-specific terms.

**Format:** `术语 (English term): 简明定义`

**Examples:**
```
🔤 术语解释
• 内生性 (endogeneity): 解释变量与误差项相关，导致OLS估计有偏。
  三大来源：遗漏变量偏误、反向因果、测量误差。
• DID (Difference-in-Differences, 双重差分法): 通过比较处理组和
  对照组在政策/事件前后的变化差异来估计因果效应的方法。
• 异质性处理效应 (heterogeneous treatment effects): 处理效应在
  不同个体/群组间存在差异，而非对所有人相同。
```

**Quality rules:**
- Define in Chinese, keep English term in parentheses
- 1-2 sentences max per term
- Group multiple terms from the same paragraph into one card
- Only define terms that a graduate student outside this subfield might not know

---

## 7. 🧮 公式拆解 (Formula Breakdown)

**Purpose:** Decompose mathematical notation into plain-language explanation.

**Format:**
```
🧮 公式拆解
公式: Y_it = α + βX_it + γZ_it + μ_i + τ_t + ε_it

逐项解读:
• Y_it — 被解释变量：第i个团队在第t期的绩效 (如胜率)
• X_it — 核心解释变量：队员共事经验的度量
• β — 核心系数：共事经验对绩效的因果效应 (我们最关心的)
• Z_it — 控制变量向量 (如团队预算、选手实力)
• μ_i — 团队固定效应：控制团队层面不随时间变化的因素
• τ_t — 时间固定效应：控制影响所有团队的时间趋势
• ε_it — 误差项

直觉理解: 这个模型在控制了团队自身特征(μ_i)和时间趋势(τ_t)之后，
看同一个团队在不同时期的共事经验变化是否导致了绩效变化。
```

**Trigger:** Any paragraph containing mathematical notation, equations, or statistical specifications.

**Quality rules:**
- Explain EVERY symbol/subscript
- End with a "直觉理解" (intuitive understanding) sentence
- If the formula is simple (e.g., just a correlation), a brief note suffices

---

## 8. 🔗 通俗类比 (Real-world Analogy)

**Purpose:** Make abstract concepts tangible through everyday analogies.

**Quality Criteria:**
- The analogy must be ACCURATE — it should capture the essential mechanism, not mislead
- Use Chinese cultural context when natural (cooking, family, school, sports)
- Explicitly state where the analogy breaks down if it's imperfect

**Examples:**

| Abstract Concept | Analogy |
|-----------------|---------|
| Parallel trends assumption (DID) | "就像两个班级在换老师之前成绩趋势一直相似，我们才能把换老师后的成绩差异归因于新老师" |
| Omitted variable bias | "就像你认为吃冰淇淋导致溺水增加，但其实是夏天这个遗漏变量同时导致了两者" |
| Resource-Based View | "企业竞争优势像独家秘方——有价值、别人没有、很难模仿、没有替代品，才能持久" |
| Selection bias in team studies | "只研究存活的创业公司来分析成功因素，就像只采访幸存者来研究战争——你漏掉了所有失败的案例" |

**Trigger:** When a paragraph introduces an abstract concept, mechanism, or theory that benefits from grounding. NOT needed for straightforward descriptive content.

**Pitfall:** ❌ Forced analogies for simple concepts ("regression is like cooking..." — no, just explain regression).

---

## 9. ❓ 预判问题 (Anticipated Q&A)

**Purpose:** Predict what question a reader would have at this point and answer it proactively.

**Quality Criteria:**
- The question must be one a REAL reader would ask (not a softball)
- The answer should be substantive, not "that's a great question"
- Focus on: confusions, missing info, logical gaps, "but what about..." reactions

**Examples:**

```
❓ 预判问题
Q: 为什么不用随机实验而要用自然实验？
A: 在管理学研究中，你不能随机把队员分配到不同团队然后看绩效——
这涉及伦理问题和实际可行性。所以研究者利用自然发生的"准随机"
事件 (如联盟规则变更迫使的人员调整) 作为外生变异来源。

Q: 这个效果量 (4.2个百分点) 在实际中算大吗？
A: 在竞技体育/电竞中，胜率提高4.2个百分点是实质性的。考虑到
职业联赛一个赛季大约打18-36场，这相当于多赢1-2场，足以影响
季后赛资格。
```

**Trigger:** When a paragraph contains:
- A methodological choice that needs justification
- A result that needs contextualization (effect size, significance)
- A claim that readers might challenge
- A gap between what's written and what readers need to understand

**Skip when:** The paragraph is purely transitional or its content is self-explanatory.

---

## General Quality Rules for All Annotations

1. **Be specific, not generic.** "这段很重要" is never acceptable.
2. **Use the paper's actual content.** Reference specific numbers, construct names, and findings.
3. **Bilingual terms on first occurrence.** After the first bilingual mention, Chinese alone is fine.
4. **Don't repeat what the left column already says.** Annotations should ADD value (context, analysis, simplification), not restate.
5. **Adapt density to paragraph complexity.** A simple transitional paragraph needs only TL;DR + label + a brief argument note. A dense methods paragraph might need 5-6 annotation types.
6. **Cross-reference earlier annotations.** If a term was defined in P3's glossary, say "参见P3" instead of re-defining.
