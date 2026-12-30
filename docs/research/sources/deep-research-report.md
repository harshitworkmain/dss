# Executive Summary  
Early prediction of dengue shock syndrome (DSS) – a severe, life-threatening complication of dengue fever – is critical for timely interventions. Clinically, DSS is defined by severe plasma leakage leading to hypovolemia (e.g. narrow pulse pressure ≤20 mm Hg or hypotension). Traditional warning signs (abdominal pain, persistent vomiting, bleeding, restlessness, hepatomegaly) have limited sensitivity/specificity. Recent studies leverage diverse data (laboratory tests, vital signs, imaging, wearable signals) and advanced AI models to improve risk stratification. State-of-the-art results come from ensemble and deep‐learning models: e.g. gradient‐boosting (CatBoost, XGBoost, LightGBM) achieved AUC ≈ 0.97 in Puerto Rico surveillance data, while models on a Vietnamese pediatric cohort reached AUC ≈ 0.945. Key predictive features include hemoconcentration (rise in hematocrit ≥20%), thrombocytopenia (low platelets), leukopenia, elevated liver enzymes (AST/ALT), coagulopathy (elevated PT/INR, APTT), metabolic acidosis (low pH, high lactate), and signs of vascular leakage (ascites, pleural effusion). Multimodal inputs (tabular labs, time-series vitals, imaging) and techniques like SMOTE for imbalance, time-series models (LSTM, transformers), attention mechanisms, and explainability (SHAP) have been applied. However, gaps remain: most work is retrospective, few models integrate imaging, and uncertainty/federation/domain-robustness are underexplored. We recommend future work on multimodal fusion (e.g. combining lab data with ultrasound/PPG signals), early-warning transformers on wearables, uncertainty quantification, and federated learning for privacy. Proposed experiments should use stratified splits, robust cross-validation, and ablation (removing feature groups). Outcome metrics include AUC, sensitivity/specificity, PPV/NPV, and calibration. Baseline comparisons should include logistic regression and WHO warning‐sign rules. Regulatory integration will demand prospective validation and explainability to gain clinical trust.

## 1. Clinical Background and Problem Definition  
Dengue is a mosquito-borne virus affecting hundreds of millions annually. Severe dengue (WHO 2009 classification) includes DSS, characterized by *“severe vascular leakage and pulse pressure ≤20 mm Hg”*. Children are most vulnerable, and DSS carries high mortality if untreated. Early recognition of patients at risk of DSS is crucial to guide fluid resuscitation and monitoring. WHO warning signs (e.g. abdominal pain, persistent vomiting, mucosal bleeding, restlessness, hepatomegaly) are used clinically, but have low specificity/sensitivity. For example, individual signs like abdominal pain had only ~79% sensitivity and ~48% specificity. Thus, predictive models using routinely collected data may improve triage and resource allocation.

**Clinical criteria:** DSS is defined by evidence of shock (e.g. hypotension or narrow pulse pressure) alongside dengue diagnosis. For example, Glück (NEJM Clinician) notes DSS as shock with **PP ≤20 mmHg**. Other criteria include cold clammy skin, delayed capillary refill, oliguria, and organ dysfunction (renal failure, encephalopathy). Features like rising hematocrit (hemoconcentration) and rapidly falling platelets precede shock.

## 2. Relevant Clinical Features and Data Types  

### 2.1 Laboratory Features  
- **Complete Blood Count (CBC):**  
  - *Hematocrit (HCT):* Hemoconcentration (≥20% rise from baseline) is a hallmark of plasma leakage/shock.  
  - *Platelet count:* Acute thrombocytopenia (platelets < 100×10^3/µL) signals high bleeding and shock risk. Low platelets featured prominently in predictive models.  
  - *White blood cells (WBC):* Leukopenia (<4×10^3/µL) was a top predictor in one cohort.  

- **Virology/Serology:** Confirmatory tests (NS1 antigen, RT-PCR, IgM/IgG) establish dengue but have limited use in severity prediction beyond confirming acute infection.

- **Liver Function Tests (LFTs):** Transaminitis (elevated AST/ALT) is common in severe dengue. In one pediatric nomogram, AST was among the top predictors. Chronic liver disease or acute hepatitis heightens risk.

- **Coagulation Profile:** Prolonged **PT/INR** or **APTT** indicates consumptive coagulopathy. In the Cureus study, APTT and fibrinogen were key features for predicting DSS. Elevated INR and need for platelet transfusions were mortality predictors.

- **Arterial Blood Gas (ABG):** Metabolic acidosis (low pH) and **lactate** reflect tissue hypoperfusion in shock. High lactate was a strong mortality predictor in DSS, indicating its potential as a feature. 

### 2.2 Vital Signs and Clinical Tests  
- **Blood pressure (BP):** Narrowing pulse pressure (≤20 mm Hg) or frank hypotension is a direct sign of DSS.  
- **Heart rate and shock index:** Tachycardia and shock index (HR/SBP) can indicate early shock.  
- **Capillary refill time:** Prolonged refill (>2 sec) signals poor perfusion.  
- **Urine output:** Oliguria (<0.5 mL/kg/hr) suggests hypoperfusion. Continuous monitoring (e.g. via catheter) provides high-resolution time-series data.  

- **Tourniquet Test:** A clinical test for capillary fragility. Positive test (numerous petechiae after 5 min cuff) suggests plasma leakage/hemorrhagic tendency. Not commonly used in predictive models but part of WHO criteria.

### 2.3 Imaging and Other Data  
- **Ultrasound (abdomen/chest):** Detects plasma leak signs (ascites, pleural effusion, gallbladder wall thickening, pericardial effusion, hepatomegaly, splenomegaly). These findings correlate with impending shock.  
- **Chest X-ray:** Identifies pleural effusion or pulmonary edema from leak.  
- **CT/MRI (rarely):** May detect brain or organ edema in complications (encephalopathy, hepatic necrosis). Generally not first-line.  
- **Wearable signals:** Emerging sources such as photoplethysmography (PPG) can infer stroke volume or perfusion. Recent work (OUCRU 2025) used PPG + vitals with a transformer model to predict severe dengue ~2 hours before shock.  
- **Clinical notes (text):** Symptoms documented by clinicians (e.g. “lethargic,” “vomiting 5x/day”) could be mined with natural language processing (NLP) for additional features. 

### 2.4 Data Modalities  
These features yield multimodal data:  
- **Tabular:** Baseline labs (CBC, LFTs, serology, coags) and demographics.  
- **Time-series:** Vital sign trends (BP, HR), laboratory trajectories (e.g. daily platelets/HCT), fluid balance, oxygen saturation (SpO2).  
- **Images:** Ultrasound and X-ray scans (could use CNNs for feature extraction).  
- **Text:** Clinical notes or radiology reports for symptoms or findings.  

Clinical datasets thus include structured numeric data and potentially images or text.  

## 3. Datasets and Cohorts  
Public and institutional datasets are scarce. Key examples:  

| **Dataset (Population)**             | **Description**                                                   | **Modality/Features**                                       | **Size & Demographics**           | **Availability**                        |
|--------------------------------------|-------------------------------------------------------------------|-------------------------------------------------------------|-----------------------------------|-----------------------------------------|
| **SEDSS (Puerto Rico)**| Sentinel Enhanced Dengue Surveillance, 5 hospitals (2012–2024)    | 40+ clinical/lab features (demographics, CBC, serology, etc) | 1708 confirmed cases (24.3% severe) | Not public (CDC data)                  |
| **Vietnam Pediatric Cohort**| Prospective hospital study (HCMC, 2001–2009)                  | Daily CBC (HCT, platelets), vitals, symptoms                | 2301 children (6% developed DSS)   | Public (PLOS NTD study; data on figshare) |
| **Vietnam Hospital Cohort** | Can Tho Children’s Hospital (2020–22)                         | Admission labs (albumin, AST, fibrinogen, APTT, etc)        | 230 children (prospective)       | Not public                               |
| **Vietnam PICU (DSS Mortality)**| Tertiary Children’s Hospital, HCMC (2013–22)              | Clinical/lab of DSS patients, organ support measures        | n≈400 (3% mortality)             | Not public                               |
| **Kaggle Dengue Dataset**   | Synthetic/aggregated records (source: Hasan Kaggle)        | Hematology-driven (platelets, HCT, WBC, Hb)                 | 1450 cases                       | Public (Kaggle)                         |
| **Other/Forecast**                    | E.g. regional surveillance (Bangladesh, Malaysia) for outbreak prediction; not patient-level. | Epidemiologic, weather (not individual clinical).           | Varies                           | Public (WHO, meteorological data)        |

Many studies use proprietary clinical data or small cohorts. The 2301 Vietnamese dataset is widely cited for DSS research (and was the basis for nomograms and ML studies). Very few multi-center or large “real world” datasets exist. Ethical/privacy concerns limit data sharing.

## 4. Data Preprocessing and Feature Engineering  
- **Missing data:** Common in hospital records. Strategies include imputation (mean/median, KNN) or model-based imputation. For time-series labs, forward/backward filling or interpolation may be used. Imputation can risk bias (e.g. worse-off patients may have more measurements).  
- **Class imbalance:** DSS is relatively rare (e.g. ~6% in lam et al., 24% in severe dengue). Techniques like *SMOTE* (synthetic minority oversampling) and *random undersampling* have been used. For example, Madhukala et al. combined SMOTE with XGBoost to reach F1≈0.9597 on the imbalanced 2301-child dataset. Balancing should be done only on training folds to avoid data leakage.  
- **Normalization/Scaling:** Lab values (e.g. platelets, enzymes) can have wide ranges; standardization (z-score) or min-max scaling is typical for ML models.  
- **Feature selection:** Methods like recursive feature elimination (RFECV) or univariate tests can reduce dimensionality. For instance, Madhukala et al. reduced 40+ features to ~7 key predictors (age, weight, days of illness, temp, HCT, platelet, vomiting). Nguyen et al. used the top-5 features (albumin, APTT, fibrinogen, AST, platelets) in their final nomogram. Feature engineering may include deriving pulse pressure (SBP–DBP) or shock index, and time-based features (e.g. day of illness).  
- **Temporal data handling:** For longitudinal vitals/labs, one can summarize (min/max, trend) or use sequence models (RNN/LSTM). Lam et al. showed that *serial daily* platelets improved prediction over baseline alone, implying value in temporal patterns. Models like LSTM/Transformer can directly consume multivariate time-series (see Section 6).  
- **Data augmentation:** Less common, but could synthetically generate signals or images (e.g. elastic transformations of ultrasound). For tabular data, generative models or SMOTE variants serve a similar purpose.

## 5. Machine Learning Models for DSS Prediction  

### 5.1 Traditional Machine Learning  
- **Logistic Regression (LR):** Simple baseline; often used with hand-selected predictors. E.g. Lam *et al.* built logistic models on the 2301 dataset (achieving modest discrimination). LR is interpretable but may underfit complex patterns.  
- **Decision Trees / Random Forest (RF):** RF captures non-linear interactions and rank features by importance. In DSS mortality prediction, RF was among the best-performing models. In pediatric DSS detection, an RF achieved AUROC≈0.945.  
- **Support Vector Machine (SVM):** Good for high-dimensional data; used by Madhukala et al. on the Vietnamese DSS set. Their SVM reached AUROC≈0.9889 (slightly above XGBoost) on balanced data.  
- **k-Nearest Neighbors (kNN):** Sometimes used; e.g. used for imputation by Madhukala and as a classifier (usually overshadowed by ensembles).  
- **Naïve Bayes:** Rarely used in recent studies; assumption of feature independence often violated in clinical data.  

- **Ensemble Boosting:**  
  - *AdaBoost*, *Gradient Boosting*, *XGBoost*, *CatBoost*, *LightGBM* all saw use. Madewell et al. (Puerto Rico data) found gradient boosting models (CatBoost) best, with AUROC≈0.971.  
  - XGBoost is popular: in DSS severity classification (Vietnam 2301 children), XGB (with SMOTE) achieved AUROC≈0.9848.  
  - LightGBM/CatBoost can handle categorical features and missingness efficiently.

  Ensembles often outperform single models at the cost of some interpretability. Feature importance (e.g. gain) or SHAP values can help explain boosted models.

### 5.2 Deep Learning  
- **Multilayer Perceptron (MLP):** Simple feed-forward nets for tabular data. Rarely outperforms boosted trees on limited clinical data. An ANN was included by Madewell et al. but did not beat CatBoost.  
- **Convolutional Neural Networks (CNN):** Applied to imaging data. For example, a CNN on ultrasound or chest X-ray could identify effusions or organ swelling. A *stacked CNN-RNN* has been proposed using images and labs (though peer-reviewed examples are scarce). The literature on imaging for dengue severity is limited. One could use pretrained CNNs (e.g. ResNet) fine-tuned on labeled dengue ultrasound scans (if such datasets exist).  
- **Recurrent Neural Networks (RNN/LSTM/GRU):** For sequential data (vitals or lab trends). Few studies published specifically on vital-sign sequences for DSS. However, Lam et al. highlighted the importance of daily laboratory trajectories. An LSTM could intake daily HCT/platelet values to predict shock. Likewise, an LSTM on minute-by-minute vitals (from ICU monitors) could identify decompensation patterns. One example: OUCRU’s transformer model likely ingested PPG waveforms (time-series).

- **Transformers and Attention:** Modern architectures with self-attention can handle heterogeneous sequences. The OUCRU article described a *transformer model combining PPG signals and clinical data* that predicted severe dengue 2 hours in advance with ~80% accuracy. Transformers can handle irregular time-series (via time embedding) or long-range dependencies (e.g. labs over days). No published transformer-based DSS model is known besides this news report, but this approach is promising.  

- **Multi-modal Fusion Models:** Combining different data modalities (e.g. tabular + image + signal) can improve accuracy. Possible architectures include:
  - *Concatenation* of features from separate subnetworks (e.g. CNN for ultrasound + MLP for labs) feeding a final classifier.  
  - *Attention-based fusion* or *late fusion* ensembles.  
  - *Graph Neural Networks (GNNs):* Not yet applied to dengue, but one could conceive a patient graph (nodes = lab trends, vitals, symptoms) with GNN to capture interactions.

- **Reinforcement Learning (RL):** RL has been used for treatment planning (e.g. fluid management) in critical care, but no known RL applied to dengue decision-making is published. One could imagine an RL agent suggesting fluid boluses or transfers, but this is speculative and beyond current literature.  

### 5.3 Performance and Reproducibility  
Performance metrics reported include ROC‐AUC, accuracy, sensitivity, specificity, precision, F1-score, NPV, PPV, and calibration. For example:  
- **ROC-AUC:** Gold standard metric. Madewell et al. report CatBoost AUC=0.971 (severe dengue). Nguyen et al. report RF AUC=0.945 (DSS risk).  
- **Sensitivity/Specificity:** Models often aim high sensitivity (to catch all DSS) at the cost of some specificity. Nguyen’s RF had sens≈0.894, spec≈0.976.  
- **F1-score:** Used for imbalanced classes. Madhukala’s balanced models achieved F1≈0.9597.  
- **Calibration:** Rarely reported, but critical for risk scores. The Cureus nomogram assessed calibration curves.  

All cited studies are peer-reviewed or published in reputable venues. Most code/datasets are not public, so reproducibility is limited. Nguyen et al. (Cureus) is CC-BY open access, as is Madhukala’s conference paper. 

## 6. System Architecture (Proposed)  
A prototypical AI system for DSS risk would integrate multiple data streams:

```mermaid
flowchart LR
    subgraph Inputs
      L[Laboratory Data] ---\
      V[Vital Signs (time-series)] ---|
      I[Imaging (US/X-ray)] ---|--> M[Feature Extractors]
      T[Clinical Notes (text)]---/
    end
    M --> C[ML Model (e.g. ensemble/NN)]
    C --> O[Risk Score / Alert]
    O --> Clinician[Clinical Decision Support]
```

- *Laboratory Data:* CBC, LFT, coags, etc. (tabular).
- *Vital Signs:* Continuous BP, HR, SpO2, urine output (time-series).
- *Imaging:* Ultrasound images of abdomen/chest, to be processed by CNN.  
- *Clinical Notes:* NLP features (e.g. presence of “vomiting”, “bleeding”).  
- *ML Model:* Could be a gradient-boosted ensemble for static features and an LSTM or Transformer for sequences, possibly combined via late fusion.  
- *Output:* A risk score, probability of developing DSS in the next Δt, with explanations (e.g. SHAP feature contributions), delivered via dashboard or alert.

This multimodal AI should ideally run in real-time on hospital servers or edge devices, with user feedback for continuous learning.

## 7. Comparative Model and Dataset Table  

| **Study / Model**         | **Input Modalities**                                       | **Data (Population)**                          | **Performance**                                          | **Notes** |
|---------------------------|------------------------------------------------------------|-----------------------------------------------|----------------------------------------------------------|-----------|
| Madewell *et al.*, 2025  | Clinical + lab (40 variables)                 | Puerto Rico SEDSS (n=1708, 24.3% severe dengue) | CatBoost AUC=0.971; Sens/Spec not reported for ML  | Outperformed WHO warning signs (AUC≈0.74). |
| Nguyen *et al.*, 2025   | Static labs (albumin, AST, APTT, fibrinogen, platelets) + demographics | Vietnamese children (n=230)              | Random Forest: AUC=0.945; Acc=0.951; Sens=0.894; Spec=0.976 | CC-BY open access; nomogram produced. |
| Madhukala & Perera, 2024| Static lab & clinical (selected features)        | Vietnamese DSS (5–15 y, n=2301)             | XGBoost: AUC=0.9848; SVM: AUC=0.9889; F1=0.9597 (with SMOTE) | Public dataset (Lam *et al.*, 2017); imputed missing with kNN. |
| Vo *et al.*, 2025     | Clinical/lab in PICU (age, co-morbidity, labs, support)  | Vietnamese PICU DSS (children)               | RF & XGBoost best; mortality rate 3% | Predicted in-hospital death; key predictors include age, lactate, INR. |
| Niazi & Momand, 2026 | Static hematology (HCT, WBC, platelets, Hb)         | Dengue (Kaggle dataset, n=1450)              | XGBoost: Precision=0.641, F1=0.59; (multiclass: minor/moderate/severe) | Kaggle data (synthetic/aggregated); highlights WBC, HCT, platelets via SHAP. |
| OUCRU 2025        | Wearable PPG + clinical                        | Vietnam data (>20 yrs)                        | Transformer: ~80% accuracy (severe↑2h ahead) | Early results (non-peer-review); highlights wearables and DL. |

*Table notes:* The above table summarizes key published models/datasets. Metrics are not directly comparable (different tasks/populations), but illustrate current state-of-art. LR and simple baselines (not shown) generally score lower (e.g. combined WHO signs had AUC≈0.74).  

## 8. Explainability and Uncertainty  
Given clinical stakes, model explainability is crucial. Many studies employed feature-importance or SHAP analyses:  
- Madewell *et al.* identified hemoconcentration, leukopenia, and day of illness as top predictors.  
- Nguyen *et al.* listed five lab predictors for their nomogram.  
- Niazi & Momand used SHAP to find WBC, HCT, platelets as most salient.  
- These explainability tools (SHAP/LIME) should be standard to build trust.  

Uncertainty quantification (e.g. Bayesian NNs, Monte Carlo dropout, deep ensembles) is rarely reported in literature but highly recommended. Calibrated probabilities (via isotonic regression) would allow clinicians to interpret risk scores meaningfully.  

## 9. Gaps and Future Directions  

- **Multimodal Integration:** Few studies combine imaging or continuous sensor data with labs. Future work should fuse ultrasound or wearable PPG with tabular models (e.g. via hybrid CNN-RNN architectures) to capture leakage and hemodynamics.  

- **Early Warning Systems:** Models predicting *minutes to hours* before shock (as the OUCRU work) are valuable. Pre-emptive alerts based on evolving vitals and PPG should be developed and tested.  

- **Explainability & Trust:** More work on clinician-in-the-loop designs and user-friendly visualizations (e.g. SHAP dashboards) is needed.  

- **Federated Learning / Privacy:** Real-world deployment requires sharing models across hospitals without centralizing data. FL approaches for DSS prediction have not been explored but could address privacy and domain differences.  

- **Domain Adaptation & External Validation:** Models often train on single centers/cohorts. Algorithms must be validated across geographies (e.g. Asia vs. Latin America) and against all dengue serotypes. Adapting models trained on pediatric data to adults (and vice versa) is a challenge.  

- **Prospective Trials:** Most work is retrospective. Prospective pilot studies (deploying an AI tool in clinics) are essential to measure impact on outcomes and adjust for workflow.  

- **Regulatory Pathways:** Align models with FDA/EMA guidelines for Software as Medical Device (SaMD): emphasize robustness, auditability, and fairness (no bias by age/gender).  

- **Reinforcement Learning for Treatment:** Exploring RL for fluid therapy protocols could be novel, though data scarcity is a barrier.  

## 10. Experimental Design Recommendations  

- **Data Splitting:** Use *stratified* train/val/test splits (e.g. 5-fold cross-validation) to preserve severe vs non-severe ratios. For temporal data, ensure no leakage (e.g. use last year for test, earlier for train).  

- **Cross-validation:** Nested CV for hyperparameter tuning to avoid overfitting.  

- **Evaluation Metrics:** Report AUC (with 95% CI), sensitivity, specificity, PPV, NPV, F1-score, and calibration (Brier score). Provide confusion matrices at clinical thresholds. Compare against clinical baselines (e.g. WHO warning-sign rule, or simple index like HCT increase alone).  

- **Baselines:** Include logistic regression and decision trees as simple baselines. Also test an “expert” rule (e.g. if ≥3 warning signs).  

- **Ablation Studies:** Systematically remove groups of features (e.g. labs vs vitals vs demographics) to assess their contribution. For example, Madewell et al. showed CatBoost AUC dropped minimally from 0.971 to 0.967 even without hemoconcentration/leukopenia, highlighting robustness.  

- **Sample Size / Power:** Given DSS prevalence ~5–25%, thousands of patients are ideal. Power analysis should aim to detect AUC≥0.85 vs. 0.5 null with α=0.05, β=0.20. (Roughly, n≈200–400 severe cases may suffice.) Smaller studies risk overfitting.  

- **Deployment & Validation:** After retrospective validation, plan a prospective observational study (e.g. shadow mode) to test real-time performance. Collect user feedback for usability. Eventually, randomized trials (AI-assisted care vs. standard) could assess impact on outcomes (e.g. time to intervention, ICU admission rate).

- **Regulatory and Ethical:** Follow HIPAA/GDPR for data, ensure deidentification. Pre-register study protocols. Develop risk mitigation for false positives/negatives. Engage clinicians in design to ensure interpretability.

## 11. Conclusion  
AI models for DSS prediction are maturing: ensemble methods on rich clinical data yield high accuracy, and new deep-learning approaches promise real-time warnings. Nevertheless, most work remains retrospective and siloed. Key opportunities include truly multimodal systems, explainable AI in practice, and rigorous validation in diverse settings. By following robust experimental designs and addressing clinical integration, future research can move toward AI tools that reliably augment dengue care and save lives.  

**References:** Key references are cited inline (see above). For further reading on DSS criteria, see WHO Dengue Guidelines; for datasets, see Lam *et al.* PLOS NTD 2017; for ML models, see Madewell *et al.* 2025, Nguyen *et al.* 2025, Madhukala & Perera 2024, Vo *et al.* 2025, Niazi & Momand 2026, and OUCRU news 2025.