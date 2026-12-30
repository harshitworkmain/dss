# DSS — Dengue Shock Syndrome Prediction

Research project for **early prediction of Dengue Shock Syndrome (DSS)** using machine learning on clinical data: blood reports, vitals, scans, and monitoring procedures.

> **Status:** M0 + M1 complete. **Next:** Module M2 (feature engineering) → M3 (baselines).  
> **Task tracker:** [docs/TASKS.md](docs/TASKS.md) | **Opus handoff:** [docs/OPUS_HANDOFF.md](docs/OPUS_HANDOFF.md)

> **Disclaimer:** Research tool only — not for clinical decision-making.

---

Dengue Shock Syndrome is a life-threatening complication of dengue fever caused by severe plasma leakage and circulatory failure. Early identification — before or during the critical phase (typically days 4–6 of illness) — is essential for timely fluid resuscitation and monitoring.

WHO warning signs (abdominal pain, persistent vomiting, bleeding, etc.) have limited sensitivity and specificity. Recent ML work on laboratory trajectories and clinical data shows promise for better risk stratification, especially in high-caseload endemic settings.

---

## Clinical inputs (project scope)

Models are aligned to the **existing hospital care pathway**:

1. **Essential blood reports** — CBC (Hct, platelets, WBC), serology/virology (NS1, RT-PCR, IgM/IgG), LFTs (AST/ALT), coagulation (PT, APTT, fibrinogen), ABG (pH, lactate)
2. **Diagnostic scans** — abdominal ultrasound (ascites, gallbladder wall), chest X-ray (pleural effusion); CT/MRI rarely used frontline
3. **Medical procedures / monitoring** — BP, pulse, pulse pressure (≤20 mmHg = shock), capillary refill, SpO₂, tourniquet test, fluid balance and urine output

See [docs/research/clinical-modality-map.md](docs/research/clinical-modality-map.md) for ML evidence and data availability per input.

---

## Goals (current phase)

1. Survey state-of-the-art ML/DL/RL for DSS prediction
2. Map clinical inputs to published predictors and public datasets
3. Identify research gaps (imaging ML, multimodal fusion, RL)
4. Reproduce public baselines (VITAL ANN AUROC 0.82) before novel architecture

---

## Repository structure

```
dss/
├── cursor.md                 # Agent context memory
├── README.md                 # This file
├── requirements.txt          # Python dependencies
├── data/
│   ├── DATA_SOURCES.md       # Dataset download instructions & checksums
│   ├── raw/                  # Public datasets (gitignored)
│   └── processed/            # Derived splits & features (gitignored)
├── docs/
│   ├── TASKS.md              # Modular task breakdown (M0–M7)
│   ├── OPUS_HANDOFF.md       # Technical handoff for Opus 4.8
│   ├── data/
│   │   ├── vital-schema.md
│   │   ├── lam-schema.md
│   │   └── coverage-report.md
│   └── research/
│       ├── literature-review.md
│       ├── clinical-modality-map.md
│       ├── experimental-design.md
│       ├── baseline-spec.md
│       ├── paper-matrix.md
│       └── sources/          # Archived draft research reports
├── notebooks/                # EDA, baselines, calibration, SHAP
├── scripts/                  # Data download & training scripts
├── src/                      # Modular ML pipeline (data, features, models, evaluation)
└── tests/                    # Unit tests
```

---

## Key findings (summary)

| Area | Finding |
|------|---------|
| **Best validated approach** | Tabular ML on Hct + platelet trajectories, AST, coagulation panel |
| **Public data** | VITAL Vietnam (n=4,131, DSS-labeled) is primary starting point |
| **Baseline target** | VITAL ANN: AUROC 0.82, NPV 0.98 |
| **Major gap** | No ML models integrate ultrasound/CXR for DSS despite strong clinical evidence |
| **Wearables** | PPG + transformers give ~2h early warning; DSS-specific performance still lower |

Full synthesis: [docs/research/literature-review.md](docs/research/literature-review.md)

---

## Public datasets

| Dataset | Size | DSS labels | Link |
|---------|------|------------|------|
| VITAL Vietnam hospitalized | 4,131 | Yes | [DOI 10.5287/bodleian:gAzqvApA4](https://doi.org/10.5287/bodleian:gAzqvApA4) |
| Lam pediatric Vietnam | 2,301 | Yes | Figshare (see literature review) |
| Bangladesh clinical | 1,018 | No | [673swz9tb4](https://data.mendeley.com/datasets/673swz9tb4) |
| Bangladesh vitals | 1,003 | No | [xrsbyjs24t](https://data.mendeley.com/datasets/xrsbyjs24t) |

---

## Team workflow

| Role | Agent | Responsibilities |
|------|-------|------------------|
| Planning & docs | Composer 2.5 Fast | Research, plans, markdown, organization |
| Code & ML | Opus 4.8 | Data pipelines, models, notebooks, tests, CI/CD |

---

## Key references

- Lam et al. / VITAL CDSS — [PLOS Digital Health 2022](https://journals.plos.org/digitalhealth/article?id=10.1371/journal.pdig.0000005)
- Nguyen et al. pediatric nomogram — [Cureus 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC12056676/)
- Ming et al. PPG wearable — [npj Digital Medicine 2024](https://doi.org/10.1038/s41746-024-01304-4)
- Hct/platelet kinetics score — [PLOS NTD 2024](https://journals.plos.org/plosntds/article?id=10.1371/journal.pntd.0014245)

---

## License

TBD. Research use only until explicitly stated otherwise.
