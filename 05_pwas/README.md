# 05 — PWAS (Protein-Wide Association Study)

## Overview

Protein-level analysis of shared genetic signals between Alzheimer's
disease (AD) and ADHD using brain pQTL weights (Wingo et al. 2022).
Complements `02_twas` (mRNA + splicing) with post-transcriptional
regulation at the protein level.

## Method

| Component | Detail |
|---|---|
| Tool | FUSION (`FUSION.assoc_test.R`) |
| pQTL reference | Wingo et al. (2022) brain proteome, ROSMAP + Banner |
| Sex stratification | Female (2,462 proteins) + Male (1,799 proteins) |
| LD reference | `00_common/references/LDREF/` |
| AD GWAS | `alz_fusion_hm3.txt` |
| ADHD GWAS | `adhd_fusion_hm3.txt` |

## Pipeline

1. pQTL weights → `data/pQTL_weights/`
2. Environment check → `scripts/01_pwas_setup.sh`
3. FUSION PWAS → `scripts/02_run_pwas.sh` (22 chr × 2 diseases × 2 sexes)
4. Post-processing → `scripts/03_pwas_postprocessing.R`

## Results

### Significant proteins (FDR < 0.05)

| Cohort | Tested | Bonferroni | FDR |
|---|---:|---:|---:|
| AD female | 2,441 | 9 | **20** |
| ADHD female | 2,398 | 15 | **44** |
| AD male | 1,777 | 7 | **20** |
| ADHD male | 1,744 | 7 | **19** |

### AD ∩ ADHD — Cross-layer comparison

| Layer | AD hits | ADHD hits | Shared | Shared gene(s) |
|---|---:|---:|---:|---|
| **Expression TWAS** (mRNA) | 29 | 85 | **1** | `MPHOSPH9` |
| **Splicing TWAS** (isoform) | 18 | 73 | **1** | `ARL6IP4` |
| **PWAS** (protein) | 34 | 49 | **0** | — |

**Key finding:** The minimal shared signal seen at mRNA
(`MPHOSPH9`) and isoform (`ARL6IP4`) levels is **not preserved** at the
protein level. AD and ADHD converge on distinct protein architectures.

### TWAS ∩ PWAS — Within-disease validation

| Disease | Expression TWAS | PWAS | Overlap |
|---|---:|---:|---:|
| AD | 29 | 34 | **5** |
| ADHD | 85 | 49 | **11** |

**AD shared genes:** `CLPTM1`, `PVR`, `MAPT`, `ACE`, `ACADVL`

**ADHD shared genes:** `RIT2`, `LSM6`, `CISD2`, `NAT6`, `ICA1L`, `PDDC1`,
`BLOC1S2`, `PEAK1`, `GMPPB`, `EPS8L2`, `GNAZ`

This cross-layer validation strengthens confidence in the within-disease
signals: both mRNA and protein levels identify the same risk genes.

### Top AD proteins (union across sexes)

| Protein | TWAS.Z | P |
|---|---:|---:|
| PVR | -13.50 | 1.50e-41 |
| APOE | 9.58 | 9.68e-22 |
| CD2AP | 6.51 | 7.54e-11 |
| BIN1 | 5.76 | 8.62e-09 |
| CLPTM1 | -4.77 | 1.84e-06 |
| MAPT | 4.71 | 2.44e-06 |
| INPP5D | 4.59 | 4.51e-06 |
| ADAM10 | 4.46 | 8.03e-06 |

All known AD risk loci — validates the pipeline.

### Top ADHD proteins (union across sexes)

| Protein | TWAS.Z | P |
|---|---:|---:|
| PTPRF | -6.67 | 2.55e-11 |
| HYI | 5.97 | 2.44e-09 |
| LSM6 | 5.59 | 2.22e-08 |
| PPP1R16A | -5.51 | 3.58e-08 |
| GMPPB | 4.88 | 1.04e-06 |
| NAT6 | 4.71 | 2.46e-06 |
| PEAK1 | 4.67 | 2.97e-06 |
| RIT2 | 4.36 | 1.30e-05 |

### Sex-specific differences

| Disease | Female top | Male top |
|---|---|---|
| AD | PVR (immune receptor) | APOE (lipid transport) |
| ADHD | PTPRF (synaptic adhesion) | LSM6 (RNA processing) |


### Cross-layer shared genes are NOT testable at protein level

The two shared genes identified at transcript-level layers are **absent
from the brain pQTL panel**:

| Gene | Expression TWAS | Splicing TWAS | In pQTL panel? | PWAS |
|---|---|---|---|---|
| `MPHOSPH9` | AD ✅ ADHD ✅ | AD ❌ ADHD ✅ | ❌ female + male | not testable |
| `ARL6IP4`  | AD ❌ ADHD ❌ | AD ✅ ADHD ✅ | ❌ female + male | not testable |

**Interpretation:** The minimal shared signal seen at mRNA
(`MPHOSPH9`) and isoform (`ARL6IP4`) levels cannot be evaluated at the
protein level because neither protein is captured by the Wingo et al.
(2022) brain pQTL panel. The PWAS `0 shared proteins` result is therefore
a **conservative** finding: at minimum, no shared protein-level signal
exists among the ~4,200 proteins that WERE testable.

## Terminology note: gene symbols vs proteins

FUSION PWAS output uses gene symbols in the `ID` column because pQTL
weights are keyed by Ensembl gene ID. However, each `ID` represents the
**protein product** of that gene:

- `ENSG00000073008.PVR` → the **PVR protein** (not just the gene)
- `ENSG00000186868.MAPT` → the **Tau protein** (MAPT gene product)

This is why PWAS results are reported as **protein-level signals**, while
Expression TWAS results are reported as **mRNA-level signals** and
Splicing TWAS results as **isoform-level signals** — even though all
three use the same gene symbol in their output.

### Molecular layer per analysis

| Layer | What is measured | Output ID |
|---|---|---|
| Expression TWAS | mRNA abundance | Gene symbol (e.g. `PVR`) |
| Splicing TWAS | Isoform ratio | Gene symbol (e.g. `PVR`) |
| **PWAS** | **Protein abundance** | `ENSG...GENE` (e.g. `ENSG00000073008.PVR`) |

### What does "TWAS ∩ PWAS overlap" mean?

When both layers show significance for the same gene, this indicates the
genetic association is **conserved from transcription to translation** —
i.e., the mRNA-level signal is not lost post-transcriptionally.

| Gene | Protein (UniProt) | TWAS (mRNA) | PWAS (protein) | Meaning |
|---|---|---|---|---|
| `PVR` | P30536 | ✅ | ✅ | Signal conserved to protein |
| `MAPT` | P10636 | ✅ | ✅ | Tau protein confirmed |
| `CLPTM1` | O96005 | ✅ | ✅ | APOE region, conserved |
| `ACE` | P12821 | ✅ | ✅ | Angiotensin-converting enzyme |
| `ACADVL` | P49748 | ✅ | ✅ | Mitochondrial FAO enzyme |

This cross-layer validation strengthens confidence: the AD risk genes
identified at mRNA level are **not artefacts** — they are confirmed at
the protein level.

---

## Scientific Interpretation

PWAS adds a **5th independent line of evidence** for the negative result:

| Layer | AD ∩ ADHD |
|---|---|
| LDSC (genetic correlation) | rg = 0.11 (p = 0.63); Bellenguez sensitivity: rg = −0.02 (p = 0.31) |
| MR (causality) | OR ≈ 1.0 |
| Expression TWAS (mRNA) | 1 gene (MPHOSPH9) |
| Splicing TWAS (isoform) | 1 gene (ARL6IP4) |
| **PWAS (protein)** | **0 proteins** |

The two shared genes (`MPHOSPH9`, `ARL6IP4`) are distinct between layers —
there is no convergence even at the mRNA/isoform level. At the protein
level, no shared signal remains.

**Conclusion:** AD and ADHD have distinct molecular architectures at
genetic, mRNA, isoform, and protein levels. AD is characterized by
immune/lipid pathways (APOE, PVR, CR1, MAPT), while ADHD is characterized
by RNA processing and synaptic adhesion (LSM6, RIT2, PTPRF).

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
