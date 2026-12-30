# Baseline Reproduction Specification

Target: reproduce **VITAL CDSS ANN** performance on public VITAL Vietnam data.

**Paper:** Lam et al., *Applied machine learning for the risk-stratification and clinical decision support of hospitalised patients with dengue in Vietnam*, PLOS Digital Health 2022.  
**Data:** [DOI 10.5287/bodleian:gAzqvApA4](https://doi.org/10.5287/bodleian:gAzqvApA4)

---

## Published results (reproduction targets)

| Metric | Hold-out value | 95% CI (paper) |
|--------|----------------|----------------|
| AUROC | **0.82** | 0.76–0.85 (CV); hold-out 0.82 |
| Sensitivity | 0.66 | — |
| Specificity | 0.84 | — |
| PPV | 0.18 | — |
| NPV | **0.98** | — |

**Cohort:** 4,131 hospitalized patients; 222 (5.4%) developed DSS.

---

## Models compared in paper (implement all)

| Model | Notes |
|-------|-------|
| Logistic regression (Lasso/Ridge) | Baseline comparator |
| SVM | — |
| Random Forest | — |
| XGBoost | — |
| **ANN** | Best performer — primary target |

---

## Features (from paper)

### Predictors

1. Age
2. Sex
3. Weight
4. Day of illness at hospitalization
5. **Haematocrit indices** over first 48h of admission (before DSS onset)
6. **Platelet indices** over first 48h of admission (before DSS onset)

### Feature construction guidance

The paper uses indices derived from serial measurements — not single admission values. Implement:

```
For each patient, using labs from admission to min(48h, DSS onset):
  hct_min, hct_max, hct_mean, hct_first, hct_last
  hct_delta = hct_max - hct_min
  hct_rise_pct = (hct_max - hct_baseline) / hct_baseline  # baseline = first or age-adjusted

  plt_min, plt_max, plt_mean, plt_first, plt_last
  plt_delta = plt_min - plt_max  # drop magnitude
  plt_drop_pct = (plt_first - plt_min) / plt_first

  hct_plt_concurrent = (hct rise >= 5% vs prior day) AND (plt drop >= 50% vs prior day)
```

**Censoring rule:** Exclude lab values recorded **after** DSS onset for that patient.

---

## Data split

- **80:20** stratified random split (train / hold-out)
- Train used for model development only
- Hold-out for final evaluation (report Table comparable to paper)
- **10-fold CV** on training set for hyperparameter optimization

---

## ANN architecture (approximate — paper does not full disclose)

Start with:

```
Input → Dense(64, relu) → Dropout(0.3) → Dense(32, relu) → Dropout(0.3) → Dense(1, sigmoid)
```

- Optimizer: Adam, lr=1e-3
- Loss: binary cross-entropy
- Early stopping on validation loss (patience=10)
- Tune: layers, units, dropout, lr via CV

If scikit-learn `MLPClassifier` used instead of Keras, document architecture mapping.

---

## Reference models (secondary targets)

| Study | Model | AUROC | Features | Notes |
|-------|-------|-------|----------|-------|
| Nguyen 2025 nomogram | RF | 0.945 | albumin, APTT, fibrinogen, AST, platelet | Data not public — feature reference only |
| PLOS NTD 2024 kinetics | Rule score | 0.93 | Hct ↑≥5% + plt ↓≥50% | Implement as rule baseline |
| Madewell 2025 | CatBoost | 0.971 | 40 vars | Severe dengue — not primary target |
| WHO warning signs | Rule | ~0.74 | Clinical signs | Required baseline |

---

## Acceptance criteria (Module M3 exit)

| Criterion | Pass |
|-----------|------|
| ANN hold-out AUROC | ≥0.79 and ≤0.85 (centered on 0.82) |
| NPV at operating point | ≥0.95 |
| No train/test leakage | Verified in code review |
| At least 3 models compared | LR, RF/XGB, ANN |
| Results documented | `docs/results/baseline-comparison.md` |

If AUROC <0.79 after reasonable effort, document:
- Actual column availability vs paper
- DSS label definition differences
- Preprocessing choices
- Propose adjusted target with justification

---

## Deliverables (Opus)

1. `notebooks/02_baselines.ipynb` — full comparison
2. `src/models/` — LR, RF, XGB, ANN, rule_score
3. `docs/results/baseline-comparison.md` — table + plots
4. Update `cursor.md` § Results

---

## Changelog

| Date | Author | Change |
|------|--------|--------|
| 2025-06-24 | Composer | Initial spec from VITAL paper + plan |
