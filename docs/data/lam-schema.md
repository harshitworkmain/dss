# Lam Pediatric Cohort — Schema

**Source:** PLOS NTD 2017 S2 Appendix — [doi:10.1371/journal.pntd.0005498](https://doi.org/10.1371/journal.pntd.0005498)  
**Archive:** `data/raw/lam/S2_Appendix.xlsx` (ZIP) → extracted CSVs

---

## baseline.csv

**Shape:** 2,301 rows × 27 columns  
**Population:** Vietnamese children aged 5–15, hospitalized 2001–2009, days 1–4 of illness

| Column | Description | Tier |
|--------|-------------|------|
| `st_no` | Patient study number (ID) | meta |
| `age` | Age (years) | 1 |
| `sex` | Female / Male | 1 |
| `wt` | Weight (kg) | 1 |
| `day_ill` | Day of illness at enrolment | 1 |
| `his_tired` | History of tiredness (Yes/No) | 2 |
| `his_vomit` | History of vomiting (Yes/No) | 2 |
| `ttest` | **Tourniquet test** (Positive/Equivocal/Negative) | 3 |
| `temp` | Temperature (°C) | 2 |
| `pulse` | Pulse rate | 2 |
| `sys_bp` | Systolic BP (mmHg) | 2 |
| `mucosal_bleed` | Mucosal bleeding (Yes/No) | 2 |
| `abdominal_pain` | Abdominal pain (Yes/No) | 2 |
| `liver` | Liver size (cm) | 2 |
| `hct_bsl` | Haematocrit at enrolment (%) | 1 |
| `plt_bsl` | Platelet count at enrolment | 1 |
| `serotype2` | DENV serotype (PCR) | 2 |
| `serology` | Primary/secondary dengue (ELISA) | 2 |
| `to_PICU` | Referred to PICU (Yes/No) | 2 |
| `shock` | **Outcome:** DSS (Yes/No) | label |
| `doi_shock` | Day of illness at shock | meta |
| `bleed_hos` | Bleeding during hospitalization | 2 |
| `minPLT_3to8` | Platelet nadir (days 3–8) | 1 |
| `dminPLT_3to8` | Day of platelet nadir | 1 |
| `maxHCT_3to8` | Maximum Hct (days 3–8) | 1 |
| `dmaxHCT_3to8` | Day of maximum Hct | 1 |
| `maxhemo_3to8` | Overall haemoconcentration (%) | 1 |

**DSS rate:** 143 / 2,301 = **6.21%** (`shock == Yes`)

---

## plt.csv

**Shape:** 2,590 rows × 11 columns (longitudinal platelet data)

Key columns: `st_no`, `doi_info`, `plt`, plus enrolment covariates repeated per row.

Use for time-series prototyping in Phase B (M5).

---

## Comparison to VITAL aggregated file

| Aspect | VITAL xlsx | Lam baseline |
|--------|------------|--------------|
| n | 4,131 | 2,301 |
| Age range | 1–45 (adult + peds) | Pediatric cohort |
| Hct/platelets | min/median/max (48h window) | baseline + days 3–8 extrema |
| Outcome | `Shock` 0/1 | `shock` Yes/No |
| Extra clinical | None | tourniquet, vitals, warning signs |
| Overlap | study=S2 has 73 rows only | Full 2301 distinct cohort |

**Conclusion:** Lam is suitable for **external validation** and rich feature experiments, not row-level merge with VITAL.

---

## Changelog

| Date | Author | Change |
|------|--------|--------|
| 2025-06-24 | Opus M1 | Schema from extracted S2 Appendix |
