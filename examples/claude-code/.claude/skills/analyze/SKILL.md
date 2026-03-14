---
name: analyze
description: End-to-end data analysis dispatching Coder for implementation and coder-critic for review.
disable-model-invocation: true
argument-hint: "[dataset path or goal]"
allowed-tools: ["Read", "Grep", "Glob", "Write", "Edit", "Bash", "Task"]
---

# Analyze

Run end-to-end data analysis.

## Workflow

### Step 1: Context Gathering
1. Read strategy memo in quality_reports/ if it exists
2. Check CLAUDE.md for language preference
3. Scan existing scripts in scripts/ for patterns

### Step 2: Main Analysis
- Stage 0: Data loading
- Stage 1: Main specification
- Stage 2: Robustness checks
- Stage 3: Publication-ready output (tables to Tables/, figures to Figures/)

### Step 3: Code Review
Dispatch coder-critic for full review (all 12 categories).

### Step 4: Fix Issues
If coder-critic finds Critical/Major issues, re-run (max 3 rounds).

### Step 5: Present Results
1. Results summary with key estimates
2. Scripts created with paths
3. Output files in Tables/ and Figures/
4. Code review score
