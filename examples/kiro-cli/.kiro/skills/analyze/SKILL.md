---
name: analyze
description: Run end-to-end data analysis including data loading, main specification, robustness checks, and publication-ready output. Use when asked to analyze data, run regressions, create tables, or generate figures from datasets.
---

# Analyze

Run end-to-end data analysis.

## Workflow

### Step 1: Context Gathering
1. Read strategy memo in quality_reports/ if it exists
2. Check steering files for language preference
3. Scan existing scripts in scripts/ for patterns

### Step 2: Main Analysis
- Stage 0: Data loading
- Stage 1: Main specification
- Stage 2: Robustness checks
- Stage 3: Publication-ready output (tables to Tables/, figures to Figures/)

### Step 3: Code Review
Review the analysis code for:
- Strategic alignment with the strategy memo
- Code structure and reproducibility
- Figure and table quality
- Missing robustness checks

### Step 4: Fix Issues
If review finds Critical/Major issues, fix and re-review (max 3 rounds).

### Step 5: Present Results
1. Results summary with key estimates
2. Scripts created with paths
3. Output files in Tables/ and Figures/
4. Review score
