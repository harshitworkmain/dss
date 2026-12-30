# VITAL Vietnam — Schema

**File:** `data/raw/vital/OUCRU_dengue_shock.xlsx`  
**Sheet:** `Sheet1`  
**Shape:** 4,131 rows × 12 columns  
**DOI:** [10.5287/bodleian:gAzqvApA4](https://doi.org/10.5287/bodleian:gAzqvApA4)

---

## Columns

| Column | Type | Description | Tier | Missing (n) |
|--------|------|-------------|------|-------------|
| `day_of_illness` | int | Day of illness at hospitalization (0–5) | 1 | 0 |
| `age` | float | Age in years | 1 | 61 (1.5%) |
| `sex` | int | 0 = female, 1 = male (verify in EDA) | 1 | 0 |
| `weight` | float | Weight in kg | 1 | 7 (0.2%) |
| `hctmin` | float | Minimum haematocrit (%) in first 48h pre-DSS | 1 | 6 |
| `hctmedian` | float | Median haematocrit (%) in window | 1 | 6 |
| `hctmax` | float | Maximum haematocrit (%) in window | 1 | 6 |
| `pltmin` | float | Minimum platelet count (/µL) in window | 1 | 6 |
| `pltmedian` | float | Median platelet count in window | 1 | 6 |
| `pltmax` | float | Maximum platelet count in window | 1 | 6 |
| `Shock` | int | **Outcome:** 1 = DSS onset, 0 = no DSS | label | 0 |
| `study` | str | Sub-study ID: S1, S2, S3, S4, S5 | meta | 0 |

---

## Sub-study counts

| study | n | DSS (Shock=1) | DSS rate |
|-------|---|---------------|----------|
| S1 | 2,615 | — | — |
| S4 | 940 | — | — |
| S5 | 456 | — | — |
| S2 | 73 | 3 | 4.1% |
| S3 | 47 | — | — |
| **Total** | **4,131** | **222** | **5.37%** |

---

## Summary statistics (non-null)

| Variable | mean | std | min | max |
|----------|------|-----|-----|-----|
| day_of_illness | 3.11 | 1.13 | 0 | 5 |
| age | 12.73 | 6.01 | 1.07 | 45 |
| weight | 36.95 | 12.77 | 7.3 | 91 |
| hctmin | 37.60 | 3.77 | 21.4 | 50.9 |
| hctmax | 42.49 | 5.13 | 24.8 | 64.0 |
| pltmin | 97,484 | 64,625 | 6,000 | 576,000 |
| pltmax | 167,959 | 72,089 | 9,000 | 779,000 |

---

## Notes for modeling (M2/M3)

1. Hct/platelet columns are **already aggregated indices** — align with VITAL CDSS paper predictors; no raw time-series in this file.
2. Derive `hct_delta = hctmax - hctmin`, `plt_drop = pltmax - pltmin`, `hct_rise_pct = (hctmax - hctmin) / hctmin` for extended features.
3. **Absent columns:** AST, ALT, albumin, APTT, fibrinogen, WBC, vitals (BP, pulse), serology.
4. ORA description mentions DSS "on or after 48 hours of admission" — features are computed in a pre-DSS window per paper methods.

---

## Changelog

| Date | Author | Change |
|------|--------|--------|
| 2025-06-24 | Opus M1 | Initial schema from downloaded xlsx |
