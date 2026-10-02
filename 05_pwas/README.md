# 05 — PWAS (Protein-Wide Association Study)

## Overview

Protein-level analysis of shared genetic signals between Alzheimer's
disease (AD) and ADHD using brain pQTL weights (Wingo et al. 2022).

## Method

| Component | Detail |
|---|---|
| Tool | FUSION (`FUSION.assoc_test.R`) |
| pQTL reference | Wingo et al. (2022) brain proteome, ROSMAP + Banner |
| Sex stratification | Female (2,462 proteins) + Male (1,799 proteins) |
| LD reference | `00_common/references/LDREF/` |

## Results

### Significant proteins (FDR < 0.05)

| Cohort | Tested | Bonferroni | FDR |
|---|---:|---:|---:|
| AD female | 2,441 | 9 | 20 |
| ADHD female | 2,398 | 15 | 44 |
| AD male | 1,777 | 7 | 20 |
| ADHD male | 1,744 | 7 | 19 |

### AD ∩ ADHD shared proteins

**0 shared proteins** across all comparisons (FDR < 0.05).

### TWAS vs PWAS validation

| Disease | TWAS | PWAS | Overlap |
|---|---:|---:|---:|
| AD | 29 | 34 | 5 |
| ADHD | 85 | 49 | 11 |

**AD shared:** CLPTM1, PVR, MAPT, ACE, ACADVL
**ADHD shared:** RIT2, LSM6, CISD2, NAT6, ICA1L, PDDC1, BLOC1S2, PEAK1, GMPPB, EPS8L2, GNAZ

### Interpretation

PWAS adds a 4th independent line of evidence:

| Layer | Result |
|---|---|
| LDSC | rg = 0.03 (p=0.53) |
| MR | OR ≈ 1.0 |
| TWAS | 0 shared genes |
| **PWAS** | **0 shared proteins** |

AD and ADHD have distinct molecular architectures at both mRNA and
protein levels.

## Scripts

| Script | Purpose |
|---|---|
| `01_pwas_setup.sh` | Environment verification |
| `02_run_pwas.sh` | FUSION PWAS (22 chr × 2 diseases × 2 sexes) |
| `03_pwas_postprocessing.R` | Bonferroni/FDR + overlap + Manhattan |
| `test_pipeline.sh` | eQTL smoke test |
| `test_pwas_pqtl.sh` | pQTL smoke test (chr1, female) |

## References

- Wingo et al. (2022) — *Nature Genetics* — Brain pQTL (Synapse: `syn51150434`)
- Gusev et al. (2016) — *Nature Genetics* — FUSION software
