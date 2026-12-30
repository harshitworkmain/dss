# Experimental Design Specification

Non-code specification for DSS prediction experiments. Implementation owner: **Opus 4.8**.

**Related:** [baseline-spec.md](baseline-spec.md) | [TASKS.md](../TASKS.md)

---

## 1. Problem formulation

| Item | Definition |
|------|------------|
| **Primary task** | Binary classification: DSS onset during hospitalization vs no DSS |
| **Secondary (Phase B)** | Time-to-shock survival; severe dengue (exploratory only) |
| **Prediction horizon** | Using features from first 48h of admission (match VITAL paper) |
| **Negative class** | Hospitalized dengue patients who never develop DSS |

---

## 2. Datasets

### Primary

- **VITAL Vietnam** — n=4,131, DSS ~5.4% (222 events)
- **Split:** 80% train / 20% hold-out, stratified by DSS label, seed=42

### Secondary (validation)

- **Lam pediatric** — n=2,301, DSS ~6% — use for external validation if non-overlapping

### Excluded from primary metrics

- Bangladesh sets (no DSS labels)
- Kaggle (synthetic/severity classes)

---

## 3. Baselines (must run)

| Baseline | Description | Expected AUC |
|----------|-------------|--------------|
| B0 | WHO warning signs rule | ~0.74 |
| B1 | Logistic regression (all Tier 1 features) | — |
| B2 | Hct/platelet concurrent rule (PLOS NTD 2024) | ~0.93 |
| B3 | Random Forest | — |
| B4 | XGBoost | — |
| B5 | ANN (VITAL architecture approx.) | **0.82 target** |

---

## 4. Features

See [clinical-modality-map.md](clinical-modality-map.md) and [baseline-spec.md](baseline-spec.md).

**Minimum feature set (VITAL reproduction):**

- Age, sex, weight
- Day of illness at hospitalization
- Hct indices over first 48h (min, max, delta, rise_pct)
- Platelet indices over first 48h (min, max, delta, drop flags)

**Extended (if columns exist):**

- AST, ALT, albumin, APTT, fibrinogen, WBC

---

## 5. Preprocessing

| Step | Rule |
|------|------|
| Missing values | KNN imputation (k=5) fit on **training only**; report % missing per column |
| Outliers | Winsorize at 1st/99th percentile or domain caps (document choice) |
| Scaling | StandardScaler fit on **training only** |
| Class imbalance | Prefer `class_weight='balanced'` first; SMOTE only inside CV folds if needed |
| Categorical | One-hot encode sex; no encoding for binary clinical flags |

---

## 6. Cross-validation

| Level | Method |
|-------|--------|
| Hyperparameter tuning | 10-fold stratified CV on training set (match VITAL paper) |
| Nested CV | Optional: 5×2 nested for unbiased performance estimate |
| Hold-out | Fixed 20% never used during tuning |
| Temporal validation | If admission year available: train early years, test late years |

---

## 7. Metrics (report all)

### Primary

- AUROC with 95% CI (bootstrap, 1000 resamples)
- AUPRC (important for ~5% prevalence)

### Secondary

- Sensitivity, specificity, PPV, NPV at clinically chosen threshold
- F1-score
- Brier score
- Calibration slope and intercept

### Clinical utility

- Decision curve analysis (net benefit vs treat-all / treat-none)
- Calibration plot (predicted vs observed)

---

## 8. Threshold selection

- Default: Youden's J on validation set
- Clinical operating point: **sensitivity ≥0.90** (minimize missed DSS) — report specificity at that point
- VITAL paper highlight: **NPV 0.98** at their chosen threshold — reproduce and report

---

## 9. Explainability

| Method | Use |
|--------|-----|
| SHAP | Global + per-prediction for best model |
| Feature importance | RF/XGB built-in; compare with SHAP |
| Partial dependence | Hct rise, platelet drop vs predicted risk |

Expected top features: Hct trajectory, platelet trajectory, day of illness (per literature).

---

## 10. Ablation study

Remove feature groups and report ΔAUROC:

| Config | Features |
|--------|----------|
| A1 | Demographics only |
| A2 | Demographics + admission Hct/platelet (no trajectories) |
| A3 | A2 + kinetics (trajectories) |
| A4 | A3 + LFT/coag (if available) |

---

## 11. Reproducibility checklist

- [ ] Fixed random seeds (42) documented
- [ ] `requirements.txt` with pinned versions
- [ ] Train/test indices saved to `data/processed/split_indices.json`
- [ ] Model artifacts versioned with config hash
- [ ] All notebooks run top-to-bottom without manual edits

---

## 12. What not to do

- Do not SMOTE before splitting train/test
- Do not tune on hold-out set
- Do not compare AUROC across different endpoints without labeling
- Do not claim SOTA without external validation
- Do not deploy as clinical tool without prospective validation

---

## Changelog

| Date | Author | Change |
|------|--------|--------|
| 2025-06-24 | Composer | Initial spec for Opus handoff |
