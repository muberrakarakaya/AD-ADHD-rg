# Contributing Guidelines

## Team
- Müberra Karakaya (@github_username) - Project lead
- [Co-author 1] (@github_username) - Biostatistics
- [Co-author 2] (@github_username) - Data analysis

## Branch Strategy
- main      - stable, release-ready (no direct pushes)
- develop   - active development
- feature/* - new features
- fix/*     - bug fixes

## Daily Workflow
1. Update develop: git checkout develop && git pull
2. Create branch: git checkout -b feature/your-feature
3. Work and commit: git commit -m "feat(scope): message"
4. Push: git push origin feature/your-feature
5. Open Pull Request on GitHub (target: develop)
6. At least 1 review required before merge

## Commit Message Convention
Format: type(scope): subject

| Type     | Use |
|----------|-----|
| feat     | New feature |
| fix      | Bug fix |
| docs     | Documentation |
| data     | Data preparation |
| refactor | Code improvement |

## Contact
- Code discussions: GitHub Issues
- Weekly meeting: [day/time]
