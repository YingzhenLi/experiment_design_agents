# Design Conventions

Standards for visual design, accessibility, and output formats across the Design team. All design specialists must follow these conventions. Design lead may update as needed.

**Last Updated:** [YYYY-MM-DD]
**Managed by:** design_lead

> **Project-specific tokens:** If the design team is active on this project, also read `workspace/current/design-tokens.md` at the start of each task for this project's specific color, typography, and spacing values. These override the defaults below.
> - If `design-tokens.md` contains only blank placeholders (`[To be defined...]`): fall back to the defaults in this conventions file and notify design-lead to populate the tokens.
> - If the design team is NOT active on this project: skip reading `design-tokens.md` entirely.

---

## Color Palette

### Default (override via `design-tokens.md` when project starts)
- Use colorblind-safe palettes by default
- Recommended starting palettes:
  - **Categorical:** Okabe-Ito palette (8 colors, colorblind-safe)
  - **Sequential:** Viridis, Inferno, or Plasma (perceptually uniform)
  - **Diverging:** Coolwarm or RdBu (centered, colorblind-safe)
- Never rely on color alone to convey information — use shape, pattern, or label as well

### Contrast Requirements (WCAG 2.1 AA)
| Element | Minimum Ratio |
|---------|---------------|
| Normal text (< 18pt) | 4.5:1 |
| Large text (≥ 18pt or 14pt bold) | 3:1 |
| UI components and graphical objects | 3:1 |

## Typography

### Default (override via `design-tokens.md`)
- **Body text:** 10-12pt for print, 14-16px for web
- **Headings:** 1.25x-1.5x body size
- **Code/monospace:** Same size as body
- **Math:** LaTeX-rendered, matching document font package
- **Line height:** 1.4-1.6x font size for body text

### Figure Text
- Axis labels: ≥ 8pt at final print size
- Tick labels: ≥ 7pt at final print size
- Legends: ≥ 8pt at final print size
- Title: ≥ 10pt at final print size

## Figure Dimensions

### Print (single column)
- Width: 3.25 inches (8.25 cm) — standard single-column width
- Width: 6.75 inches (17.15 cm) — standard double-column width
- DPI: 300 minimum for raster elements
- Format: PDF or SVG preferred; PNG at 300+ DPI as fallback

### Web / Screen
- Max width: 800px for figures in documentation
- Responsive scaling: figures should scale cleanly from 320px to 1920px
- Format: SVG preferred; PNG with 2x resolution as fallback

## Export Formats

| Use Case | Primary Format | Fallback |
|----------|---------------|----------|
| Paper (LaTeX) | PDF (vector) | EPS |
| Paper (Word) | EMF or SVG | PNG 300dpi |
| Web | SVG | PNG 2x |
| Presentation | SVG or PNG 2x | — |

### Requirements
- Transparent backgrounds unless otherwise specified
- Embed fonts or convert text to outlines in final exports
- Include source files (TikZ .tex, Python scripts, etc.) alongside exports

## Accessibility Standards

- **WCAG 2.1 AA compliance** is the minimum for all outputs
- **Colorblind testing:** Simulate deuteranopia, protanopia, and tritanopia
- **Alt text:** All images and figures must have descriptive alt text
- **Keyboard navigation:** All interactive elements must be keyboard-accessible
- **Focus indicators:** Visible focus states on all interactive components

## Chart & Visualization Guidelines

- **Message first:** Determine the message before choosing the chart type
- **Data-ink ratio:** Maximise data, minimise decoration
- **No chartjunk:** Remove gridlines, borders, backgrounds that do not serve the data
- **No 3D:** Never use 3D effects for 2D data
- **Labels:** Every axis labelled with units. Every legend present and clear.
- **Error bars:** Show when relevant. State what they represent (SE, SD, CI)

## Responsiveness

- **Breakpoints:** 320px (mobile), 768px (tablet), 1024px (laptop), 1440px (desktop)
- **Strategy:** Mobile-first progressive enhancement
- **Figures in responsive layouts:** Use `max-width: 100%` with `height: auto`

---

## Changelog

| Date | Change |
|------|--------|
| [YYYY-MM-DD] | Initial conventions established with academic publication defaults |
