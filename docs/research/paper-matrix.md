# Paper Matrix

Catalog of key DSS / severe dengue ML studies. Machine-readable copy for Opus: export to CSV if needed.

| study_id | year | endpoint | category | n | cohort | country | model | AUROC | sens | spec | features | tier | public | repro |
|----------|------|----------|----------|---|--------|---------|-------|-------|------|------|----------|------|--------|-------|
| VITAL_CDSS | 2022 | DSS_onset | blood+proc | 4131 | hospitalized | Vietnam | ANN | 0.82 | 0.66 | 0.84 | Hct/plt trajectories, demo | 1 | yes | yes |
| Nguyen_nomogram | 2025 | DSS_risk | blood | 230 | pediatric | Vietnam | RF | 0.945 | 0.894 | 0.976 | albumin, APTT, fibr, AST, plt | 1 | no | partial |
| Madhukala_Lam | 2024 | DSS_onset | blood | 2301 | pediatric | Vietnam | SVM | 0.989 | — | — | age, wt, DOI, Hct, plt | 1 | likely | yes |
| Hct_plt_kinetics | 2024 | DSS_onset | blood | 448 | adults | Vietnam | rule | 0.93 | 0.866 | 0.878 | Hct↑5% + plt↓50% | 1 | no | yes |
| Outpatient_febrile | 2024 | DSS_onset | blood | multi | outpatient | VN+TH | Lasso LR | 0.789 | — | — | Hct, plt, AST | 1 | no | partial |
| Madewell_SEDSS | 2025 | severe_dengue | blood | 1708 | sentinel | Puerto Rico | CatBoost | 0.971 | — | — | 40 vars | 1 | no | no |
| Vo_PICU | 2025 | mortality | blood+proc | 1278 | PICU DSS | Vietnam | RF/XGB | ~0.97 | — | — | INR, lactate, AST, VIS | 1-2 | no | no |
| Fahmi | 2020 | DF/DHF/DSS | blood | 14019 | registry | Indonesia | MLP | — | — | — | 16 clinical | 1 | no | no |
| Lee | 2025 | severe_dengue | blood | 257 | pediatric | Thailand | LR/SEM | 0.65-0.85 | — | — | day-1 labs | 1 | no | no |
| Taiwan | — | severe_dengue | blood+sero | 798 | hospital | Taiwan | ANN | 0.83 | — | — | NS1, IgM/IgG | 2 | no | no |
| Ming_PPG | 2024 | deterioration | procedures | 80k+ | hospitalized | Vietnam | STF | 0.83/0.72 | — | — | PPG, NEWS2 | 2 | no | no |
| PPG_volume | 2024 | pre_shock | procedures | 250 | severe | Vietnam | CNN+RF | — | 0.81 | 0.70 | PPG waveform | 2 | no | no |
| WHO_signs | 2009 | severe | procedures | — | guideline | global | rule | ~0.74 | — | — | warning signs | 2 | — | yes |
| Serial_US | — | severe | scans | — | bedside | — | clinical | — | — | ~0.90 NPV | ascites, effusion | 2 | no | no |

**Primary benchmark for this project:** VITAL_CDSS (ANN AUROC 0.82).

See [literature-review.md](literature-review.md) for narrative synthesis.
