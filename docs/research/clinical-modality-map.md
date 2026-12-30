# Clinical Modality Map

Maps every clinical input in the DSS care pathway to ML evidence, public data availability, and modeling priority.

**Related:** [literature-review.md](literature-review.md) | [cursor.md](../../cursor.md)

---

## Tier definitions

| Tier | Meaning |
|------|---------|
| **1** | Strong ML evidence + available in public DSS data → build baselines first |
| **2** | Clinically important; partial ML evidence or partial public data → Phase B |
| **3** | Gap or out of scope for Phase 1 → document; pursue with new data |

---

## Category 1 — Essential blood reports

| Test | Clinical role | ML evidence | Public data | Tier | Feature engineering |
|------|---------------|-------------|-------------|------|---------------------|
| **Hematocrit (HCT)** | Hemoconcentration (≥20% rise) = plasma leakage / impending shock | **Strong** — VITAL ANN, kinetics score (AUC 0.93) | Serial Hct in VITAL Vietnam | **1** | `hct_rise_pct`, daily delta, ≥20% flag |
| **Platelet count** | Thrombocytopenia (<100k/μL) = bleeding/shock risk | **Strong** — all major DSS models | Serial platelets in VITAL | **1** | `<100k` flag, ↓≥50% vs prior day |
| **WBC / leukopenia** | Leukopenia (<4×10³/μL) in severe dengue | Moderate — Puerto Rico CatBoost, Kaggle SHAP | Partial (Bangladesh, Kaggle) | **1** | Threshold flag where available |
| **Albumin** | Hypoalbuminemia → plasma leakage | **Strong** — Nguyen nomogram top predictor | Nomogram cohort only (not public) | **1** | ≤35 g/L threshold (nomogram) |
| **AST / ALT (LFT)** | Transaminitis in severe dengue | **Strong** — nomogram, outpatient Lasso | Partial in VITAL | **1** | AST ≥120 U/L (nomogram threshold) |
| **PT / INR** | Consumptive coagulopathy | Strong for mortality (Vo 2025) | Rare in public DSS sets | **1–2** | Prolonged PT flag |
| **APTT / PTT** | Coagulopathy, DIC | **Strong** — Nguyen nomogram | Nomogram cohort; unclear in VITAL | **1** | ≥20% above control |
| **Fibrinogen** | Hypofibrinogenemia in DIC | **Strong** — Nguyen nomogram | Nomogram cohort only | **1** | ≤150 mg/dL |
| **NS1 antigen** | Dengue confirmation days 1–7 | Moderate — severity (Taiwan ANN 0.83) | Bangladesh, outpatient sets | **2** | Inclusion/diagnosis filter |
| **RT-PCR** | Strain identification | Weak for DSS prediction | Rare | **3** | Document gap |
| **IgM / IgG** | Immune phase after day 5 | Moderate — IgM+IgG → severity | Partial | **2** | Co-positivity flag |
| **ABG — pH, pO₂, pCO₂** | Metabolic acidosis in shock | **Gap** for DSS onset | None in public DSS sets | **3** | — |
| **Lactate (ABG)** | Tissue hypoperfusion | **Partial** — Vo mortality predictor | None public | **2–3** | High lactate flag if available |

---

## Category 2 — Diagnostic scans and imaging

| Scan | Clinical findings | Clinical evidence | ML for DSS | Public data | Tier |
|------|-------------------|-------------------|------------|-------------|------|
| **Ultrasound (abdomen)** | Ascites, GB wall thickening, hepatosplenomegaly | NPV ~90% for severe dengue (serial US); ascites aOR 6.05 for ICU (Bangladesh) | **None published** | None structured | **2 / high novelty** |
| **Chest X-ray** | Pleural effusion, pulmonary edema, ARDS | Effusion associated with severe dengue; less sensitive than US early | **None published** | None | **2 / high novelty** |
| **CT / MRI** | Cerebral edema, organ necrosis | Rare frontline | None | None | **3 — out of scope** |

**If imaging data becomes available:** encode as structured binary features first (ascites Y/N, effusion Y/N, GB wall thickness mm) before image-based CNN.

---

## Category 3 — Medical procedures and monitoring

| Procedure | Clinical signal | ML evidence | Public data | Tier | Notes |
|-----------|-----------------|-------------|-------------|------|-------|
| **Blood pressure / pulse pressure** | PP ≤20 mmHg = definitional for DSS | Indirect via PPG studies; derive from SBP/DBP | Unclear in VITAL tabular | **1** | `pulse_pressure = SBP - DBP` |
| **Heart rate / shock index** | Tachycardia, HR/SBP | PPG wearable studies | Wearable cohorts separate | **2** | Shock index = HR/SBP |
| **Capillary refill** | >2 sec = poor perfusion | Clinical only | None | **3** | Binary if recorded |
| **SpO₂ / oximetry** | Hypoperfusion, respiratory compromise | PPG **waveform** analysis (not scalar SpO₂ alone) | Wearable studies only | **2** | Time-series required |
| **Tourniquet test** | ≥20 petechiae/2.5 cm → DHF | **Gap** — WHO criterion, no ML models | None | **3** | Binary/categorical |
| **Urine output / fluid balance** | Oliguria (<0.5 mL/kg/hr) = shock | Clinical gold standard; RL in ICU (not DSS) | None longitudinal | **3** | Prescriptive phase |
| **Vasoactive-inotropic score (VIS)** | Hemodynamic support intensity | Vo 2025 mortality predictor | PICU data only | **3** | PICU-specific |

---

## Public dataset coverage matrix

| Clinical input | VITAL Vietnam | Lam/Figshare | Bangladesh | Wearable cohorts |
|----------------|---------------|--------------|------------|------------------|
| Serial Hct | ✅ | ✅ | ❌ | ❌ |
| Serial platelets | ✅ | ✅ | Partial | ❌ |
| AST/ALT | Partial | Partial | ❌ | ❌ |
| Coagulation panel | ❌ | ❌ | ❌ | ❌ |
| Albumin | ❌ | ❌ | ❌ | ❌ |
| Vitals / PP | ❌ | Partial | Partial (Bangladesh vitals) | ✅ PPG |
| US / CXR | ❌ | ❌ | ❌ | ❌ |
| ABG / lactate | ❌ | ❌ | ❌ | ❌ |
| DSS label | ✅ | ✅ | ❌ | Partial |

**Coverage estimate (Phase 1 public data):** Tier 1 ~40–50% of full clinical inventory (CBC kinetics strong; coagulation, imaging, ABG absent).

---

## Modeling priority summary

```mermaid
flowchart LR
  subgraph tier1 [Tier1 BuildFirst]
    HCT[Hct kinetics]
    PLT[Platelet kinetics]
    LFT[AST ALT]
    PP[Pulse pressure]
  end
  subgraph tier2 [Tier2 Extend]
    SER[NS1 IgM IgG]
    US[US CXR flags]
    TS[Vitals time-series]
  end
  subgraph tier3 [Tier3 Gaps]
    ABG[ABG lactate]
    TOUR[Tourniquet]
    RL[Fluid RL]
  end
  tier1 --> RiskScore[DSS risk score]
  tier2 --> RiskScore
  tier3 --> RiskScore
```

---

## Feature engineering checklist (Opus 4.8)

When implementing pipelines, derive these from raw columns:

- [ ] `hct_rise_pct` — percent change from baseline; flag ≥20%
- [ ] `hct_delta_daily` — day-over-day change
- [ ] `platelet_low` — binary <100,000/μL
- [ ] `platelet_drop_pct_daily` — flag ≥50% drop vs prior day
- [ ] `hct_platelet_concurrent` — Hct ↑≥5% AND platelet ↓≥50% (PLOS NTD 2024 rule)
- [ ] `pulse_pressure` — SBP − DBP; flag ≤20 mmHg
- [ ] `day_of_illness` — temporal context
- [ ] Clinical threshold flags per nomogram (AST, APTT, fibrinogen, albumin) where columns exist

---

## Changelog

| Date | Change |
|------|--------|
| 2025-06-24 | Initial map from plan + consolidated user research reports |
