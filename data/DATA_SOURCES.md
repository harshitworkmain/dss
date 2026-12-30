# Data Sources

Download instructions and checksums for public datasets used in this project.

---

## VITAL Vietnam (primary — Module M1)

| Field | Value |
|-------|-------|
| **File** | `data/raw/vital/OUCRU_dengue_shock.xlsx` |
| **DOI** | [10.5287/bodleian:gAzqvApA4](https://doi.org/10.5287/bodleian:gAzqvApA4) |
| **Title** | Dataset of confirmed HTD HCMC Dengue patients |
| **Publisher** | Oxford University Research Archive (ORA) |
| **n** | 4,131 patients |
| **DSS events** | 222 (5.37%) — column `Shock` (0/1) |
| **Temporal coverage** | 1999–2016 |
| **SHA-256** | `dadc5d54f482883306e8014f696ee2abe81d9c9baa699adc16489aa1336b4f3e` |

### Download

```bash
curl -sL -o data/raw/vital/OUCRU_dengue_shock.xlsx \
  "https://ora.ox.ac.uk/objects/uuid:ff48c317-eefd-428c-9290-5f72e9d0630b/files/rd217qp97z"
```

Or visit: https://doi.org/10.5287/bodleian:gAzqvApA4

### Citation

Lam PK et al. PLOS Digital Health 2022 (VITAL CDSS). Data deposited by Kestelyn, E., University of Oxford ORA, 2021.

---

## Lam pediatric cohort (secondary / external validation)

| Field | Value |
|-------|-------|
| **File** | `data/raw/lam/S2_Appendix.xlsx` (ZIP containing CSVs) |
| **Source** | PLOS NTD 2017 supplementary [S2 Appendix](https://journals.plos.org/plosntds/article/file?type=supplementary&id=10.1371/journal.pntd.0005498.s003) |
| **Paper** | Lam PK et al. *PLOS Negl Trop Dis* 2017 — [doi:10.1371/journal.pntd.0005498](https://doi.org/10.1371/journal.pntd.0005498) |
| **n** | 2,301 children (baseline.csv) |
| **DSS events** | 143 (6.2%) — column `shock` (Yes/No) |
| **SHA-256 (zip)** | Run `sha256sum data/raw/lam/S2_Appendix.xlsx` after download |

### Download

```bash
curl -sL -o data/raw/lam/S2_Appendix.xlsx \
  "https://journals.plos.org/plosntds/article/file?type=supplementary&id=10.1371/journal.pntd.0005498.s003"
cd data/raw/lam && unzip -o S2_Appendix.xlsx baseline.csv plt.csv baseline_description.txt plt_description.txt
```

### Extracted files

| File | Rows | Description |
|------|------|-------------|
| `baseline.csv` | 2,301 | One row per patient; outcome `shock` |
| `plt.csv` | 2,590 | Longitudinal platelet measurements |

---

## Relationship between VITAL and Lam

**Not duplicate datasets.** VITAL aggregates 5 substudies (S1–S5) with **pre-computed** Hct/platelet min/median/max over first 48h. Lam provides **patient-level baseline + derived extrema** for a single pediatric cohort (2001–2009). Only 73 VITAL rows are tagged `study=S2`; Lam has 2,301 patients — different granularity and pooling.

See [docs/data/coverage-report.md](../docs/data/coverage-report.md).

---

## Changelog

| Date | Change |
|------|--------|
| 2025-06-24 | Initial download (M1); checksums recorded |
