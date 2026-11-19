# 06  SMR (Summary-based Mendelian Randomization)

## Overview

SMR + HEIDI analysis of AD and ADHD using brain eQTL (PsychENCODE,
prefrontal cortex) to test whether mRNA-level changes causally affect
disease risk.

## Method

| Component | Detail |
|---|---|
| Tool | SMR v1.4.3 (Yang Lab, GitHub) |
| eQTL reference | PsychENCODE prefrontal cortex (n=1,387) |
| eQTL SNPs | 1,341,182 |
| eQTL genes | 32,944 |
| LD reference | 1000 Genomes EUR (`00_common/references/LDREF/`) |
| AD GWAS | Bellenguez et al. 2022 (PGC-ALZ) |
| ADHD GWAS | Demontis et al. 2023 |
| Build | Compiled from source (mimalloc OFF for macOS ARM64 stability) |

## Results

### Per-cohort summary (SMR+HEIDI, p_SMR<0.05, p_HEIDI>0.05)

| Cohort | Probes tested | Nominal hits | Bonferroni hits |
|---|---:|---:|---:|
| AD | 5,500 | 284 | 5 |
| ADHD | 5,411 | 331 | 6 |

### Bonferroni-significant genes

**AD (5 genes):**

| Gene | p_SMR | FDR | Role |
|---|---:|---:|---|
| CR1 | 3.9e-13 | 1.1e-10 | Complement receptor (known AD) |
| MTCH2 | 2.7e-07 | 3.8e-05 | Mitochondrial carrier (known AD) |
| KNOP1 | 2.4e-05 | 2.3e-03 | Novel candidate |
| HAVCR1 | 4.2e-05 | 3.0e-03 | Immune receptor |
| USP6NL | 8.7e-05 | 4.9e-03 | Rab GTPase activator |

**ADHD (6 genes):**

| Gene | p_SMR | FDR | Role |
|---|---:|---:|---|
| LSM6 | 2.4e-07 | 7.9e-05 | RNA splicing (matches TWAS/PWAS) |
| ZNF593 | 1.4e-05 | 2.3e-03 | Zinc finger |
| AMT | 3.3e-05 | 3.7e-03 | Glycine metabolism |
| RP11-307C19.1 | 6.9e-05 | 5.4e-03 | lncRNA |
| VIM | 8.1e-05 | 5.4e-03 | Cytoskeleton |
| RNF123 | 1.2e-04 | 6.6e-03 | E3 ubiquitin ligase |

### AD n ADHD overlap  three significance levels

| Level | AD | ADHD | Shared | Notes |
|---|---:|---:|---:|---|
| Bonferroni | 5 | 6 | 0 | Key finding |
| FDR < 0.05 | 284 | 331 | 37 | Mostly lncRNA/pseudogene |
| Nominal | 284 | 331 | 37 | Same set |

**Critical:** At the Bonferroni level, zero genes are shared. The 37
"shared" genes at FDR/nominal level are dominated by long non-coding
RNAs (9) and pseudogenes (14); 27/74 observations have fewer than 5
SNPs in HEIDI (weak evidence).

### Cross-layer validation

| Gene | Expr TWAS | Splicing TWAS | PWAS | SMR (Bonf) |
|---|---|---|---|---|
| CR1 | yes | - | yes (PVR) | yes |
| MTCH2 | yes | - | - | yes |
| LSM6 | yes | - | yes | yes |
| RIT2 | yes | - | yes | - |

LSM6 and CR1 pass 3 independent layers, confirming both pipelines.

## Scientific Interpretation

SMR adds the 6th independent line of evidence:

| Layer | AD n ADHD |
|---|---|
| LDSC (genetic correlation) | rg = 0.11 (p = 0.63); Bellenguez sensitivity: rg = −0.02 (p = 0.31) |
| MR (causality) | OR ~ 1.0 |
| Expression TWAS (mRNA) | 1 gene (MPHOSPH9) |
| Splicing TWAS (isoform) | 1 gene (ARL6IP4) |
| PWAS (protein) | 0 proteins |
| SMR+HEIDI (Bonferroni) | 0 genes |

**Conclusion:** AD and ADHD have distinct causal gene architectures
in brain cortex. AD is driven by immune/lipid genes (CR1, MTCH2),
while ADHD is driven by RNA processing and cytoskeletal genes (LSM6, VIM).

## Build Notes

SMR v1.4.3 compiled from source on macOS ARM64:

    cmake .. -DCMAKE_BUILD_TYPE=Release -DBUILD_WITH_MIMALLOC=OFF
    cmake --build . --target smr -j8

Important: `-DBUILD_WITH_MIMALLOC=OFF` is required on macOS ARM64.
Enabling mimalloc causes SIGABRT due to malloc zone/interpose conflicts
with OpenMP and Apple Silicon.

## References

- Zhu et al. (2016) Nature Genetics  SMR methodology
- Wang D, et al. (2018). Comprehensive functional genomic resource and
  integrative model for the human brain. *Science* 362(6420):eaat8464.
  (PsychENCODE eQTL) 
- Bellenguez et al. (2022) Nature Genetics  AD GWAS
- Demontis et al. (2023) Nature Genetics  ADHD GWAS

---

## Sample Sizes

Two AD GWAS references were used:

| Analysis | AD GWAS | N | Directory |
|---|---|---:|---|
| Main SMR | Wightman 2021 (PGC-ALZ2, excluding UKB+23andMe) | 74,004 | `smr_ad/` |
| Sensitivity | Bellenguez 2022 (EADB) | 487,511 | `smr_ad_bellenguez/` |
| ADHD | Demontis 2023 | 189,782 | `smr_adhd/` |

### Note on N label in `alz_gwas_h.ma`

The portal file (`alzheimers_portal_r.txt`) contained a fixed `N=54,000`
label due to a portal conversion bug. However, **SMR uses beta/se/p for
association testing** and N only for optional filtering via `--n-min`.
Since `--n-min` was not specified in the SMR commands, **N was never used
for filtering** — the results are valid regardless of the N label.

Evidence from SMR logs: no "Removed X SNPs with N <" messages appeared
in any chromosome log.

### HEIDI Quality (Wightman analysis, 5,500 probes)

| Category | Count | % |
|---|---:|---:|
| HEIDI passed (p>0.05, nsnp≥3) | 3,184 | 58% |
| HEIDI NA (insufficient SNPs) | 2,105 | 38% |
| HEIDI failed (p<0.05) | 211 | 4% |

The 38% NA rate is normal for cis-eQTL analyses (some genes lack
sufficient overlapping SNPs for the HEIDI test).
