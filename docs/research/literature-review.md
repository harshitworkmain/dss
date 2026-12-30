# Literature Review — DSS Prediction with AI/ML

Canonical synthesis of state-of-the-art research for **Dengue Shock Syndrome (DSS) prediction** from clinical data. Consolidated from web research, the project plan, and three draft reports in [sources/](sources/).

**Related:** [clinical-modality-map.md](clinical-modality-map.md) | [cursor.md](../../cursor.md)

---

## 1. Clinical background

### Definition

**DSS** = severe plasma leakage leading to circulatory failure. WHO/clinical criteria include:

- Narrow **pulse pressure ≤20 mmHg** or hypotension
- Cold, clammy skin; delayed capillary refill (>2 sec)
- Tachycardia, restlessness, oliguria
- Laboratory: hemoconcentration (Hct rise ≥20%), thrombocytopenia (platelets <100k/μL)

Critical phase typically occurs around **days 4–6** of illness (often at or after defervescence).

### Why ML?

WHO warning signs (abdominal pain, vomiting, bleeding, hepatomegaly) have limited performance (e.g. abdominal pain ~79% sensitivity, ~48% specificity in some settings). ML on **serial labs and vitals** can capture non-linear patterns and trajectories that static rules miss.

---

## 2. Clinical inputs and evidence (by category)

### 2.1 Blood reports

| Feature | Role | ML status |
|---------|------|-----------|
| Hct rise / kinetics | Hallmark of plasma leakage | **Core predictor** — VITAL ANN, kinetics score AUC 0.93 |
| Platelet drop / kinetics | Bleeding and shock risk | **Core predictor** — all major DSS models |
| AST/ALT | Severe dengue marker | **Strong** — Nguyen nomogram, outpatient models |
| Albumin, APTT, fibrinogen | Coagulation / leakage | **Strong** — Nguyen RF AUC 0.945 |
| WBC / leukopenia | Severe dengue | Moderate — Madewell CatBoost (Puerto Rico) |
| NS1, IgM/IgG | Diagnosis / severity | Secondary — not primary DSS signal |
| Lactate, INR | Shock / mortality | Vo 2025 PICU mortality model |
| ABG (pH, pCO₂) | Acidosis in shock | **Gap** for DSS-onset prediction |

### 2.2 Scans

| Modality | Clinical value | ML status |
|----------|----------------|-----------|
| US — ascites, GB wall, organ swelling | Direct plasma leakage evidence; NPV ~90% for severe dengue | **No DSS ML models** |
| CXR — pleural effusion | Leakage indicator; less sensitive early vs US | **No DSS ML models** |
| CT/MRI | Complication workup only | Out of scope |

### 2.3 Procedures and monitoring

| Signal | Clinical value | ML status |
|--------|----------------|-----------|
| Pulse pressure ≤20 mmHg | Definitional for DSS | Derive from vitals; PPG proxies in wearables |
| SpO₂ / PPG waveform | Volume status, early decompensation | Ming 2024 STF transformer; AUROC 0.72–0.83 |
| Tourniquet test | DHF criterion | **Gap** in ML literature |
| Urine output / fluid I/O | Shock indicator; guides resuscitation | **Gap** for DSS; RL in general ICU only |

---

## 3. Study comparison table

**Important:** Endpoints differ. Metrics are **not directly comparable** across rows.

| Study | Year | Endpoint | n | Model | AUROC/AUC | Top features | Public data |
|-------|------|----------|---|-------|-----------|--------------|-------------|
| VITAL CDSS (Lam/PLOS Digital Health) | 2022 | **DSS onset** | 4,131 | ANN | **0.82** (NPV 0.98) | Hct + platelet trajectories (48h) | **Yes** — [DOI 10.5287/bodleian:gAzqvApA4](https://doi.org/10.5287/bodleian:gAzqvApA4) |
| Nguyen nomogram (Cureus) | 2025 | **DSS risk** | 230 | RF | **0.945** | Albumin, APTT, fibrinogen, AST, platelets | No |
| Madhukala & Perera | 2024 | **DSS** | 2,301 | SVM / XGB (+SMOTE) | 0.989 / 0.985 | Age, weight, day of illness, temp, Hct, platelet, vomiting | Likely Figshare (Lam cohort) |
| Hct/platelet kinetics (PLOS NTD) | 2024 | **DSS** | 448 | Rule-based score | **0.93** | Hct ↑≥5% + platelet ↓≥50% + warning signs | No |
| Outpatient febrile (PLOS Digital Health) | 2024 | **DSS** | multi | Lasso LR | **0.789** | Hct, platelet, lymphocyte, AST | No |
| Madewell (Puerto Rico SEDSS) | 2025 | Severe dengue | 1,708 | CatBoost | **0.971** | 40 clinical/lab vars | No (CDC) |
| Vo PICU mortality | 2025 | **Mortality in DSS** | 1,278 | RF / XGB | ~0.97 | AST, platelets, INR, lactate, VIS, bleeding | No |
| Fahmi (Indonesia) | 2020 | DF/DHF/DSS | 14,019 | MLP | Not reported | 16 clinical features | No |
| Lee (Thailand) | 2025 | Severe dengue | 257 | LR / SEM | 0.65–0.85 | Day-1 CBC, LFTs | No |
| Taiwan severe dengue (PLOS NTD) | — | Severe dengue | 798 | ANN | 0.83 | NS1, IgM/IgG, age | No |
| Niazi (Kaggle) | 2026 | Severity class | 1,450 | XGBoost | Multiclass | Hct, WBC, platelets (SHAP) | Kaggle |
| Ming PPG wearable (npj Digital Med) | 2024 | Deterioration / DSS | large | STF Transformer | 0.83 / **0.72** (DSS) | PPG + NEWS2/mSOFA | No |
| PPG volume status (PLOS Digital Health) | 2024 | Pre-shock volume | 250 | RF + CNN | Sens 0.81 | PPG waveform | No |

### Metric caution

AUROCs ≥0.97 often involve SMOTE, single-center data, or **mortality/severe dengue** endpoints (not DSS onset). Reproduction target for this project: **VITAL ANN AUROC 0.82** with proper nested CV and no leakage from balancing.

### WHO warning signs baseline

Combined WHO warning signs achieve AUC ~**0.74** (Madewell 2025) — use as clinical baseline in experiments.

---

## 4. Model families

### 4.1 Traditional ML (dominant for tabular data)

| Algorithm | Typical use | Notes |
|-----------|-------------|-------|
| Logistic regression | Baseline, nomograms, Lasso feature selection | Interpretable; outpatient Lasso AUC 0.789 |
| Random Forest | Top performer in several cohorts | Nguyen AUC 0.945; Vo mortality |
| XGBoost / CatBoost / LightGBM | State-of-art on tabular | Madewell CatBoost 0.971; Madhukala XGB 0.985 |
| SVM | High AUC with SMOTE | Madhukala 0.989 — verify methodology |
| kNN, Naive Bayes | Occasionally tried | Generally outperformed by ensembles |

**Consensus:** Tree ensembles ≥ ANN ≥ LR for tabular clinical DSS data.

### 4.2 Deep learning

| Architecture | Application | Maturity for DSS |
|--------------|-------------|------------------|
| MLP | Tabular labs | Fahmi best on 14k cases; often loses to boosting |
| LSTM / GRU / TCN | Serial labs, vitals | **Unexplored** for DSS; recommended Phase B |
| Transformer / STF | PPG + clinical time-series | Ming 2024 — promising for early warning |
| CNN | Ultrasound, CXR | **Gap** — no published DSS integration |
| GNN | Patient/outbreak graphs | Outbreak forecasting only; IJACSA 2025 severity GNN not DSS-specific |

### 4.3 Reinforcement learning

- **ICU fluid resuscitation:** Q-learning, offline RL (CQL/IQL) on general critical care data
- **DSS-specific RL:** **None published** — potential for fluid titration policy optimization (Phase D)

### 4.4 Survival analysis

- Cox models / deep survival for **time-to-shock** — proposed in literature reviews but **no published DSS work**
- Recommended if VITAL/Lam datasets include event timestamps

---

## 5. Data preprocessing standards

Adopt for baseline reproduction (Opus 4.8):

| Step | Method |
|------|--------|
| Missing data | KNN imputation (Madhukala); forward-fill for time-series; report missingness |
| Class imbalance | SMOTE **inside training folds only**; class weights; report AUPRC |
| Feature selection | RFECV, LASSO, or clinical threshold binning |
| Scaling | Z-score or min-max for continuous labs |
| Explainability | SHAP (standard); nomogram for deployment |
| Calibration | Brier score, calibration curves, decision curve analysis |
| Validation | Stratified 5-fold CV; nested CV for tuning; temporal hold-out |
| Ablation | Remove feature groups (labs-only vs labs+vitals vs +imaging) |

---

## 6. Public datasets

| Dataset | n | Labels | Best for |
|---------|---|--------|----------|
| **VITAL Vietnam** | 4,131 | DSS (~5.4%) | Primary baseline — serial Hct/platelets |
| **Lam pediatric** | 2,301 | DSS (~6%) | Secondary — verify overlap with VITAL |
| **Bangladesh structured** | 1,018 | Diagnosis only | Diagnosis prototyping |
| **Bangladesh vitals** | 1,003 | Diagnosis only | Vitals feature prototyping |
| **Kaggle dengue** | 1,450 | Severity classes | Low priority (synthetic/aggregated) |
| **DSS pathophysiology ORA** | smaller | DSS + biomarkers | Supplementary research |

**Not public:** SEDSS Puerto Rico, Vo PICU, Fahmi Indonesia, Lee Thailand, wearable PPG cohorts.

---

## 7. Research gaps

| Gap | Opportunity |
|-----|-------------|
| **Multimodal fusion** | Labs + US/CXR structured features + vitals in one model |
| **Imaging ML for DSS** | Highest novelty — clinical value proven, ML absent |
| **Time-series / survival** | LSTM/Transformer on serial labs; time-to-shock |
| **ABG / lactate at DSS onset** | Used in mortality work only |
| **Tourniquet test in ML** | WHO DHF criterion unused in models |
| **DSS-specific RL** | Fluid management personalization |
| **External validation** | Most models single-center (Vietnam, Taiwan, Puerto Rico) |
| **Prospective trials** | Nearly all work retrospective |
| **Label bias** | DSS diagnosis + early treatment may mask pre-shock physiology |
| **Federated learning** | Multi-hospital without centralizing data |
| **SaMD / regulatory** | FDA/EMA pathways for clinical deployment |

---

## 8. Recommended research phases

| Phase | Focus | Owner |
|-------|-------|-------|
| **A** | Tabular ML on VITAL/Lam Tier 1 features; reproduce ANN 0.82 | Opus 4.8 |
| **B** | Time-series labs/vitals; survival time-to-shock | Opus 4.8 |
| **C** | Multimodal — structured imaging + lactate (needs new data) | Opus + partnerships |
| **D** | RL fluid policy (deferred) | Opus 4.8 |
| **E** | SHAP/nomogram CDS, prospective validation, SaMD | Both |

---

## 9. Proposed system architecture

```mermaid
flowchart LR
  subgraph inputs [ClinicalInputs]
    Labs[Blood reports]
    Vitals[Vitals SpO2]
    Imaging[US CXR]
    Notes[Clinical notes]
  end
  subgraph extract [FeatureExtraction]
    Tabular[Tabular features]
    TS[Time-series]
    CNN[Image CNN]
  end
  subgraph models [Models]
    Ensemble[RF XGBoost LR]
    DL[LSTM Transformer]
  end
  inputs --> extract --> models --> Score[DSS risk score]
  Score --> CDS[Clinical decision support]
  Score --> XAI[SHAP explanations]
```

---

## 10. Key references

1. Lam et al. Applied ML for risk-stratification of hospitalised dengue patients. *PLOS Digital Health* 2022. [doi:10.1371/journal.pdig.0000005](https://doi.org/10.1371/journal.pdig.0000005)
2. Nguyen et al. ML nomogram for pediatric DSS Vietnam. *Cureus* 2025. [PMC12056676](https://pmc.ncbi.nlm.nih.gov/articles/PMC12056676/)
3. Quantifying Hct/platelet kinetics for DSS scoring. *PLOS NTD* 2024. [doi:10.1371/journal.pntd.0014245](https://doi.org/10.1371/journal.pntd.0014245)
4. Early individualized risk prediction outpatient febrile phase. *PLOS Digital Health* 2024. [doi:10.1371/journal.pdig.0001171](https://doi.org/10.1371/journal.pdig.0001171)
5. Madewell et al. ML for severe dengue Puerto Rico. *Infect Dis Poverty* 2025. [doi:10.1186/s40249-025-01273-0](https://doi.org/10.1186/s40249-025-01273-0)
6. Ming et al. Predicting deterioration in dengue using wearable PPG. *npj Digital Medicine* 2024. [doi:10.1038/s41746-024-01304-4](https://doi.org/10.1038/s41746-024-01304-4)
7. PPG volume status in severe dengue. *PLOS Digital Health* 2024. [doi:10.1371/journal.pdig.0000924](https://doi.org/10.1371/journal.pdig.0000924)
8. Serial ultrasonography for severe dengue. *PLOS NTD* (pntd.0002277)
9. da Silva Neto et al. SLR on ML/DL for arboviral diagnosis. 2022.

**Draft sources consolidated:** [sources/](sources/)

---

## Changelog

| Date | Change |
|------|--------|
| 2025-06-24 | Initial canonical review; deduplicated from 3 user draft reports + plan |
