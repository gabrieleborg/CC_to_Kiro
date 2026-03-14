---
name: compile-latex
description: Compile LaTeX documents with 3-pass XeLaTeX + BibTeX
allowed-tools: ["Bash(xelatex*)", "Bash(bibtex*)", "Read", "Write", "Edit"]
argument-hint: "[file.tex]"
---

# Compile LaTeX

## Step 1: Compile (3-pass)
```bash
cd Paper && TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode $ARGUMENTS
BIBINPUTS=..:$BIBINPUTS bibtex $(basename $ARGUMENTS .tex)
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode $ARGUMENTS
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode $ARGUMENTS
```

## Step 2: Check for errors
```bash
grep "^!" $(basename $ARGUMENTS .tex).log
```

## Step 3: Check for warnings
```bash
grep -cE "Overfull|Underfull" $(basename $ARGUMENTS .tex).log
```
Must return 0. Fix every warning.

## Step 4: Open PDF
```bash
open $(basename $ARGUMENTS .tex).pdf
```
