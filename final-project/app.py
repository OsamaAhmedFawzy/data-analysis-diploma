import streamlit as st
import pandas as pd
import joblib
import numpy as np
import re

# 1. Load Models
@st.cache_resource
def load_all_models():
    ins_model = joblib.load('insulin_model.pkl')
    ins_le = joblib.load('insulin_label_encoder.pkl')
    ins_feat = joblib.load('insulin_features.pkl')
    
    bus_model = joblib.load('readmission_model.pkl')
    bus_feat = joblib.load('readmission_features.pkl')
    
    return ins_model, ins_le, ins_feat, bus_model, bus_feat

insulin_model, insulin_le, insulin_features, business_model, business_features = load_all_models()

def clean_column_names(columns):
    return [re.sub(r'[^A-Za-z0-9_]+', '_', col) for col in columns]

# 2. Page Config
st.set_page_config(page_title="Healthcare AI Portal", page_icon="🏥", layout="wide")

st.sidebar.title("Healthcare AI System")
st.sidebar.markdown("---")

user_role = st.sidebar.radio(
    "Choose Portal:",
    ["Patient Portal", "Hospital Portal"]
)

st.sidebar.markdown("---")
st.sidebar.info("System powered by Machine Learning.")

# 3. Patient Portal
if user_role == "Patient Portal":
    st.header("Patient Insulin Recommendation")
    st.write("Enter your daily health metrics to get your personalized insulin recommendation.")
    
    col1, col2 = st.columns(2)
    with col1:
        age = st.number_input("Age", 1, 100, 45)
        gender = st.selectbox("Gender", ["male", "female"])
        fam_hist = st.selectbox("Family History", ["yes", "no"])
        weight = st.number_input("Weight (kg)", 30.0, 200.0, 70.0)
        bmi = st.number_input("BMI", 10.0, 50.0, 25.0)
        creat = st.number_input("Creatinine", 0.1, 5.0, 1.0)
    with col2:
        glucose = st.number_input("Glucose Level", 50.0, 400.0, 150.0)
        hba1c = st.number_input("HbA1c", 3.0, 15.0, 7.0)
        ins_sens = st.number_input("Insulin Sensitivity", 0.1, 5.0, 1.0)
        activity = st.slider("Physical Activity (hrs/week)", 0.0, 20.0, 5.0)
        sleep = st.slider("Sleep Hours", 0.0, 12.0, 7.0)
        food = st.selectbox("Food Intake", ["low", "medium", "high"])
        prev_meds = st.selectbox("Previous Medications", ["none", "oral", "insulin", "both"])

    if st.button("Predict Insulin Dosage"):
        input_data = pd.DataFrame({
            'age': [age], 'gender': [gender], 'family_history': [fam_hist],
            'glucose_level': [glucose], 'physical_activity': [activity],
            'food_intake': [food], 'previous_medications': [prev_meds],
            'BMI': [bmi], 'HbA1c': [hba1c], 'weight': [weight],
            'insulin_sensitivity': [ins_sens], 'sleep_hours': [sleep], 'creatinine': [creat]
        })
        encoded = pd.get_dummies(input_data).reindex(columns=insulin_features, fill_value=0)
        
        pred = insulin_model.predict(encoded)[0]
        result = insulin_le.inverse_transform([pred])[0]
        
        if result == 'up':
            st.error("Action Required: INCREASE Insulin Dosage. Please consult your doctor.")
        elif result == 'down':
            st.warning("Action Required: DECREASE Insulin Dosage. Monitor closely.")
        else:
            st.success("Action Required: KEEP DOSAGE STEADY. Great job!")

# 4. Hospital Portal
elif user_role == "Hospital Portal":
    st.header("Hospital Readmission Risk")
    st.write("Enter patient encounter details to predict 30-day readmission risk.")
    
    col1, col2 = st.columns(2)
    with col1:
        race = st.selectbox("Race", ["Caucasian", "AfricanAmerican", "Asian", "Hispanic", "Other", "?"])
        gender_hosp = st.selectbox("Gender", ["Female", "Male"])
        age_group = st.selectbox("Age Group", ["[0-10)", "[10-20)", "[20-30)", "[30-40)", "[40-50)", "[50-60)", "[60-70)", "[70-80)", "[80-90)", "[90-100)"])
        time_in_hosp = st.slider("Time in Hospital (Days)", 1, 14, 3)
        num_labs = st.slider("Number of Lab Procedures", 1, 132, 40)
        num_meds = st.slider("Number of Medications", 1, 81, 15)
        
    with col2:
        num_diag = st.slider("Number of Diagnoses", 1, 16, 5)
        prior_inp = st.slider("Prior Inpatient Visits", 0, 21, 0)
        prior_em = st.slider("Prior Emergency Visits", 0, 42, 0)
        prior_out = st.slider("Prior Outpatient Visits", 0, 21, 0)
        a1c = st.selectbox("A1C Result", ["None", "Norm", ">7", ">8"])
        insulin_hosp = st.selectbox("Insulin Status", ["No", "Steady", "Up", "Down"])
        change_hosp = st.selectbox("Medication Changed?", ["NO", "CH"])
        
    if st.button("Predict Readmission Risk"):
        input_data = pd.DataFrame({
            'race': [race], 'gender': [gender_hosp], 'age': [age_group],
            'time_in_hospital': [time_in_hosp], 'num_lab_procedures': [num_labs],
            'num_medications': [num_meds], 'number_diagnoses': [num_diag],
            'number_inpatient': [prior_inp], 'number_emergency': [prior_em],
            'number_outpatient': [prior_out], 'A1Cresult': [a1c],
            'insulin': [insulin_hosp], 'change': [change_hosp]
        })
        
        encoded = pd.get_dummies(input_data)
        encoded.columns = clean_column_names(encoded.columns)
        encoded = encoded.reindex(columns=business_features, fill_value=0)
        
        risk_prob = business_model.predict_proba(encoded)[0][1] * 100
        
        st.markdown("---")
        if risk_prob > 50:
            st.error(f"HIGH RISK ({risk_prob:.1f}%). Action: Assign a Case Manager immediately.")
        elif risk_prob > 25:
            st.warning(f"MODERATE RISK ({risk_prob:.1f}%). Action: Schedule a follow-up call.")
        else:
            st.success(f"LOW RISK ({risk_prob:.1f}%). Action: Standard discharge protocol.")