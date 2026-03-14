# Project Structure

```
project-root/
├── Paper/main.tex              # Source of truth
├── Paper/sections/             # Section-level .tex files
├── Talks/                      # Beamer presentations
├── Data/raw/                   # Original data (gitignored)
├── Data/cleaned/               # Processed datasets
├── Figures/                    # Publication figures (.pdf, .png)
├── Tables/                     # Publication tables (.tex)
├── scripts/R/                  # Analysis code
├── quality_reports/plans/      # Saved plans
├── quality_reports/session_logs/ # Session logs
└── Preambles/header.tex        # Shared LaTeX headers
```

## Naming Conventions
- R scripts: `snake_case.R`
- LaTeX files: `snake_case.tex`
- Figures: descriptive names, PDF format preferred
- Plans: `YYYY-MM-DD_short-description.md`
