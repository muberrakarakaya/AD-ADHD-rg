# Contributing Guidelines

## Team

- Müberra Karakaya
- Ebrar Kocaman
- Yaren Berin Dinç
- Hüseyin Gedik

## Branch Strategy

| Branch | Purpose |
|---|---|
| `main` | Stable, release-ready code - no direct pushes |
| `develop` | Active development |
| `feature/*` | New features |
| `fix/*` | Bug fixes |
| `docs/*` | Documentation updates |
| `data/*` | Data preparation changes |

## Daily Workflow

1. **Update develop:** `git checkout develop && git pull`
2. **Create branch:** `git checkout -b feature/your-feature`
3. **Work and commit:**
   ```bash
   git add .
   git commit -m "feat(scope): short message"
   ```
4. **Push:** `git push origin feature/your-feature`
5. **Open Pull Request on GitHub** (target: `develop`)
6. **At least 1 review required** before merge
7. **Squash and merge** for clean history

## Commit Message Convention

Format: `<type>(<scope>): <subject>`

| Type | Use |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `docs` | Documentation |
| `data` | Data preparation |
| `refactor` | Code improvement |
| `chore` | Maintenance (gitignore, cleanup) |
| `test` | Adding or fixing tests |

**Examples:**
```
feat(ldsc): add AD-ADHD genetic correlation pipeline
fix(twas): resolve Turkish locale awk issue
docs(readme): update with TWAS results
chore(gitignore): exclude .dat intermediate files
```

## Pull Request Rules

- **Small PRs preferred** (< 300 lines changed)
- PR description should state **what, why, how**
- Reference related issues: `Closes #12`
- **All PRs require at least 1 approval** before merge

## Code Standards

- **R:** Tidyverse style guide
- **Python:** PEP8
- **Bash:** Start scripts with `set -e`
- Comments in English; variable names in English
- File names use `snake_case` (e.g., `01_data_prep.sh`)

## Directory Conventions

- Each analysis in its own numbered folder (`01_ldsc/`, `02_twas/`)
- Scripts numbered by execution order (`01_`, `02_`, ...)
- Results and figures stored within each analysis folder
- Intermediate files (`.dat`, `.rds`) in `.gitignore`

## Testing Before Push

```bash
# Scripts run without errors
Rscript -e "parse('script.R')"

# Git status is clean
git status

# No large files staged
git diff --cached --stat | tail -5
```

## Contact

- **Daily questions:** [Slack/WhatsApp group]
- **Code discussions:** GitHub Issues
- **Weekly meeting:** [day/time]

---

*Last updated: 2026-09-14*
