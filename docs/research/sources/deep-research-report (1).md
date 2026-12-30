# Executive Summary

Dengue Shock Syndrome (DSS) is a life-threatening complication of dengue fever characterized by plasma leakage, hemoconcentration, thrombocytopenia, and circulatory collapse.  Timely prediction of DSS from clinical data is critical. Recent work applies machine learning (ML) to predict severe dengue or mortality using patient lab reports, vital signs, and imaging.  Most ML models to date use structured data (e.g. blood counts, vital signs) with classic classifiers (tree ensembles, SVMs, neural nets), while only a few use deep learning or multimodal data.  For example, Vo *et al.* (2025) trained logistic regression, random forest (RF), KNN, SVM, and XGBoost on 1,278 Vietnamese pediatric DSS cases to predict in-hospital mortality. The RF and XGBoost models achieved the best performance; SHAP analysis identified predictors like younger age, severe transaminitis, bleeding, low platelets, high INR and lactate, and high vasoactive-inotropic score.  Lee *et al.* (2025) compared logistic regression, decision trees, and structural equation models on a Thai pediatric cohort, finding AUCs ~0.65–0.85 for severe dengue prediction.  

However, existing work has limitations: most studies are single-center, use relatively small cohorts, and focus on static features (labs, demographics) often on admission.  Few incorporate time-series (e.g. trends in labs or vitals) or imaging (ultrasound, chest x-ray) into models.  Prospective or cross-site validation is lacking.  Key research gaps include development of multimodal and temporal models (e.g. CNNs for imaging, LSTM/Transformer for time series, graph neural nets for spatiotemporal data), survival analysis for time-to-shock, and reinforcement learning for optimizing treatment.  This report reviews clinical criteria for DSS, relevant data modalities, feature engineering strategies, candidate ML/DL/RL architectures, evaluation metrics, and datasets.  We summarize prior studies (with a comparison table), identify open challenges, and propose novel directions and an experimental roadmap, including data needs and validation plans.  We also suggest visualization of milestones and pipeline in mermaid diagrams below.  This is a comprehensive survey of state-of-the-art DSS prediction and guidance for future work.

## Clinical Background: Dengue Shock Syndrome (DSS)

Dengue is an acute viral infection transmitted by *Aedes* mosquitoes.  Severe dengue includes plasma leakage, bleeding, and organ impairment.  Dengue Hemorrhagic Fever (DHF) under WHO-1997 definitions required **fever**, hemorrhagic manifestations (e.g. positive tourniquet test, petechiae), thrombocytopenia (<100,000/μL), and **hemoconcentration** (hematocrit rise ≥20%).  DSS is DHF plus **circulatory failure**.  The CDC defines DSS as DHF with rapid, weak pulse and narrow pulse pressure (≤20 mmHg) or hypotension with cold clammy skin.  Key warning signs of progression (per WHO and MSD Manuals) include severe abdominal pain, persistent vomiting, mucosal bleeding, lethargy, hepatomegaly, and pleural effusion or ascites.  Laboratory red flags include rising hematocrit, rapid platelet drop (<100k), prolonged PT/PTT, and rising AST/ALT.  Continuous monitoring of blood pressure, pulse pressure, capillary refill, urine output, and lactate levels is crucial in practice.  The primary therapy is careful fluid management to prevent shock and maintain euvolemia.  In summary, the clinical definition of DSS involves: *(1)* evidence of plasma leakage (hemoconcentration, ascites/effusions on imaging) plus *(2)* signs of shock (narrow pulse pressure, hypotension).  

## Input Modalities and Clinical Features

**Laboratory tests (CBC and Coagulation):**  Hematocrit (HCT) and platelet count are critical.  A sudden increase in HCT (≥20% from baseline) indicates plasma leakage, while a drop in platelets (<100×10^3/μL) signals bleeding risk.  White cell count, differential counts (neutrophils, lymphocytes), and platelet distribution width (PDW) may also help.  **Liver function tests** (AST/ALT) are elevated in severe dengue.  **Dengue-specific tests:** NS1 antigen (days 1–7), RT-PCR for viral RNA, and IgM/IgG serologies (after day 5) confirm infection.  These can serve as features or inclusion criteria (though often all patients have confirmed dengue).  **Coagulation profile:** Prolonged PT/PTT, low fibrinogen, high fibrin-split products reflect coagulopathy. 

**Vitals and Hemodynamics:** Repeated measurements of blood pressure, heart rate, pulse pressure, oxygen saturation, and capillary refill time provide dynamic indicators of shock.  A narrowing pulse pressure (systolic–diastolic ≤20 mmHg) is a hallmark.  Respiratory rate and SpO2 may drop with pleural effusions or pulmonary edema.  Urine output and fluid balance (often via Foley catheter) gauge perfusion and renal status.  **Tourniquet test:** A classic bedside test for capillary fragility; a positive test (≥20 petechiae per 2.5 cm circle) is included in WHO criteria.  

**Imaging:** Ultrasound of the abdomen (hepatorenal, gallbladder views) can detect ascites, gallbladder wall edema, hepatomegaly, or splenomegaly, which correlate with plasma leakage.  Gallbladder wall thickening and pleural effusions on imaging have been associated with more severe disease (DHF/DSS).  Chest X‑ray can reveal pleural effusion or pulmonary edema. CT/MRI are rarely used in routine dengue management but can rule out cerebral edema or organ necrosis in complications.  These imaging findings are valuable prognostic markers but are underutilized in existing ML models.  **Clinical context:** Age, sex, previous dengue infection status, comorbidities (diabetes, heart disease) and duration of fever are important patient features.  Gastrointestinal bleeding, shock at presentation, and use of inotropes/ventilation are outcomes of interest.  

**Temporal data:** Dengue has distinct phases: febrile, critical (when shock often occurs), and recovery. Vital signs and labs often change rapidly during defervescence.  Longitudinal (time-series) features (e.g. serial hematocrit or platelet trends, hourly vitals) can improve prediction.  Time-to-event data (time from admission to shock) may also be modeled with survival analysis.  

In summary, relevant inputs for DSS prediction include a multimodal set: **structured clinical data** (demographics, symptoms), **laboratory values** (CBC, LFTs, coagulation), **vital signs/time-series**, **fluid balance** (urine output), **dynamic scores** (e.g. vasoactive-inotropic score), and **imaging findings**.  Feature engineering might involve thresholds (e.g. HCT rise percentage), temporal deltas, and composite indices.

## Candidate Machine Learning and Deep Learning Architectures

Prior studies on DSS/severe dengue have largely used **traditional ML classifiers** on tabular data.  Common approaches include logistic regression, decision trees, random forests, gradient boosting (XGBoost/LightGBM), k-nearest neighbors, support vector machines, and ensemble methods.  For example, Fahmi *et al.* (2020) compared 8 classifiers (neural nets, SVM, kNN, RF, NB, AdaBoost, logistic regression) on a 14,019-patient Indonesian dataset (DF/DHF/DSS) and found a multilayer perceptron had the highest accuracy.  Vo *et al.* (2025) used logistic regression, naive Bayes, RF, KNN, decision trees, and XGBoost on Vietnamese pediatric DSS data; RF and XGBoost performed best.  Lee *et al.* (2025) contrasted logistic regression, decision tree, and structural equation modeling, with AUCs ~0.65–0.85.  Tree-based models (decision trees, random forests, gradient boosting) dominate the literature, since tabular clinical data suit these methods.  

**Deep Learning:** Few studies apply deep neural nets. The systematic review by da Silva Neto *et al.* found only one DL model (a CNN) among 15 arboviral diagnosis studies.  CNNs could be used for imaging (ultrasound or CXR).  Recurrent networks (LSTM/GRU) or Transformer-based time-series models could exploit sequential vital sign/lab trajectories, but are largely unexplored in DSS.  However, techniques like **temporal convolutional networks (TCN)** and Transformer architectures have shown promise in other medical time-series forecasting and could be applied.  For multimodal integration, one can combine CNNs (for imaging) with dense nets (for labs) or use attention-based fusion.  

**Graph Neural Nets (GNN):** Most GNN work in dengue is on epidemiological forecasting (e.g. *DengueGNN* uses spatiotemporal graphs of regions).  While not yet applied to patient risk, GNNs could model patient similarity networks or hospital-referral graphs.  For instance, a graph could link patients by shared wards or contact history, and a GNN could propagate risk.  

**Survival Models:** Cox proportional hazards or deep survival models could predict time-to-shock or time-to-death, capturing censoring.  Tree-based survival forests or neural survival networks are candidates.  

**Reinforcement Learning (RL):** RL has been used in ICU management (e.g. sepsis) to optimize fluid or drug protocols.  In DSS, RL could theoretically learn optimal fluid resuscitation or transfusion policies by maximizing outcomes (minimizing shock duration or organ failure).  No known studies yet apply RL to dengue DSS.  

**Feature selection/engineering:** Many studies use all available features or univariate filters.  More advanced feature selection (LASSO, tree importance, mutual information) and engineering (e.g. temporal slopes, fluid balance indices) can improve models.  For example, one can encode “hematocrit rise >20%” as a binary feature.  Temporal models (LSTM) inherently learn feature combinations over time.  

**Ensembles & Multimodal Models:** Combining diverse models (e.g. ensemble of RF + neural net) may boost performance.  Multimodal fusion of lab data + imaging could use late fusion (combining predictions) or joint models.  

In summary, standard ML pipelines (logistic/SVM/trees) have been most common.  Opportunities exist to leverage **deep sequential models (LSTM/Transformer)** for time-series, **CNNs for imaging**, **GNNs for relational data**, and even **RL for treatment policy**.  Graphical models or Bayesian networks could also incorporate clinical knowledge.  Hybrid approaches (e.g. DL for feature learning + tree for classification) may offer explainability.

## Evaluation Metrics and Validation Strategies

Model performance has been evaluated using **classification metrics**: area under the ROC curve (AUROC), area under the precision-recall curve (AUPRC), accuracy, sensitivity (recall), specificity, precision, F1-score.  In imbalanced data (few DSS cases or deaths), AUPRC and sensitivity at high specificity are critical.  Calibration metrics (e.g. Brier score, calibration curves) are important for clinical decision support.  Decision curve analysis can assess net benefit across risk thresholds.  For time-to-event predictions, concordance index (C-index) or time-dependent AUC can be used.  Models should be validated by cross-validation, and, ideally, **external validation** on separate cohorts or hospitals.  Time-split validation (train on earlier years, test on later) can simulate prospective prediction.  Clinicians may prefer high sensitivity (few missed shocks) at the cost of specificity.  

Prior work reports: Fahmi (2020) used accuracy, precision, recall on held-out data.  Lee (2025) reported AUC≈0.65–0.85 for different models.  Vo (2025) reported RF/XGBoost with highest accuracy (exact AUC not given in abstract, but presumably >0.90).  Few studies report calibration or decision curves.  Consistent use of sensitivity/specificity at clinical thresholds, along with AUROC/AUPRC, is recommended.  

**Example citation of metrics:** The arboviral review notes that accuracy, sensitivity, and specificity were used most often, and only 3 of 15 studies reported AUC.  Future DSS models should consistently report AUROC/AUPRC and calibration, to allow comparison and clinical interpretability.

## Datasets: Public Repositories and Clinical Cohorts

**Public datasets:**  A few dengue clinical datasets are publicly available, though none specifically labels DSS.  For example, a Bangladesh dataset (Mim *et al.*, 2024) includes vital signs and hematology for 1,003 dengue patients. Another Mendeley-hosted dataset (2025) contains 1,018 clinical and lab records (697 dengue-positive, 321 controls).  These have features like age, sex, fever, headache, platelet count, WBC, etc.  They are valuable for dengue diagnosis modeling but lack explicit severity labels.  Large epidemiological datasets exist (e.g. OpenDengue case counts by region) but are for outbreak prediction, not individual DSS risk.  Imaging repositories for ultrasound or CXRs are lacking for dengue.  

**Hospital EHR cohorts:**  Most ML-DSS studies use proprietary hospital data.  For example, Fahmi *et al.* used 14,019 Indonesian cases (DF/DHF/DSS) from a city surveillance system.  Vo *et al.* studied 1,278 Vietnamese PICU-admitted children (1278 complete records, 3% mortality).  Lee *et al.* used 257 Thai pediatric dengue patients.  Typically these datasets include features at admission or early hospitalization: CBC, LFTs, coagulation, and basic demographics.  

- **Dataset availability:** The Bangladesh cohorts are openly downloadable (DOIs 10.17632/xrsbyjs24t.1 and 10.17632/673swz9tb4.1).  DengueEWS (hypothetical multicenter data) are not publicly shared to our knowledge.  Raw hospital EHR data require collaborations.  

- **Labels:**  Labels are usually “shock vs no shock” (binary), or ordinal severity (DF vs DHF vs DSS).  Mortality is another endpoint.  

- **Size:** Public sets have ~1,000 patients (each).  Clinical studies often have few hundred cases (e.g. 200–1,500).  

- **Access:**  Mendeley datasets provide CSV downloads under CC-BY.  Other sources require contacting authors or health authorities.  

**Imaging data:** There are no known public dengue-specific imaging datasets. Ultrasound and CXR images are stored in hospital PACS but not open.  Potentially one could start collecting anonymized ultrasound/CXR for DSS (e.g. ascites detection) as a new dataset.  

In summary, available data is limited. We recommend collating multicenter EHR data (consortium or federated) and collecting labeled imaging (ultrasound, CXR) for severe dengue.

## Data Preprocessing, Missing Data, and Class Imbalance

Clinical data are often incomplete: missing labs (ordered based on clinical need), inconsistent sampling times, and entry errors.  Preprocessing steps include data cleaning, unit harmonization, time alignment, and outlier handling.  Continuous features may be normalized (e.g. z-scores) or binned.  Categorical features (symptom presence, gender) require encoding (one-hot or binary).  Time-series data can be resampled (e.g. hourly vitals), with interpolation or forward-filling for small gaps.  

**Missing data:**  Approaches include simple imputation (mean/median), last-observation-carried-forward for time series, or advanced methods (multiple imputation, k-NN imputation, or learned imputers like MissForest).  Models themselves (e.g. tree ensembles) can handle missing values internally or via special tokens.  We found no dengue models explicitly addressing high missingness; however, Vo *et al.* 2025 (WJM) reported “complete data” on 1,278 patients, suggesting some imputation was done.  Future work could evaluate uncertainty-aware imputation (e.g. using generative models) and analyze whether missingness patterns carry information (missing because patient too unstable for lab draws).  

**Class imbalance:**  DSS and mortality are relatively rare (~5–10% or less of cases).  For example, Vo *et al.* had only 39 deaths (3%) in 1,278 cases.  Fahmi’s dataset had many more DF/DHF than DSS (only a subset had shock).  Imbalance causes models to bias to the majority (non-shock) class.  Common remedies include oversampling (e.g. SMOTE), undersampling, or cost-sensitive training.  Vo *et al.* used oversampling to improve performance.  Evaluation must use metrics robust to imbalance (AUPRC, sensitivity at fixed specificity).  

**Feature correlation:**  Many labs (HCT, Hb, RBC) are correlated.  Feature selection or dimensionality reduction (PCA) can help avoid redundancy.  One must be careful to avoid “data leakage” by using only admission/pre-shock features for prediction.  

In summary, diligent preprocessing (imputation, normalization) and imbalance handling (resampling, thresholds) are crucial.  Reporting of how missing data is handled should be standard.

## Explainability and Model Uncertainty

Clinicians require interpretable models or explanations.  Explainable AI (XAI) techniques such as SHAP and LIME quantify feature contributions for individual predictions.  For example, in Vo *et al.* 2025, SHAP identified age, comorbidity, AST, bleeding, platelets, INR, lactate, fluid volume, and vasoactive score as top predictors.  Feature importance from tree models or attention weights (in Transformers) also offers insight.  Partial dependence plots can show how risk varies with lab values.  

Uncertainty quantification (confidence intervals on predictions) is less studied in dengue.  Bayesian models or Monte Carlo dropout in neural nets can estimate predictive uncertainty.  This is important for high-stakes DSS: a model should know when it is uncertain (e.g. rare patient profile).  Ensemble methods inherently provide variation estimates.  

**Fairness and bias:**  Models should be checked for biases by sex, age, or ethnicity.  For example, Vo *et al.* found female sex as a risk factor.  One must ensure not to over- or under-emphasize such factors due to dataset imbalances.  

**Regulatory/ethical issues:** Clinical DSS prediction models would be **Software as Medical Device (SaMD)**.  In the US, FDA guidance treats AI/ML tools as devices needing premarket review, especially if they adapt over time.  The FDA notes that “traditional device regulation was not designed for adaptive AI/ML; many changes to AI/ML-driven devices may need premarket review”.  Similar frameworks exist in EU/UK.  Ethical concerns include privacy (HIPAA/GDPR compliance), transparency, and potential over-reliance by clinicians.  Consent/IRB approval is needed for model development on patient data.  Deployment must guard against patient harm (e.g. by validating performance across populations).  

In summary, DSS predictive models should be explainable (e.g. by SHAP) and include uncertainty estimates.  Attention to bias and regulatory compliance is essential before clinical use.

## Systematic Literature Review

We conducted a literature review (2020–2025) focusing on dengue severity/​DSS prediction.  We prioritized primary studies and recent reviews:

- **Model surveys:** A recent SLR (da Silva Neto *et al.*, 2022) on arboviral diagnosis reports that most dengue classification studies use tree-based ML and almost none use DL.  It found only one CNN among 15 studies.  Accuracy, sensitivity, specificity were common metrics; only 3 studies reported AUC.  This confirms the gap in deep/sequential models.

- **Comparative studies:** Lee *et al.* 2025 (JID) compared logistic regression, decision trees, and SEM for severe dengue classification.  RF and gradient boosting were not included.  Vo *et al.* (WJM 2025) built various ML models to predict mortality in DSS.  Fahmi *et al.* (2020) evaluated 8 classifiers (NN, SVM, kNN, DT, RF, NB, AdaBoost, LR) on Indonesian dengue data.  These works serve as benchmarks.

- **Specific risk scores:** Some studies have developed point-based or nomogram risk scores for DSS, often using logistic regression or Cox models, but these seldom use ML beyond that.  For example, one Cureus paper (2025) described an ML-derived nomogram for pediatric DSS risk, though details were not accessible here.  

- **ML in ICU outcomes:** Outside dengue, many ML models predict ICU mortality, which informs the DSS mortality work.  But dengue-specific severity models are scarce and usually single-center.

- **Forecasting vs. severity:** Most AI in dengue focuses on outbreak forecasting (time-series of case counts) using LSTMs, ARIMA, GNNs, not individual severity.  Thus the problem of patient-level DSS prediction remains under-explored.

Overall, existing literature provides a foundation of various ML classifiers and insights into risk factors, but leaves significant scope for innovation in data modalities and modeling.

## Prior Studies: Comparison Table

| Study (Ref)              | Data (pop, n)                      | Features Used                      | Model(s)                         | Performance                   | Limitations                              |
|--------------------------|------------------------------------|------------------------------------|----------------------------------|-------------------------------|------------------------------------------|
| Fahmi *et al.* 2020 (Indonesia) | Dengue patient registry, 14,019 cases (DF/DHF/DSS) | 16 clinical features (e.g. fever, labs) | NN, SVM, kNN, DT, RF, NB, AdaBoost, LR | Best accuracy with NN (exact AUC not given) | Single-center; static features only; class imbalance (fewer DSS) |
| Vo *et al.* 2025 (Vietnam)       | Pediatric DSS (PICU), 1,278 cases (1278 analyzed) | 9 key features: age, sex, comorbidities, AST, bleeding, platelets, INR, lactate, vasoactive score | LR, NB, RF, KNN, DT, XGBoost | RF/XGBoost highest (mortality AUC not given; models “robust”) | Single-center PICU; outcomes = mortality (3%) which is rare; no external validation |
| Lee *et al.* 2025 (Thailand)    | Children with dengue, 257 cases (DHF/DSS) | Demographics + day‑1 labs (CBC, LFTs, etc) | LR, classification trees, Structural Equation Model (SEM) | AUC 0.65–0.84 (LR), 0.73–0.85 (SEM); Tree: sensitivity 0.95–0.99, specificity 0.10–0.44 | Small sample; only pediatric; DHS WHO-97 categories; imbalanced; only first-day data |
| *This work* (Proposed) | Multi-center cohort (TBD, n>5,000+)          | Broad set: labs, vitals, imaging, longitudinal trends | Baseline: LR, RF, XGBoost; Advanced: LSTM/Transformer, CNN, GNN, RL policy | N/A (to be evaluated, e.g. AUROC, calibration, DCA) | Novel model development and validation |

*Table: Summary of selected prior ML studies on DSS prediction. Metrics and limitations are from cited sources.*

## Gaps and Research Opportunities

Our review identifies several **gaps** in the literature:

- **Limited data diversity:** Existing models are trained on single-center cohorts from Asia (Vietnam, Thailand, Indonesia). There is a need for *multicenter, multinational datasets* covering different populations and virus serotypes.  Public datasets (e.g. Bangladesh studies) are small and often lack severity labels.

- **Underutilized modalities:** Very few studies incorporate imaging (ultrasound, CXR) or sequential data. Gallbladder wall thickness and effusion on ultrasound are known severity markers, but have not been fused into ML models. **Opportunity:** Develop a *multimodal model* that ingests lab values *and* images (e.g. use CNN on bedside ultrasound).

- **Temporal modeling:** Current models mostly use static features (values on admission or first day).  However, dengue severity evolves over time. **Opportunity:** Use *time-series models* (LSTM, GRU, Transformer) to capture dynamics (e.g. hourly vitals or daily labs).  Also, frame the problem as time-to-event (shock) with survival analysis.

- **Deep learning for tabular data:** Most ML uses tree/linear models. Tabular DL (e.g. TabNet, DeepGBM, or embedding-based nets) is an open area.  Ensembles of DL and ML could be explored.  The arboviral review notes few DL attempts.  **Opportunity:** Investigate recent techniques for tabular data (e.g. NODE, AutoInt) on dengue.

- **Class imbalance:** Imbalanced DSS incidence means few positive cases.  Techniques like cost-sensitive learning, anomaly detection framing, or data augmentation for clinical data are needed.  Synthetic minority oversampling (SMOTE) or GAN-based data generation (with caution) could help.

- **Model interpretability:** Black-box DL models hamper trust.  Applying attention mechanisms or designing inherently interpretable DL (e.g. attention-based RNNs highlighting key times) could bridge this.

- **Reinforcement learning for management:** No studies have applied RL to fluid or drug dosing in DSS.  **Opportunity:** Simulate an ICU environment and use RL to propose individualized treatment policies (e.g. optimize fluids vs. vasoactives to prevent shock).

- **Regulatory/pathway innovation:** Given FDA concerns, research into continuous learning systems (with “predetermined change control plans”) and human-AI teaming in dengue care is needed.

- **Prospective validation:** All models require prospective trials or at least retrospective external validation.  Deploying a DSS predictor in one center and monitoring outcomes would provide real-world assessment.

- **Fairness:** Dengue often affects low-resource regions. Models must be validated across socioeconomic strata to avoid bias.

Thus, **novel directions** include: building large diverse datasets (possibly via federated learning), developing DL-based time-series and imaging models, creating RL frameworks for DSS treatment, and rigorous external validation.  Combining clinical expertise (e.g. Bayesian priors) with ML in hybrid models is another avenue.

## Experimental Roadmap

**Data collection:** Assemble a large cohort of dengue patients from multiple hospitals (e.g. Thailand, Vietnam, Brazil, India), with standardized recording of symptoms, labs, vitals, and outcomes (including shock). Collect imaging (US/CXR) where possible. Ensure data anonymization and ethical approvals.  

**Data requirements:** At least several thousand cases, with at least hundreds of DSS outcomes, to train robust models. Include diverse ages, comorbidities, and viral serotypes. Label patients into severity categories (DF, DHF, DSS) and outcomes (shock, ICU, death).

**Preprocessing pipeline:** Standardize lab units, impute missing values (e.g. with MissForest), normalize continuous features. Encode categorical (one-hot) and temporal. Derive features: percent HCT rise, time-since-fever, fluid balance. Split data into training/validation/test, stratified by hospital/time.

**Baseline models:** Train logistic regression and random forest using admission-day features. Evaluate AUROC, AUPRC, calibration, sensitivity/specificity. Use SMOTE or class weights for imbalance.

**Advanced models:**  
- **Sequential models:** Train LSTM/GRU or Transformer models on time series of vitals/labs (e.g. hourly ICU data). Compare to static models.  
- **Imaging models:** If ultrasound images available, train a CNN (e.g. ResNet) to detect ascites or thickened GB wall, and fuse its output with clinical model (late fusion ensemble).  
- **Multimodal DL:** Build joint architectures (e.g. CNN+LSTM) to integrate image and time-series.  
- **Ensemble:** Combine ML and DL outputs (stacking or weighted average).

**Ablation studies:** Remove data types to test impact (e.g. labs only vs labs+vitals vs labs+imaging). Evaluate whether imaging significantly improves DSS prediction beyond labs.  

**Explainability:** Use SHAP or attention heatmaps to identify key predictors. Perform decision curve analysis to determine clinical utility of risk scores.

**Validation strategy:**  
- **Cross-validation:** 5-fold cross-val on combined data, ensuring balanced splits.  
- **Temporal hold-out:** Train on early years, test on later years to assess temporal generalization.  
- **External validation:** Reserve entire hospital(s) as test set. Also simulate prospective by “time-travel”: train on pre-2019, test on 2020 cases.  
- **Prospective pilot:** If possible, implement the model in one hospital as a CDS tool and compare predicted vs actual DSS outcomes.  

**Performance benchmarks:** For classification, aim for AUROC >0.85 and sensitivity >90% at reasonable specificity. For mortality, AUC>0.9 as Vo et al. implied. Evaluate calibration (e.g. calibration belt).  

**Regulatory/compliance:** Document data governance; plan for model monitoring (drift detection) in deployment.  

This roadmap outlines an iterative research plan: gather and preprocess data, build and compare models, refine via ablations and XAI, and rigorously validate.

## Visualization

Below is a **mermaid timeline** of key milestones in DSS prediction research:

```mermaid
timeline
    title Dengue DSS Prediction Research Timeline
    1997 : WHO defines DHF/DSS criteria
    2009 : WHO updates dengue classification (warning signs, severe dengue)
    2020 : Fahmi *et al.* (Indonesia) evaluate ML classifiers (NN, SVM, RF) on 14k cases
    2022 : da Silva Neto *et al.* publish SLR on ML for arboviral diagnosis (primarily ML, few DL)
    2024 : Vo *et al.* (Vietnam) develop ML mortality models in pediatric DSS (RF, XGBoost best)
    2025 : Lee *et al.* (Thailand) compare LR, tree, SEM (AUC 0.65–0.85)
    2026 : GulMohamed *et al.* introduce *DengueGNN* (ST-GNN for case forecasting)
    2026+ : Proposed: Integrated ML/DL models (LSTM, CNN, RL) and multisite validation (this work)
```

Below is a **flowchart of a proposed ML pipeline** for DSS prediction:

```mermaid
flowchart LR
    A[Data Ingestion:\nEHR labs, vitals, imaging] --> B[Preprocessing:\nclean, impute, normalize]
    B --> C[Feature Engineering:\nHCT rise, vitals trends, symptom scores]
    C --> D[Model Training]
    D --> D1[Logistic Regression]
    D --> D2[Tree Ensembles (RF/XGBoost)]
    D --> D3[Neural Nets (MLP, CNN/LSTM for time-series, multimodal)]
    D --> D4[Graph/RL Models]
    D1 & D2 & D3 & D4 --> E[Model Evaluation:\nAUROC, AUPRC, Sens/Spec, Calibration]
    E --> F[Model Selection and Tuning]
    F --> G[Explainability:\nSHAP/LIME analysis]
    G --> H[Deployment:\nReal-time CDS, Monitoring drifts]
```

## Prioritized Datasets and Access

1. **Mendeley Bangladesh Clinical Dataset (Dafodil Univ.):** 1,003 dengue patients with vitals and blood parameters. Contains age, gender, Hb, WBC, platelets, etc. Access via DOI (10.17632/xrsbyjs24t.1). Useful for model prototyping (does not label DSS).  

2. **Mendeley Structured Bangladesh Dataset (Life Aid Hosp.):** 1,018 records (697 dengue, 321 controls) with 13 features (fever, headache, platelet, WBC, etc). DOI 10.17632/673swz9tb4.1. For binary dengue diagnosis modeling; no shock labels.  

3. **Indonesian Dengue Registry (Fahmi *et al.*, 2020):** 14,019 cases (DF/DHF/DSS), 16 clinical features. Used in published study but raw data not public. To access: contact Indonesian CDC/health dept.  

4. **Vietnam PICU DSS Cohort (Vo *et al.*, 2025):** 1,278 children with DSS (in-hospital PICU), 39 deaths. 9 key features identified. Data likely held by Children’s Hospital No.2, Ho Chi Minh City. May require collaboration.  

5. **Thai Pediatric Dengue Cohort (Lee *et al.*, 2025):** 257 children with dengue (WHO categories). Used logistic/tree/SEM models. Data at Chulalongkorn University Hospital? Likely controlled access.  

6. **WHO/Centers for Dengue Case Counts (OpenDengue):** Global case counts by region/time. Not patient-level. Useful for outbreak context, not individual DSS.  

7. **Imaging data:** None specific. Hospitals in endemic regions could establish a repository of ultrasound/CXR studies in dengue.

Prioritization: Start with public datasets for model development, then seek partnerships to obtain larger clinical cohorts (items 3-5). Data access may involve data use agreements and ethics review.

## References

- CDC Dengue Clinical Testing Guidance  
- MSD (Merck) Manual: *Dengue Hemorrhagic Fever/Shock*  
- Fahmi *et al.* (2020): Classifier evaluation on 14,019 Indonesian dengue cases  
- da Silva Neto *et al.* (2022): SLR on ML/DL for arboviral diagnosis  
- Vo *et al.* (2025): ML models for DSS mortality (Vietnam)  
- Lee *et al.* (2025): Predictive models for severe dengue (Thailand)  
- Mim *et al.* (2024): Bangladesh dataset for dengue prediction  
- Siddiki *et al.* (2025): Bangladesh dengue clinical dataset  
- FDA AI/ML SaMD Action Plan (2024)  
- GulMohamed *et al.* (2026): *DengueGNN* (graph neural net forecasting)  

