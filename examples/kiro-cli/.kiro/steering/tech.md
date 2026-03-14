# Technical Context

## Build Commands

### Paper compilation (3-pass, XeLaTeX only)
```bash
cd Paper && TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
BIBINPUTS=..:$BIBINPUTS bibtex main
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
```

## Language Preferences
- Primary: R (tidyverse style)
- Secondary: Python (matplotlib for figures)
- LaTeX: XeLaTeX only (never pdflatex)

## Tools
- Git for version control
- GitHub CLI (gh) for PRs
- R with tidyverse, fixest, did, ggplot2
- Python with matplotlib for figure generation
