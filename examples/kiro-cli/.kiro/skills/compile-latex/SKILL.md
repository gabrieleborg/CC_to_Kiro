---
name: compile-latex
description: Compile LaTeX documents with 3-pass XeLaTeX and BibTeX. Use when building PDF output from .tex files, running xelatex, fixing LaTeX compilation errors, or checking for overfull/underfull warnings.
---

# Compile LaTeX

## Step 1: Compile (3-pass)
```bash
cd Paper && TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode <file>.tex
BIBINPUTS=..:$BIBINPUTS bibtex <file-without-ext>
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode <file>.tex
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode <file>.tex
```

## Step 2: Check for errors
```bash
grep "^!" <file-without-ext>.log
```

## Step 3: Check for warnings
```bash
grep -cE "Overfull|Underfull" <file-without-ext>.log
```
Must return 0. Fix every warning.

## Step 4: Open PDF
```bash
open <file-without-ext>.pdf
```
