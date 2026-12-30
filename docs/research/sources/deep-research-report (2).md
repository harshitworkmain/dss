# Data and Features for DSS Prediction  
Dengue Shock Syndrome (DSS) models draw on rich clinical data. Key features include **hematology** (Hematocrit, WBC, platelets), **coagulation** (PT, aPTT, fibrinogen, INR), **liver function** (AST/ALT), **albumin**, **serology/virology** (NS1, PCR, IgM/IgG), **metabolic markers** (lactate, bicarbonate from ABG), and **vital signs** (blood pressure, pulse, capillary refill, pulse pressure, SpO₂). For example, a recent ML study identified **albumin, APTT, fibrinogen, AST, and platelet count** as the top predictors of DSS. Imaging and procedural data (e.g. ultrasound evidence of ascites/pleural effusion, chest X-ray, tourniquet test) are clinically important but rarely available for AI training. Continuous monitoring (blood pressure trends, urine output, fluid balance, vasoactive score) can also be informative. In practice, models typically encode numeric labs (e.g. HCT rise, platelet drop) and binary flags (e.g. presence of ascites) as inputs, often after handling missing values and scaling.  

- **Laboratory tests:** CBC (HCT rise ≥20% sign of plasma leakage), platelets, coagulation (PT/aPTT prolongation), LFTs (AST/ALT), albumin, ABG (lactate, pH).  
- **Serology/Virology:** NS1 antigen, Dengue PCR, IgM/IgG antibodies (for confirming infection phase).  
- **Imaging/Scans:** Point-of-care ultrasound for pleural effusion, ascites or gallbladder wall thickening; chest X-ray for effusion. (No published ML models have yet fully leveraged scan images for DSS prediction.)  
- **Vitals/Procedures:** Blood pressure (systolic/diastolic, pulse pressure), pulse, capillary refill, spo₂, tourniquet test results, fluid balance (IV fluids, urine output), vasoactive-inotropic score.  

**Figure: Key predictive features identified by a random forest model (information value ranks).** Albumin, APTT, fibrinogen, AST, platelet count, etc., were top predictors of DSS. (Image: feature importance from Nguyen et al. 2025.)  

## Machine Learning Models  
Most DSS prediction work uses supervised ML on tabular data.  Traditional algorithms (logistic regression, decision trees, random forests, gradient boosting, SVM, k-NN) dominate. Studies train models on retrospective cohorts (often pediatric cases) and compare performance:

- **Ensemble and tree-based models:** Random Forests (RF) and Gradient Boosting (XGBoost) frequently top the charts. For instance, Nguyen *et al.* trained six ML algorithms and found RF achieved the highest AUC (0.945) for DSS risk. Vo *et al.* found RF and XGBoost best predicted in-hospital mortality in DSS children (AUC≈0.97). In a large (N=1278) study predicting ventilation need, RF and SVM had AUCs ~0.96.  
- **Support Vector Machines (SVM):** SVM is commonly used (especially with kernel tricks). Madhukala & Perera report SVM (with SMOTE oversampling) yielding ~98.9% AUROC (F1≈96%) for DSS prediction. A systematic review found SVM was the most effective algorithm in dengue diagnosis studies, with a variant (PCA-SVM) reaching ~99.5% accuracy.  
- **Logistic Regression (LR):** Often used as a baseline. It can achieve high sensitivity: e.g., an LR model had AUC=0.949, sensitivity 99.5% (though specificity was lower) in one cohort.  
- **Other models:** Decision trees, K-NN and naïve Bayes are occasionally tried but generally perform less well. One study found KNN and simple RF almost tied (AUC~0.86) for mortality prediction, but SVM and XGB were superior.  

Across studies, **ensemble models (RF/XGBoost)** usually yield the best tradeoff of accuracy and robustness. Models are evaluated by AUROC, accuracy, F1-score, sensitivity/specificity. For example, one study reported SVM AUC=0.963 (sens=86%, spec=95%) versus LR AUC=0.949 (sens=99.5%, spec=60%). Another found RF and XGB AUC≈0.97 for DSS mortality. These high metrics suggest strong potential, but should be viewed with caution (see gaps below).  

## Deep Learning and Neural Networks  
Few published DSS prediction models use deep neural networks. Most dengue AI research focuses on outbreak forecasting or broad diagnosis, not patient-level shock risk. A 2025 review reported a diversity of ML/DL methods (CNNs, RNNs) in dengue diagnosis research, but the top models remained SVM/RF. In patient triage, neural nets have not been prominently reported for DSS. Potential DL avenues include: 

- **Multilayer Perceptrons (MLP):** Fully connected NNs could model lab/vital vectors, but no major studies have shown clear gains over tree models.  
- **Time-series models:** Recurrent NNs (LSTM) or temporal convolutional networks could exploit vital sign trends (BP, HR over time). This is largely unexplored for dengue.  
- **Imaging CNNs:** Convolutional nets could analyze ultrasound or chest X-ray, but published DSS models have not integrated scan images. In other domains, CNNs detect effusions on X-ray; a future fusion with lab data could improve shock prediction.  
- **Graph Neural Networks:** Used in spatial outbreak modeling, but not for individual DSS prediction.  

In summary, the **state-of-art ML for DSS relies on classical models**. Deep learning remains an open research direction, especially for raw or high-dimensional data.  

## Reinforcement Learning and Decision Support  
No specific reinforcement learning (RL) models for DSS prediction were found in the literature. RL has been applied in critical care (e.g. sepsis treatment), but in dengue it has not yet appeared. Potential RL applications include learning optimal fluid management or ventilator strategies in severe dengue. However, current research focuses on **supervised prediction**; RL-based treatment policy optimization is a future possibility, not yet realized.  

## Data Preprocessing and Feature Engineering  
Studies rigorously preprocess EHR data. Common steps include:

- **Handling missing data:** Lab results and vitals can have gaps. Methods like K-Nearest Neighbors imputation are used (e.g. Madhukala *et al.* imputed missing labs with KNN). Some analyses restrict to “complete cases” or use domain-specific heuristics.  
- **Normalization and Encoding:** Continuous features (lab values, vital signs) are normalized or standardized. Categorical features (e.g. comorbidities, symptoms) are one-hot encoded.  
- **Feature Selection:** To avoid overfitting, many models select key variables. Techniques include recursive feature elimination, LASSO, or expert-driven choice. For example, one study used RFE and chi-squared tests to pick a few predictors (age, fever duration, HCT, platelets, etc) from a large set. Others build clinically-inspired scores (see below).  
- **Class Balancing:** Severe dengue/shock cases may be underrepresented. Methods like SMOTE oversampling or random undersampling are applied to balance the classes.  
- **Cross-validation and Tuning:** K-fold CV and grid search are used to robustly estimate performance and tune hyperparameters.  

These preprocessing steps aim to produce clean, balanced feature matrices. Interpretability tools are also used: e.g. **SHAP (Shapley values)** to explain models. Several studies used SHAP analysis to rank feature importance and build risk scores.  

## Multimodal Fusion and Imaging  
Almost all DSS models use tabular clinical data. There is **little work on fusing diverse data types**. Examples of multimodal integration include: incorporating fluid infusion volumes or medication scores alongside labs (as in one study’s risk score). However, true image-based features are absent. Gaps include: merging ultrasound/X-ray findings, genomic markers, or sensor data (e.g. wearables). Developing models that jointly analyze lab reports, vital trends, and imaging could improve early shock detection, but this remains largely unexplored.  

## Model Performance and Evaluation  
State-of-the-art models report very high accuracy metrics. Recent results include: 
- **AUROC:** In the 0.90–0.99 range for best models. Nguyen *et al.* (2025) achieved AUROC=0.945 (RF) for DSS risk. Madhukala *et al.* reported AUC≈0.985 (XGBoost) and 0.989 (SVM). Vo *et al.* found AUC~0.97 for mortality predictions (RF/XGB).  
- **Sensitivity/Specificity:** High sensitivity (90–99%) is often achieved, with specificities typically 75–95%. For example, one model had sens=0.894, spec=0.976. In predicting ventilation, LR had sens=0.995 (spec=0.597) while RF gave sens=0.690, spec=0.979.  
- **Accuracy/F1:** Many studies report >90% accuracy and high F1-scores (often >0.90 for balanced datasets). Ensemble models tended to maximize balanced accuracy and F1.  

However, such impressive metrics must be interpreted cautiously. Performance has largely been evaluated **internally** (same-hospital train/test splits) and on relatively small datasets. External validation or prospective trials are generally lacking. Furthermore, class imbalances and data quality issues can inflate scores if not carefully handled.  

## Gaps and Ethical Considerations  
Despite progress, several gaps remain: 
- **Data limitations:** Most studies use single-center or regional cohorts (often pediatric). There is a lack of large, multi-center datasets covering diverse ages and geographies. Adult DSS and differing healthcare settings are underrepresented.  
- **Generalizability:** Algorithms trained on one population may not transfer well. For example, factors like baseline nutrition or dengue serotype vary globally. Models must be tested across centers.  
- **Interpretability and Trust:** Highly accurate “black box” models (e.g. XGBoost) may not gain clinician trust. Few models provide clear decision rules. Approaches like nomograms or SHAP-based risk scores help, but more work is needed to ensure transparency.  
- **Ethical issues:** Using patient records raises privacy concerns. Consent and data governance must be addressed. Algorithmic bias is possible (e.g. if socioeconomic factors influence lab availability). False positives could lead to unnecessary interventions; false negatives to missed care. Ethical oversight is needed when deploying any predictive model.  
- **Imaging and Multimodality:** No existing models leverage imaging scans or complex multi-modal inputs, despite their clinical value. Similarly, dynamic modeling of time-series data (e.g. real-time vitals) is scarce.  
- **Reinforcement Learning & Decision Support:** As noted, RL has not been applied to optimize dengue shock treatment (e.g. fluid titration). Developing RL agents for such sequential decision-making is an open frontier.  

## Future Directions  
To advance DSS prediction, future research should:  
- **Aggregate larger, diverse datasets:** Multi-hospital collaborations (possibly via federated learning) to collect broad patient data (labs, vitals, outcomes). Include both children and adults.  
- **Prospective validation:** Deploy models in real-time to predict shock onset and measure impact on outcomes (RCT or pragmatic trials).  
- **Incorporate imaging and time-series:** Use CNNs/RNNs to process ultrasound, X-ray, and continuous monitoring data in tandem with lab results. For example, a model could fuse ultrasound-detected ascites with falling platelets to strengthen shock risk estimates.  
- **Leverage advanced ML:** Experiment with deep learning architectures (e.g. transformer models on EHR text, graph neural nets for patient similarity, autoencoders for anomaly detection).  
- **Reinforcement learning for management:** Research RL-driven protocols for fluids, transfusions, and ventilation in DSS. Similar to sepsis studies, RL could personalize therapy to optimize hemodynamics.  
- **Explainable AI:** Develop interpretable models or explainers so clinicians understand predictions. Embedding feature importance (e.g. SHAP) or building simple scoring systems (nomograms) will aid adoption.  
- **Ethical frameworks:** Ensure bias mitigation, data privacy, and regulatory compliance are integral. Engage ethicists and stakeholders when designing decision support tools.  

In summary, **state-of-the-art DSS prediction uses ML on laboratory and clinical data with reported AUCs often exceeding 0.90.** Key risk factors include albumin, clotting times, liver enzymes, platelet counts, lactate, bleeding status, and hemodynamic scores. While promising, these models need broader validation and integration of richer data (imaging, continuous monitors). Bridging these gaps — through larger datasets, multimodal modeling, and rigorous evaluation — will be crucial for developing reliable AI-driven warning systems for DSS.  

**Sources:** Recent primary studies and reviews of ML/DL models in dengue and DSS prediction (see citations).