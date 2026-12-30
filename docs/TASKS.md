# Project Task Breakdown

Modular, traceable work packages for the DSS prediction project.  
**Status legend:** `done` | `ready` | `blocked` | `todo` | `deferred`

**Owners:** `Composer` = planning/docs | `Opus` = code/ML/infra

---

## Module map

```mermaid
flowchart TB
  M0[M0 Foundation Research]
  M1[M1 Data Acquisition]
  M2[M2 Feature Engineering]
  M3[M3 Baseline Models]
  M4[M4 Evaluation XAI]
  M5[M5 Extension]
  M6[M6 Engineering]
  M7[M7 Novel Research deferred]

  M0 --> M1
  M1 --> M2
  M2 --> M3
  M3 --> M4
  M4 --> M5
  M4 --> M6
  M5 --> M7
```

| Module | Name | Owner | Depends on |
|--------|------|-------|------------|
| **M0** | Foundation & research docs | Composer | — |
| **M1** | Data acquisition & audit | Opus | M0 |
| **M2** | Feature engineering | Opus | M1 |
| **M3** | Baseline models | Opus | M2 |
| **M4** | Evaluation & explainability | Opus | M3 |
| **M5** | Extensions (time-series, vitals) | Opus | M4 |
| **M6** | Engineering & CI/CD | Opus | M3 (parallel after M2) |
| **M7** | Novel research (imaging, RL) | Opus | M5, new data |

---

## M0 — Foundation & research docs

| ID | Task | Owner | Status | Deliverable |
|----|------|-------|--------|-------------|
| M0-001 | Project charter & agent memory | Composer | **done** | [cursor.md](../cursor.md) |
| M0-002 | Public README | Composer | **done** | [README.md](../README.md) |
| M0-003 | Clinical modality map | Composer | **done** | [clinical-modality-map.md](research/clinical-modality-map.md) |
| M0-004 | Canonical literature review | Composer | **done** | [literature-review.md](research/literature-review.md) |
| M0-005 | Archive draft research reports | Composer | **done** | [research/sources/](research/sources/) |
| M0-006 | Paper matrix catalog | Composer | **done** | [paper-matrix.md](research/paper-matrix.md) |
| M0-007 | Experimental design spec | Composer | **done** | [experimental-design.md](research/experimental-design.md) |
| M0-008 | Baseline reproduction spec | Composer | **done** | [baseline-spec.md](research/baseline-spec.md) |
| M0-009 | Modular task breakdown | Composer | **done** | This file |
| M0-010 | Opus handoff package | Composer | **done** | [OPUS_HANDOFF.md](OPUS_HANDOFF.md) |

**Module M0 exit criteria:** All docs above exist; Opus can start M1 without ambiguity.

---

## M1 — Data acquisition & audit

| ID | Task | Owner | Status | Deliverable | Blocked by |
|----|------|-------|--------|-------------|------------|
| M1-001 | Create repo scaffold (`.gitignore`, `data/raw/`) | Opus | **done** | dirs + gitignore + `requirements.txt` | — |
| M1-002 | Download VITAL Vietnam dataset | Opus | **done** | `data/raw/vital/OUCRU_dengue_shock.xlsx` | M1-001 |
| M1-003 | Locate & download Lam cohort (n=2301) | Opus | **done** | `data/raw/lam/` (S2 Appendix CSVs) | M1-001 |
| M1-004 | Document download steps & checksums | Opus | **done** | [data/DATA_SOURCES.md](../data/DATA_SOURCES.md) | M1-002, M1-003 |
| M1-005 | VITAL schema inventory (all columns) | Opus | **done** | [docs/data/vital-schema.md](data/vital-schema.md) | M1-002 |
| M1-006 | Lam schema inventory | Opus | **done** | [docs/data/lam-schema.md](data/lam-schema.md) | M1-003 |
| M1-007 | Map columns → clinical modality tiers | Opus | **done** | [docs/data/coverage-report.md](data/coverage-report.md) | M1-005, M1-006 |
| M1-008 | Overlap analysis VITAL vs Lam | Opus | **done** | coverage-report § Open questions | M1-005, M1-006 |
| M1-009 | EDA notebook (univariate, missingness, DSS rate) | Opus | **done** | [notebooks/01_eda.ipynb](../notebooks/01_eda.ipynb) | M1-007 |

**Module M1 exit criteria:** ✅ Tier 1 coverage documented; DSS prevalence 5.37% (VITAL) / 6.21% (Lam).

---

## M2 — Feature engineering

| ID | Task | Owner | Status | Deliverable | Spec |
|----|------|-------|--------|-------------|------|
| M2-001 | Define feature config (YAML or Python dict) | Opus | **ready** | `src/features/config.py` | [baseline-spec.md](research/baseline-spec.md) |
| M2-002 | Hct kinetics features | Opus | **ready** | `src/features/hct.py` | clinical-modality-map |
| M2-003 | Platelet kinetics features | Opus | **ready** | `src/features/platelet.py` | clinical-modality-map |
| M2-004 | Demographics & day-of-illness | Opus | **ready** | `src/features/demographics.py` | VITAL paper |
| M2-005 | Optional LFT/coag if columns exist | Opus | **ready** | conditional in pipeline | M1-007 |
| M2-006 | Train/test split (80/20 stratified) | Opus | **ready** | `src/data/splits.py` | experimental-design |
| M2-007 | Missing data imputation (train-fit only) | Opus | **ready** | `src/data/imputation.py` | experimental-design |
| M2-008 | Feature pipeline unit tests | Opus | **ready** | `tests/test_features.py` | M6-002 |

**Module M2 exit criteria:** Reproducible feature matrix; no leakage from test set in imputation/scaling.

---

## M3 — Baseline models

| ID | Task | Owner | Status | Deliverable | Target |
|----|------|-------|--------|-------------|--------|
| M3-001 | WHO warning signs baseline | Opus | **ready** | `notebooks/02_baselines.ipynb` | AUC ~0.74 ref |
| M3-002 | Logistic regression + Lasso | Opus | **ready** | `src/models/lr.py` | — |
| M3-003 | Random Forest | Opus | **ready** | `src/models/rf.py` | — |
| M3-004 | XGBoost | Opus | **ready** | `src/models/xgb.py` | — |
| M3-005 | ANN (VITAL reproduction) | Opus | **ready** | `src/models/ann.py` | **AUROC 0.82** |
| M3-006 | Hct/platelet rule score (PLOS NTD) | Opus | **ready** | `src/models/rule_score.py` | AUC ~0.93 ref |
| M3-007 | Nested CV hyperparameter tuning | Opus | **ready** | `src/evaluation/cv.py` | experimental-design |
| M3-008 | Model comparison table | Opus | **ready** | `docs/results/baseline-comparison.md` | M4-001 |

**Module M3 exit criteria:** ANN hold-out AUROC within ±0.03 of 0.82 OR documented reason for gap.

---

## M4 — Evaluation & explainability

| ID | Task | Owner | Status | Deliverable |
|----|------|-------|--------|-------------|
| M4-001 | Metrics module (AUROC, AUPRC, sens, spec, NPV, PPV, F1) | Opus | **ready** | `src/evaluation/metrics.py` |
| M4-002 | Calibration curves + Brier score | Opus | **ready** | `notebooks/03_calibration.ipynb` |
| M4-003 | SHAP feature importance | Opus | **ready** | `notebooks/04_shap.ipynb` |
| M4-004 | Decision curve analysis | Opus | **ready** | in evaluation notebook |
| M4-005 | Ablation: labs-only vs +demographics vs +kinetics | Opus | **ready** | `docs/results/ablation.md` |
| M4-006 | Update cursor.md with results | Opus | **ready** | cursor.md results section |

**Module M4 exit criteria:** Published-quality results doc; SHAP aligns with literature (Hct, platelet top).

---

## M5 — Extensions (after baselines)

| ID | Task | Owner | Status | Deliverable |
|----|------|-------|--------|-------------|
| M5-001 | Time-series lab trajectories (LSTM baseline) | Opus | **deferred** | `src/models/lstm.py` |
| M5-002 | Survival / time-to-shock (Cox) | Opus | **deferred** | notebook |
| M5-003 | Bangladesh vitals dataset EDA | Opus | **deferred** | `notebooks/05_vitals_eda.ipynb` |
| M5-004 | External validation on Lam if distinct | Opus | **deferred** | results doc |

---

## M6 — Engineering & CI/CD

| ID | Task | Owner | Status | Deliverable |
|----|------|-------|--------|-------------|
| M6-001 | `requirements.txt` / `pyproject.toml` | Opus | **ready** | pinned deps |
| M6-002 | pytest suite for data + features | Opus | **ready** | `tests/` |
| M6-003 | Lint (ruff) + format | Opus | **ready** | config |
| M6-004 | GitHub Actions CI | Opus | **ready** | `.github/workflows/ci.yml` |
| M6-005 | ML pipeline CLI or script | Opus | **ready** | `scripts/train_baselines.py` |

---

## M7 — Novel research (future)

| ID | Task | Owner | Status | Notes |
|----|------|-------|--------|-------|
| M7-001 | Structured US/CXR features | Opus | **deferred** | Needs hospital data |
| M7-002 | Multimodal fusion model | Opus | **deferred** | After M7-001 |
| M7-003 | ABG/lactate integration | Opus | **deferred** | No public data |
| M7-004 | RL fluid management | Opus | **deferred** | Phase D |
| M7-005 | Federated learning pilot | Opus | **deferred** | Multi-site partnership |

---

## Traceability matrix

| Clinical input (Tier) | Module | Task IDs |
|-------------------------|--------|----------|
| Hct kinetics (1) | M2, M3 | M2-002, M3-005, M3-006 |
| Platelet kinetics (1) | M2, M3 | M2-003, M3-005 |
| AST/coagulation (1) | M2 | M2-005 (conditional) |
| Pulse pressure (1) | M5 | M5-003 (Bangladesh vitals) |
| US/CXR (2) | M7 | M7-001 |
| PPG/vitals TS (2) | M5 | M5-001, M5-003 |
| RL fluid (3) | M7 | M7-004 |

---

## Current sprint

**Composer (complete):** M0-001 through M0-010  
**Opus (complete):** M1-001 through M1-009  
**Opus (next):** M2-* → M3-* → M4-* (M6 in parallel after M2)

See [OPUS_HANDOFF.md](OPUS_HANDOFF.md) for execution order and acceptance criteria.

---

## Changelog

| Date | Change |
|------|--------|
| 2025-06-24 | Initial modular breakdown; M0 marked done |
