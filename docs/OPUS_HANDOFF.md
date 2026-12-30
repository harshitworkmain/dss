# Opus 4.8 — Technical Handoff

Composer has completed **Module M0 (Foundation & research)**. This document is your execution guide.

---

## What is done (do not redo)

| Artifact | Path |
|----------|------|
| Agent memory | [cursor.md](../cursor.md) |
| Project README | [README.md](../README.md) |
| Literature review | [docs/research/literature-review.md](research/literature-review.md) |
| Clinical modality map | [docs/research/clinical-modality-map.md](research/clinical-modality-map.md) |
| Paper matrix | [docs/research/paper-matrix.md](research/paper-matrix.md) |
| Experimental design | [docs/research/experimental-design.md](research/experimental-design.md) |
| Baseline spec | [docs/research/baseline-spec.md](research/baseline-spec.md) |
| Task breakdown | [docs/TASKS.md](TASKS.md) |

---

## Your mission (Phase A)

Reproduce and extend **tabular DSS prediction** on public data, starting with VITAL Vietnam.

### Primary success metric

| Metric | Target | Source |
|--------|--------|--------|
| ANN hold-out AUROC | **0.82** (±0.03 acceptable) | VITAL CDSS paper |
| NPV | **0.98** reference | VITAL CDSS paper |
| Endpoint | **DSS onset during hospitalization** | Not mortality, not severe dengue |

### Do NOT optimize for

- Madhukala SVM AUROC 0.989 (SMOTE, different cohort)
- Vo mortality AUROC ~0.97 (different endpoint)
- Madewell severe dengue AUC 0.971 (different endpoint)

---

## Execution order

```
M1-001  Scaffold repo
   ↓
M1-002  Download VITAL  →  M1-005 schema  →  M1-007 coverage report
M1-003  Download Lam    →  M1-006 schema  →  M1-008 overlap check
   ↓
M1-009  EDA notebook
   ↓
M2-*    Feature pipeline (see baseline-spec.md)
   ↓
M3-*    Models: LR → RF → XGB → ANN → rule score
   ↓
M4-*    Metrics, SHAP, calibration, ablation
   ↓
M6-*    tests + CI (parallel after M2)
```

Full task IDs: [TASKS.md](TASKS.md)

---

## Key constraints

1. **Public data only** — no synthetic patient generation without documenting it
2. **No leakage** — imputation, scaling, SMOTE fit on training folds only
3. **Stratified 80/20 split** — match VITAL paper; fixed random seed (e.g. 42)
4. **Report confidence intervals** — bootstrap or nested CV
5. **Update cursor.md** — add `## Results` section when M4 complete

---

## Dataset URLs

| Dataset | URL |
|---------|-----|
| VITAL Vietnam | https://doi.org/10.5287/bodleian:gAzqvApA4 |
| Lam pediatric (verify) | Search Figshare for Lam et al. PLOS NTD 2017 dengue Vietnam |
| Bangladesh vitals (Phase B) | https://data.mendeley.com/datasets/xrsbyjs24t |

---

## Expected repo structure (create in M1-001)

```
dss/
├── data/raw/vital/
├── data/raw/lam/
├── data/DATA_SOURCES.md          ← you write
├── docs/data/
│   ├── vital-schema.md
│   ├── lam-schema.md
│   └── coverage-report.md
├── notebooks/
│   ├── 01_eda.ipynb
│   ├── 02_baselines.ipynb
│   ├── 03_calibration.ipynb
│   └── 04_shap.ipynb
├── src/
│   ├── data/
│   ├── features/
│   ├── models/
│   └── evaluation/
├── tests/
├── scripts/train_baselines.py
├── requirements.txt
└── .gitignore
```

---

## Open questions to resolve in M1

1. VITAL vs Lam cohort overlap?
2. Exact column names for serial Hct/platelets?
3. Are day-of-illness and weight present?
4. Lam Figshare DOI — confirm link

Document answers in `docs/data/coverage-report.md`.

---

## When to escalate to user

- VITAL download requires credentials / access request
- ANN AUROC consistently <0.75 after good-faith reproduction attempt
- VITAL and Lam are identical datasets (adjust plan)
- Missing critical columns — propose fallback feature set

---

## References for implementation

- [baseline-spec.md](research/baseline-spec.md) — features, models, splits
- [experimental-design.md](research/experimental-design.md) — metrics, CV, ablation
- [clinical-modality-map.md](research/clinical-modality-map.md) — feature engineering rules

Good luck. Mark tasks done in [TASKS.md](TASKS.md) as you complete them.
