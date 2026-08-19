from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import joblib
import pandas as pd

model = joblib.load('svm_model2.pkl')
scaler = joblib.load('svm_sacler.pkl')
app = FastAPI(title="MediCloud Heart Disease Risk API")

@app.get("/")
def root():
    return {"status": "MediCloud AI Service is running", "endpoint": "/predict"}

class PredictionRequest(BaseModel):
    # Demographics (8 cols)
    age: int
    sex: int
    has_diabetes: int
    has_hypertension: int
    is_smoker: int
    bmi: float
    resting_bp_systolic: int
    cholesterol_level: int
    # Symptoms (22 cols)
    chest_pain: int
    palpitations: int
    sob_or_swelling: int
    severe_chest_pain: int
    radiating_pain: int
    shortness_of_breath: int
    fainting: int
    cold_sweating: int
    chest_discomfort: int
    pain_during_activity: int
    pain_at_rest: int
    pain_improves_with_rest: int
    pain_over_10min: int
    pain_worsening: int
    dizziness_with_palps: int
    sob_with_palps: int
    fainting_with_palps: int
    sob_lying_flat: int
    wake_up_sob: int
    leg_swelling: int
    rapid_weight_gain: int
    persistent_fatigue: int
    comorbidity_count: int  # derived feature
    
class PredictionResponse(BaseModel):
    diagnosis_code: int
    diagnosis_name: str
    urgency_level: str
    is_emergency: bool
    probability: float          # top prediction confidence
    all_probabilities: dict     # all 5 diagnoses with their %
@app.post("/predict", response_model=PredictionResponse)
def predict(req: PredictionRequest):
    try:
        # 31 columns — what the SCALER expects
        SCALER_COLUMNS = [
            'age', 'sex', 'has_diabetes', 'has_hypertension', 'is_smoker',
            'bmi', 'resting_bp_systolic', 'cholesterol_level',
            'chest_pain', 'palpitations', 'sob_or_swelling',
            'severe_chest_pain', 'radiating_pain', 'shortness_of_breath',
            'fainting', 'cold_sweating', 'chest_discomfort',
            'pain_during_activity', 'pain_at_rest', 'pain_improves_with_rest',
            'pain_over_10min', 'pain_worsening', 'dizziness_with_palps',
            'sob_with_palps', 'fainting_with_palps', 'sob_lying_flat',
            'wake_up_sob', 'leg_swelling', 'rapid_weight_gain',
            'persistent_fatigue', 'comorbidity_count'
        ]

        # 30 columns — what the SVM MODEL expects
        MODEL_COLUMNS = [
            'age', 'sex', 'has_diabetes', 'has_hypertension', 'is_smoker',
            'bmi', 'resting_bp_systolic', 'cholesterol_level',
            'chest_pain', 'palpitations', 'sob_or_swelling',
            'severe_chest_pain', 'radiating_pain', 'shortness_of_breath',
            'fainting', 'cold_sweating', 'chest_discomfort',
            'pain_during_activity', 'pain_at_rest', 'pain_improves_with_rest',
            'pain_over_10min', 'pain_worsening', 'dizziness_with_palps',
            'sob_with_palps', 'fainting_with_palps', 'sob_lying_flat',
            'wake_up_sob', 'leg_swelling', 'rapid_weight_gain',
            'persistent_fatigue'
        ]

        # Step 1: Build df with 31 columns for scaler
        df_full = pd.DataFrame([req.dict()])[SCALER_COLUMNS]
        
        # Step 2: Scale all 31 features
        df_scaled = pd.DataFrame(
            scaler.transform(df_full),
            columns=SCALER_COLUMNS
        )
        
        # Step 3: Drop comorbidity_count → 30 features for SVM
        df_model = df_scaled[MODEL_COLUMNS]

        # Step 4: Predict
        probabilities = model.predict_proba(df_model)[0]
        prediction = int(model.predict(df_model)[0])

        diagnosis_map = {
            1: {"name": "Acute Coronary Syndrome (ACS)", "urgency": "Critical", "emergency": True},
            2: {"name": "Stable Angina",                 "urgency": "High",     "emergency": False},
            3: {"name": "Arrhythmia",                    "urgency": "Medium",   "emergency": False},
            4: {"name": "Heart Failure Exacerbation",    "urgency": "High",     "emergency": True},
            5: {"name": "No Acute Event Detected",       "urgency": "Low",      "emergency": False},
        }

        all_probs = {
            diagnosis_map[i+1]["name"]: round(float(probabilities[i]) * 100, 1)
            for i in range(len(probabilities))
        }

        result = diagnosis_map[prediction]
        top_probability = round(float(probabilities[prediction - 1]) * 100, 1)

        return PredictionResponse(
            diagnosis_code=prediction,
            diagnosis_name=result["name"],
            urgency_level=result["urgency"],
            is_emergency=result["emergency"],
            probability=top_probability,
            all_probabilities=all_probs
        )

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"AI Model Error: {str(e)}")