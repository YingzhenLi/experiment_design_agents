# Math Conventions

Standards for notation, proof format, and mathematical writing across the Math team. All math specialists must follow these conventions. Math lead may update as needed.

**Last Updated:** [YYYY-MM-DD]
**Managed by:** math_lead

---

## Notation

### Variables & Parameters
- **Scalars:** lowercase italic Latin or Greek letters ($x$, $\alpha$, $\theta$)
- **Vectors:** lowercase bold ($\mathbf{x}$, $\boldsymbol{\mu}$)
- **Matrices:** uppercase bold ($\mathbf{A}$, $\mathbf{X}$)
- **Sets:** uppercase calligraphic ($\mathcal{X}$, $\mathcal{D}$)
- **Random variables:** uppercase italic ($X$, $Y$)
- **Distributions:** named with parameters ($\mathcal{N}(\mu, \sigma^2)$, $\text{Bernoulli}(p)$)
- **Operators:** upright text ($\operatorname{argmin}$, $\operatorname{tr}$, $\mathbb{E}$, $\mathbb{P}$)
- **Norms:** double bars ($\| \mathbf{x} \|_2$)

### Numbering
- **Theorems, Lemmas, Propositions:** Sequential numbering within the document (Theorem 1, Lemma 2, Proposition 3). Reset per section only if the document has >50 results.
- **Equations:** Sequential numbering. Only number equations that are referenced. Use `\label{}` and `\ref{}` for cross-references.

### Common Symbols
| Symbol | Meaning |
|--------|---------|
| $\mathbb{R}^n$ | $n$-dimensional real vector space |
| $\mathbb{E}[\cdot]$ | Expectation |
| $\mathbb{P}(\cdot)$ | Probability |
| $\nabla$ | Gradient |
| $\partial$ | Partial derivative |
| $\propto$ | Proportional to |
| $\sim$ | Distributed as |
| $\approx$ | Approximately equal |
| $:=$ | Defined as |

## Proof Format

### Structure
```
**Theorem N.** [Statement in italics]

*Proof.* [Body of proof]

[Each step numbered or clearly separated]

[Final line: conclusion + QED symbol] ∎
```

### Requirements
- State all assumptions before the proof begins
- Number significant steps for reference
- Mark any step that uses an external result with a citation
- Use `[VERIFY]` tag on any step the author wants the proof checker to prioritise
- End every proof with ∎ (QED symbol)

### Proof Strategies
Document the proof strategy at the start (e.g., "We prove this by induction on $n$", "We proceed by contradiction").

## Style

- **Tone:** Academic formal, third person. "We show that..." or "It follows that..."
- **Abbreviations:** Define on first use. Common abbreviations (i.e., e.g., etc.) are acceptable without definition.
- **LaTeX packages:** `amsmath`, `amssymb`, `amsthm`, `mathtools` (standard).
- **Inline vs. display math:** Use inline ($...$) for short expressions in text. Use display ($$...$$) for any expression longer than ~30 characters or any equation that will be referenced.

---

## Changelog

| Date | Change |
|------|--------|
| [YYYY-MM-DD] | Initial conventions established with standard mathematical notation |
