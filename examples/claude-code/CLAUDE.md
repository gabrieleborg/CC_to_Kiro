# CLAUDE.MD — Research Project Example

**Project:** Effect of Minimum Wage on Employment
**Institution:** Example University
**Branch:** main

---

## Core Principles

- **Plan first** — enter plan mode before non-trivial tasks; save plans to `quality_reports/plans/`
- **Verify after** — compile and confirm output at the end of every task
- **Single source of truth** — Paper `main.tex` is authoritative
- **Quality gates** — nothing ships below 80/100

---

## Folder Structure

```
project-root/
├── CLAUDE.MD
├── Paper/main.tex              # Source of truth
├── Paper/sections/             # Section-level .tex files
├── Talks/                      # Beamer presentations
├── Data/raw/                   # Original data (gitignored)
├── Data/cleaned/               # Processed datasets
├── Figures/                    # Publication figures
├── Tables/                     # Publication tables
├── scripts/R/                  # Analysis code
├── quality_reports/            # Plans, session logs
└── Preambles/header.tex        # Shared LaTeX headers
```

---

## Commands

```bash
# Paper compilation (3-pass, XeLaTeX only)
cd Paper && TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
BIBINPUTS=..:$BIBINPUTS bibtex main
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
```

---

## Quality Thresholds

| Score | Gate   |
|-------|--------|
| 80    | Commit |
| 90    | PR     |
| 95    | Submit |

---

## Skills Reference

| Command | What It Does |
|---------|-------------|
| `/compile-latex [file]` | 3-pass XeLaTeX + BibTeX |
| `/analyze [dataset]` | End-to-end data analysis |
