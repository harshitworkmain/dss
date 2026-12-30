# cursor.md — Agent Context Memory

> Living document for planning, research, and build coordination.  
> **Updated:** 2025-06-24 (M0 + M1 complete — ready for M2 feature engineering)

---

## Team roles

| Agent | Role | Owns |
|-------|------|------|
| **Composer 2.5 Fast** | Planner, organizer, non-technical tasks | Docs, research synthesis, plans, `cursor.md`, README, literature review, dataset inventory, backlog |
| **Opus 4.8** | Technical implementation | Code (`src/`), notebooks, models, data pipelines, tests, CI/CD |

---

## Project charter

**Goal:** Early prediction of **Dengue Shock Syndrome (DSS)** from routinely collected clinical data — blood reports, vitals/SpO2, scans, and monitoring procedures — to support triage and timely fluid resuscitation in endemic, resource-limited settings.

**Scope (current phase):** Research-first. Public datasets only. Architecture decided after literature review and baseline reproduction.

**Out of scope (Phase 0):** Production deployment, clinical use, proprietary hospital data.

---

## Decisions log

| Date | Decision | Rationale |
|------|----------|-----------|
| 2025-06-24 | Public datasets first | No proprietary EHR access yet |
| 2025-06-24 | Research before architecture | User confirmed research-first approach |
| 2025-06-24 | Organize by clinical inventory | Blood reports → scans → procedures (user-defined care pathway) |
| 2025-06-24 | Baseline target: VITAL ANN AUROC 0.82 | Reproducible public benchmark; not inflated SMOTE metrics |
| 2025-06-24 | Modular task breakdown (M0–M7) | User request; see docs/TASKS.md |
| 2025-06-24 | Composer = docs/planning; Opus = code | Explicit team split per user |

---

## Literature digest (high level)

### State of the art

- **Tabular ML on labs** is most mature for DSS prediction (AUROC 0.82–0.95 on single-center cohorts).
- **Tree ensembles** (RF, XGBoost, CatBoost) generally match or beat ANN/MLP on tabular clinical data.
- **Top predictors:** Hct kinetics, platelet kinetics, AST, albumin, APTT, fibrinogen, WBC/leukopenia.
- **Wearable PPG** enables ~2h early warning (AUROC 0.72–0.83 for DSS/deterioration) but weaker than tabular models for DSS alone.
- **Imaging (US/CXR):** strong clinical evidence for plasma leakage; **no published ML pipeline** for DSS.
- **RL for fluid management:** exists in general ICU literature; **no DSS-specific work**.

### Metric caution

AUROCs of 0.97–0.99 (Madhukala SMOTE, Vo mortality) reflect single-center data, class balancing, and different endpoints. Do **not** treat as reproduction targets without rigorous CV.

### Endpoints (do not conflate)

| Endpoint | Example studies |
|----------|-----------------|
| DSS onset during hospitalization | VITAL ANN (AUROC 0.82) |
| DSS risk (pediatric nomogram) | Nguyen RF (AUROC 0.945) |
| Severe dengue | Madewell CatBoost (AUC 0.971) |
| Mortality in DSS | Vo RF/XGB (~0.97) |

**Canonical detail:** [docs/research/literature-review.md](docs/research/literature-review.md)

---

## Data inventory

| Dataset | n | DSS labels? | Access | Priority |
|---------|---|-------------|--------|----------|
| VITAL Vietnam | 4,131 | Yes (~5.4%) | [DOI 10.5287/bodleian:gAzqvApA4](https://doi.org/10.5287/bodleian:gAzqvApA4) | **#1** |
| Lam pediatric Vietnam | 2,301 | Yes (~6%) | Figshare (verify DOI) | **#2** |
| Bangladesh structured | 1,018 | No (diagnosis) | [673swz9tb4](https://data.mendeley.com/datasets/673swz9tb4) | Prototyping |
| Bangladesh vitals | 1,003 | No | [xrsbyjs24t](https://data.mendeley.com/datasets/xrsbyjs24t) | Vitals prototyping |
| Kaggle dengue | 1,450 | Severity classes | Kaggle | Low (synthetic) |
| DSS pathophysiology Vietnam | smaller | Yes | [DOI 10.5287/ora-wvpdpvkpk](https://doi.org/10.5287/ora-wvpdpvkpk) | Supplementary |

**Schema audit:** ✅ Complete — [docs/data/coverage-report.md](docs/data/coverage-report.md)  
**Download script:** [scripts/download_data.sh](scripts/download_data.sh)

**Task tracking:** [docs/TASKS.md](docs/TASKS.md)

---

## Feature / modality tiers

| Tier | Inputs | Action |
|------|--------|--------|
| **1** | Hct kinetics, platelet, AST/ALT, albumin, coagulation, WBC, pulse pressure | Build baselines first |
| **2** | NS1/IgM/IgG, US/CXR structured findings, vitals/SpO2 time-series, lactate | Extend when data allows |
| **3** | Full ABG, tourniquet test, CT/MRI, fluid/urine I/O, RL | Document gaps; future work |

### Feature engineering rules

```
hct_rise_pct     = (Hct_current - Hct_baseline) / Hct_baseline; flag if >= 20%
platelet_low     = platelet < 100_000 / uL
pulse_pressure   = SBP - DBP; flag if <= 20 mmHg
hct_plt_concurrent = Hct up >= 5% AND platelet down >= 50% vs prior day
```

---

## Model candidates

| Approach | Maturity | Owner | Notes |
|----------|----------|-------|-------|
| LR + WHO warning signs baseline | High | Opus | AUC ~0.74 reference |
| RF / XGBoost / CatBoost | High | Opus | Primary tabular candidates |
| Calibrated ANN | Medium | Opus | VITAL reproduction target |
| LSTM / Transformer on serial labs/vitals | Low | Opus | Phase B |
| CNN on US/CXR | Gap | Opus | Phase C — needs data |
| RL fluid policy | Gap | Opus | Phase D — deferred |

---

## Open questions

1. Do VITAL (4,131) and Lam (2,301) cohorts overlap? → dual-dataset audit needed
2. Which coagulation/LFT columns exist in VITAL public release?
3. Can Bangladesh vitals set support vitals-feature prototyping without DSS labels?
4. Is Madhukala Figshare DOI/link confirmed and reproducible?
5. DSS label bias from early treatment — how to mitigate in evaluation?

---

## Build backlog

> **Full modular breakdown:** [docs/TASKS.md](docs/TASKS.md)  
> **Opus start here:** [docs/OPUS_HANDOFF.md](docs/OPUS_HANDOFF.md)

### M0 — Foundation & research ✅ (Composer)
- [x] M0-001 `cursor.md`
- [x] M0-002 `README.md`
- [x] M0-003 `clinical-modality-map.md`
- [x] M0-004 `literature-review.md`
- [x] M0-005 Archive draft reports → `docs/research/sources/`
- [x] M0-006 `paper-matrix.md`
- [x] M0-007 `experimental-design.md`
- [x] M0-008 `baseline-spec.md`
- [x] M0-009 `TASKS.md`
- [x] M0-010 `OPUS_HANDOFF.md`

### M1 — Data acquisition ✅ (Opus 4.8)
- [x] M1-001 Repo scaffold (`.gitignore`, `requirements.txt`, `src/`, `scripts/`)
- [x] M1-002 VITAL downloaded — 4,131 rows, 222 DSS (5.37%)
- [x] M1-003 Lam S2 Appendix — 2,301 rows, 143 DSS (6.21%)
- [x] M1-004–M1-009 Schema docs + [notebooks/01_eda.ipynb](notebooks/01_eda.ipynb)

### M2 — Feature engineering (Opus) — **NEXT**
- [ ] M2-001–M2-008 Feature pipeline

### M3 — Baseline models (Opus)
- [ ] M3-001–M3-008 LR, RF, XGB, ANN; target AUROC 0.82

### M4 — Evaluation & XAI (Opus)
- [ ] M4-001–M4-006 Metrics, SHAP, calibration, ablation

### M5 — Extensions (Opus, deferred)
- [ ] Time-series, survival, Bangladesh vitals

### M6 — Engineering (Opus)
- [ ] requirements, tests, CI/CD

### M7 — Novel research (deferred)
- [ ] Imaging ML, RL, federated learning

---

## Results

### M1 — Data audit (2025-06-24)

| Dataset | n | DSS | Rate | Key columns |
|---------|---|-----|------|-------------|
| VITAL | 4,131 | 222 | 5.37% | `hctmin/median/max`, `pltmin/median/max`, demographics, `Shock` |
| Lam | 2,301 | 143 | 6.21% | baseline + `ttest`, vitals, warning signs, `shock` |

**Findings:**
- VITAL file uses **pre-aggregated** 48h Hct/platelet indices (matches CDSS paper) — no raw time-series.
- VITAL lacks LFT, coagulation, vitals, imaging (~54% Tier 1 clinical inventory).
- Lam is **not** a row-level subset of VITAL (distinct cohorts); use for external validation.
- Lam includes **tourniquet test** (`ttest`) — rare in ML literature.

_Model metrics pending M4._

---

## References (quick links)

- VITAL CDSS: [PLOS Digital Health 2022](https://journals.plos.org/digitalhealth/article?id=10.1371/journal.pdig.0000005)
- Nguyen nomogram: [PMC12056676](https://pmc.ncbi.nlm.nih.gov/articles/PMC12056676/)
- Hct/platelet kinetics: [PLOS NTD 2024](https://journals.plos.org/plosntds/article?id=10.1371/journal.pntd.0014245)
- PPG wearable: [npj Digital Med 2024](https://doi.org/10.1038/s41746-024-01304-4)
- User draft reports: [docs/research/sources/](docs/research/sources/)

---

## Changelog

| Date | Change |
|------|--------|
| 2025-06-24 | M0 complete; modular tasks M1–M7 defined; Opus handoff ready |
| 2025-06-24 | M1 complete — VITAL + Lam downloaded, schema audit, EDA notebook |
