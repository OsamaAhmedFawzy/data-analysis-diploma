# Mizan: Diabetes Readmission Analysis

Capstone project for the Data Analysis Diploma at MEC Academy, December 2026.

Mizan studies 30-day hospital readmission for patients with diabetes, and pairs it with a demo insulin-dosage recommendation. The work covers SQL Server cleaning and exploration, Python exploratory analysis, a Power BI dashboard, two model artifacts, and a Streamlit app with a patient portal and a hospital portal.

## Team

This is a team project. The original repository is the team leader's copy: <https://github.com/Passanty/Diabetes-Readmission-Analysis>

| Name | Role |
| --- | --- |
| Bassant Yasser Abu El Atta | Team leader |
| Shaheenaz Abdel Azim | Data investigation and analysis |
| Mohamed Sameh | Visualisation |
| Osama Ahmed Fawzy | Data cleaning |

Supervisor: Abdelrahman Elashry

The project report credits these four members and the supervisor.

## Files

| File | What it is |
| --- | --- |
| `mizan-eda.ipynb` | Jupyter notebook. Connects to a local SQL Server database with pyodbc and SQLAlchemy, reads `dbo.diabetic_data_clean`, then runs exploration, cleaning, feature engineering, group-bys, charts and a correlation heatmap. |
| `app.py` | Streamlit app with a Patient Portal and a Hospital Portal. |
| `insulin_model.pkl` | Random forest classifier for the insulin-dosage recommendation. |
| `insulin_label_encoder.pkl` | Label encoder for the three dosage classes. |
| `insulin_features.pkl` | The 16 feature names the insulin model expects. |
| `readmission_model.pkl` | XGBoost classifier for 30-day readmission risk. |
| `readmission_features.pkl` | The 81 feature names the readmission model expects. |
| `diabetic_data.csv` | The hospital encounter dataset (101,766 rows, 50 columns). |
| `insulin_dosage_prediction.csv` | Not included. The training dataset for the insulin model is left out of this repository because its provenance could not be documented. |
| `report.docx` | The written project report, in Arabic. |
| `presentation.pptx` | The project slides, 38 of them, in English and Arabic. |
| `powerbi-project.zip` | The capstone's Power BI report, zipped as a Power BI project (PBIP). Pages: Data Detective, Overview, Risk Analysis, Readmissions, Medication, Quality Metrics. |
| `team-notes.md` | The team's own write-up of the project, kept as received. |
| `sql/` | The team's SQL Server scripts, listed below. |

### SQL scripts

| File | What it does |
| --- | --- |
| `sql/01-missing-values-profile.sql` | Profiles missing values and placeholder `?` values in every column of `dbo.diabetic_data_raw`, then lists distinct values in the categorical and diagnosis columns. |
| `sql/02-create-clean-table.sql` | Builds the cleaned table from the raw one, replacing `?` with `Unknown` and keeping the raw table unchanged. |
| `sql/03-eda-overview.sql` | First-pass overview: encounters, unique patients, total and average length of stay, average labs, procedures and medications, emergency and inpatient visits. |
| `sql/04-database-checks.sql` | Database and table checks before the work starts: current database, table existence, row count, first rows. |
| `sql/05-raw-data-profile.sql` | Profiles the raw table: row and column counts, column types, and the distribution of emergency visits. |

## Data

- `diabetic_data.csv` is the public UCI "Diabetes 130-US hospitals for years 1999-2008" dataset. It is historical data from 130 US hospitals, not patient data collected by the team and not data from an Egyptian hospital.
- The insulin model's training dataset (`insulin_dosage_prediction.csv`) is not included in this repository. Its provenance could not be documented, so it is left out rather than published, and this README does not claim either that it is synthetic or that it is real patient records.

## What the code does

**Notebook.** The notebook is exploratory analysis. It loads the cleaned table, prints the shape, types and summary statistics, looks at the distribution of the categorical columns, adds `age_numeric`, `is_readmitted_30d` (readmission within 30 days) and `total_prior_visits` (outpatient plus emergency plus inpatient visits), groups `diag_1` into Diabetes, Heart Disease, Hypertension, Other and Unknown, then builds readmission rates by diagnosis, age and medication change, plus distribution and correlation charts.

**App.** `app.py` loads the five artifacts from its own folder at start-up. The Patient Portal takes 13 health inputs, one-hot encodes them, aligns them to the 16 insulin features and predicts one of three classes: increase, decrease or keep the dosage. The Hospital Portal takes 13 encounter inputs, aligns them to the 81 readmission features and shows a readmission probability in one of three risk bands.

## Status and responsible use

Mizan is an academic capstone prototype. The insulin feature is a coursework demonstration, not a medical device, and its output is not medical or dosing advice. Any decision about insulin belongs with a clinician. The project report says the same: the dosage model's reported accuracy needs clinical validation before any real use, and the final decision stays with the doctor.

## What is not in this folder

- There is no training script, no evaluation code and no held-out test results for either model, so no accuracy figure can be reproduced from this repository. The project report states 98% accuracy for the insulin model. Treat that as a reported figure from the report, not as something the code here demonstrates.
- The readmission model file is an XGBoost classifier and the app uses its `predict_proba`, but how it was trained and evaluated is not shown here. The notebook does not train any model.
- The Power BI report is included as a zipped project, not as an openable `.pbix`. The `.pbix` in [../power-bi/](../power-bi/) is the Udemy report, a different project.

## Running the app

```
pip install streamlit pandas joblib scikit-learn xgboost numpy
streamlit run app.py
```

Run it from this folder. `app.py` loads the `.pkl` files by relative name, so they have to sit beside it. The pickles were written with specific scikit-learn and XGBoost versions; a different version may warn or fail to load them.

## Running the notebook

The notebook needs SQL Server with the cleaned table loaded, plus `pyodbc`, `sqlalchemy`, `pandas`, `matplotlib` and `seaborn`. Its connection string points at a local instance named `BASSANT\SQLEXPRESS`, database `diabetic`, table `dbo.diabetic_data_clean`. Change those three values to run it against another server.
