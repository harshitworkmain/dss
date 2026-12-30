# Clinical Modality Coverage Report

Maps public dataset columns to the [clinical modality map](../research/clinical-modality-map.md) tiers.

**Audit date:** 2025-06-24 (Module M1)

---

## Executive summary

| Dataset | n | DSS label | Tier 1 coverage | Tier 2 | Tier 3 |
|---------|---|-----------|-----------------|--------|--------|
| **VITAL Vietnam** | 4,131 | ✅ 5.37% | **~55%** of target inputs | Low | None |
| **Lam baseline** | 2,301 | ✅ 6.21% | **~65%** | Moderate (vitals, serology, warning signs) | Tourniquet test ✅ |

**Primary modeling dataset:** VITAL (matches VITAL CDSS paper feature structure).  
**Secondary:** Lam for external validation and extended clinical features.

---

## VITAL — modality checklist

### Category 1: Blood reports

| Clinical input | Present? | Column(s) |
|----------------|----------|-----------|
| Hct kinetics | ✅ Partial | `hctmin`, `hctmedian`, `hctmax` (48h aggregates) |
| Platelet kinetics | ✅ Partial | `pltmin`, `pltmedian`, `pltmax` |
| WBC | ❌ | — |
| Albumin | ❌ | — |
| AST/ALT | ❌ | — |
| Coagulation (PT/APTT/fibrinogen) | ❌ | — |
| NS1 / RT-PCR / IgM/IgG | ❌ | — |
| ABG / lactate | ❌ | — |

### Category 2: Scans

| Input | Present? |
|-------|----------|
| Ultrasound | ❌ |
| CXR | ❌ |
| CT/MRI | ❌ |

### Category 3: Procedures

| Input | Present? |
|-------|----------|
| BP / pulse pressure | ❌ |
| SpO₂ / PPG | ❌ |
| Tourniquet test | ❌ |
| Urine output / fluid balance | ❌ |

### Demographics (Tier 1)

| Input | Present? | Column |
|-------|----------|--------|
| Age | ✅ | `age` |
| Sex | ✅ | `sex` |
| Weight | ✅ | `weight` |
| Day of illness | ✅ | `day_of_illness` |

---

## Lam — modality checklist (additional value)

| Clinical input | Present? | Column |
|----------------|----------|--------|
| Tourniquet test | ✅ | `ttest` |
| Systolic BP | ✅ | `sys_bp` (no diastolic → no pulse pressure) |
| Pulse | ✅ | `pulse` |
| Warning signs | ✅ | `his_vomit`, `abdominal_pain`, `mucosal_bleed`, `liver` |
| Serotype / serology | ✅ | `serotype2`, `serology` |
| Hct/platelet extrema days 3–8 | ✅ | `maxHCT_3to8`, `minPLT_3to8`, `maxhemo_3to8` |

---

## Open questions — resolved

| Question | Answer |
|----------|--------|
| VITAL vs Lam overlap? | **Distinct.** VITAL pools 5 studies (4,131); Lam is 2,301 pediatric cohort. Not row-mergeable. |
| Serial Hct/platelet column names? | VITAL: `hctmin/median/max`, `pltmin/median/max` |
| Day of illness & weight in VITAL? | **Yes** — `day_of_illness`, `weight` |
| Lam download link? | PLOS S2 Appendix s003 (ZIP with CSVs) |

---

## Implications for M2/M3

1. **Baseline reproduction (M3):** Use VITAL columns exactly as paper — demographics + Hct/platelet indices; target AUROC 0.82.
2. **Extended features:** Derive `hct_delta`, `hct_rise_pct`, `plt_drop`, `platelet_low` from aggregates.
3. **External validation (M5):** Train on VITAL, test feature-compatible subset on Lam (map `wt`→weight, `day_ill`→day_of_illness, encode `shock`).
4. **Novel features (M5):** Lam enables tourniquet + warning sign ablation studies.

---

## Tier coverage score

```
VITAL Tier 1 available:  7/13 blood/procedure targets  (54%)
VITAL Tier 2 available:  0/6
VITAL Tier 3 available:  0/5

Lam Tier 1 (extra):      baseline Hct/plt + extrema
Lam Tier 2:                vitals, serology, warning signs
Lam Tier 3:                tourniquet test
```

---

## Changelog

| Date | Author | Change |
|------|--------|--------|
| 2025-06-24 | Opus M1 | Initial audit after download |
