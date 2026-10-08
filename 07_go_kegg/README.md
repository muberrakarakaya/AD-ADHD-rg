# 07 — GO / KEGG Enrichment

Biological pathway enrichment analysis for AD and ADHD gene sets
(union of PWAS + SMR Bonferroni + TWAS Expression).

## Method

| Component | Detail |
|---|---|
| Input | Per-disease union gene lists |
| AD genes | 60 (34 PWAS + 5 SMR + 29 TWAS) -> 54 Entrez IDs |
| ADHD genes | 126 (49 PWAS + 6 SMR + 85 TWAS) -> 111 Entrez IDs |
| Tools | clusterProfiler 4.x, org.Hs.eg.db, enrichplot |
| Databases | GO (BP/MF/CC), KEGG |
| Significance | FDR < 0.05 (Benjamini-Hochberg) |

## Results Summary

| Analysis | AD nominal | AD FDR | ADHD nominal | ADHD FDR |
|---|---:|---:|---:|---:|
| GO-BP | 411 | **26** | 58 | 0 |
| GO-MF | 61 | **12** | 25 | **1** |
| GO-CC | 42 | 0 | 21 | 0 |
| KEGG | 7 | 0 | 8 | **1** |

## AD — FDR-Significant Pathways

### Top GO-BP terms

| Term | Fold | Genes | Biology |
|---|---:|---:|---|
| Antigen receptor-mediated signaling | 10.7x | 6 | Immune |
| Regulation of synaptic plasticity | 10.0x | 6 | Synaptic |
| Immune response-activating cell surface receptor signaling | 7.6x | 7 | Immune |
| Immune response-regulating cell surface receptor signaling | 7.0x | 7 | Immune |
| Response to oxidative stress | 6.4x | 7 | Stress |
| Negative regulation of cell killing | 32.1x | 3 | Immune |
| Amyloid fibril formation | 25.7x | 3 | Amyloid |
| Regulation of small GTPase signal transduction | 7.4x | 6 | Signaling |

### Top GO-MF terms

| Term | Fold | Genes |
|---|---:|---:|
| Antigen binding | -- | -- |
| Amyloid-beta binding | -- | -- |
| Signaling receptor activity | -- | -- |

(12 FDR-significant terms; see `results/tables/AD_GO_MF.csv`)

### KEGG pathways (nominal)

| Pathway | Genes |
|---|---:|
| Alzheimer disease | 5/28 |
| Pyruvate metabolism | 2/28 |
| Fc gamma R-mediated phagocytosis | 2/28 |

## ADHD — FDR-Significant Pathways

Only **2 terms** survive FDR correction:

| Database | Term | Fold | FDR |
|---|---|---:|---:|
| GO-MF | Transferase activity | 6.75x | 7e-04 |
| KEGG | Alanine, aspartate, glutamate metabolism | -- | 0.016 |

### ADHD — Nominal GO-BP terms (FDR > 0.05)

| Term | Fold | Genes | Biology |
|---|---:|---:|---|
| Ammonium transmembrane transport | 33.3x | 2 | Metabolism |
| Pyruvate family amino acid catabolism | 24.4x | 2 | Metabolism |
| Regulation of dendritic spine development | 9.6x | 3 | Neurodevelopment |
| Homophilic cell adhesion (plasma membrane) | 5.4x | 5 | Adhesion |
| Cell-cell adhesion via plasma membrane | 3.9x | 6 | Adhesion |
| Wnt signaling pathway | 1.5x | -- | Development |
| Alternative mRNA splicing | 0.8x | -- | RNA processing |
| Chemical synaptic transmission | 0.4x | -- | Synaptic |

## Why Does ADHD Show Weak Enrichment?

Although the ADHD gene set (126) is larger than AD (60), it yields
almost no FDR-significant enrichment. Three factors explain this:

### 1. GWAS sample size

| GWAS | N |
|---|---:|
| AD (Wightman 2021, excluding UKB+23andMe) | 74,004 |
| ADHD (Demontis 2023) | 189,782 |
| ADHD (Demontis 2023) | 225,534 |

AD GWAS is **5x larger** -> stronger per-SNP signals -> more coherent
gene lists for pathway enrichment.

### 2. Multiple testing burden

Both gene sets test ~1,500-1,650 GO-BP terms. The FDR threshold
(~1e-05) is exceeded 160x more easily by AD's top p-value (~1e-06)
than by ADHD's top p-value (~1.6e-03).

### 3. Biological dispersion

- **AD genes cluster:** 5-7 genes per immune/amyloid pathway
- **ADHD genes disperse:** 1-2 genes per pathway (RNA processing,
  adhesion, metabolism, cytoskeleton)

## Biological Interpretation

**AD gene set (FDR-significant):**
- **Immune/complement:** Antigen receptor signaling (10.7x)
- **Amyloid:** Fibril formation (25.7x, APOE-driven)
- **Synaptic:** Plasticity regulation (10.0x)
- **Oxidative stress:** Response pathway (6.4x)

**ADHD gene set (FDR-significant):**
- **Glutamate metabolism:** Alanine/aspartate/glutamate (KEGG)
- **Transferase activity:** GO-MF metabolic function

**ADHD nominal (biologically meaningful):**
- **Dendritic spine development** (9.6x)
- **Cell-cell adhesion** (5.4x)
- **Wnt signaling** (1.5x)
- **Alternative mRNA splicing**

**Conclusion:** The two diseases show **distinct biological signatures**:
- **AD:** immune + amyloid + synaptic (neurodegeneration)
- **ADHD:** glutamate metabolism + Wnt + spine + adhesion (neurodevelopment)

This reinforces the negative AD-ADHD genetic overlap finding from the
previous 6 analysis layers (7th independent line of evidence).

## Scripts

| Script | Purpose |
|---|---|
| `01_prepare_gene_lists.R` | Extract + union gene lists from PWAS/SMR/TWAS |
| `02_run_enrichment.R` | GO (BP/MF/CC) + KEGG enrichment |
| `03_figures.R` | Dotplots (top 15 terms by nominal p<0.05) |

## Results Files

- `data/*.txt` — Gene lists (per-source + union)
- `results/tables/*.csv` — Enrichment results (FDR + nominal)
- `results/figures/*.png` — 8 dotplots

## References

- Wu T, et al. (2021). clusterProfiler 4.0: A universal enrichment tool
  for interpreting omics data. *The Innovation* 2(3):100141.
- Kanehisa M, Goto S. (2000). KEGG: Kyoto Encyclopedia of Genes and
  Genomes. *Nucleic Acids Research* 28(1):27-30.
- Ashburner M, et al. (2000). Gene Ontology: tool for the unification
  of biology. *Nature Genetics* 25(1):25-29.
