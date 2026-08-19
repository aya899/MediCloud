import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
const AI_MODEL_URL = Deno.env.get('AI_MODEL_URL') || 'https://tasneemsamir-medicloud-heart-risk.hf.space/predict';
serve(async (req)=>{
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const { session_id, patient_id } = await req.json();
    if (!session_id || !patient_id) {
      throw new Error('Missing session_id or patient_id');
    }
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    // Validate session
    const { data: session, error: sError } = await supabase.from("diagnostic_sessions").select("session_id, patient_id, status").eq("session_id", session_id).single();
    if (sError || !session) throw new Error("Session not found");
    if (session.patient_id !== patient_id) {
      throw new Error("Unauthorized: session does not belong to this patient");
    }
    // If already completed, return existing
    if (session.status === "completed") {
      const { data: existing } = await supabase.from("diagnostic_sessions").select("probability_score, final_diagnosis_id").eq("session_id", session_id).single();
      return new Response(JSON.stringify({
        success: true,
        session_id,
        risk_score: existing?.probability_score,
        message: "Session was already completed"
      }), {
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        },
        status: 200
      });
    }
    if (session.status !== "awaiting_ai") {
      throw new Error(`Cannot run AI on session with status '${session.status}'`);
    }
    // Get patient info — ALL fields needed for the 31-feature model
    const { data: patient, error: pError } = await supabase.from('patients').select(`
        gender, birth_date, height, weight,
        has_diabetes, has_hypertension, is_smoker,
        resting_bp_systolic, cholesterol_level
      `).eq('id', patient_id).single();
    if (pError || !patient) throw new Error('Patient not found');
    // Calculate age
    const birth = new Date(patient.birth_date);
    const now = new Date();
    let age = now.getFullYear() - birth.getFullYear();
    if (now.getMonth() < birth.getMonth() || now.getMonth() === birth.getMonth() && now.getDate() < birth.getDate()) {
      age--;
    }
    // Calculate BMI
    const heightM = (patient.height || 170) / 100;
    const weightKg = patient.weight || 70;
    const bmi = Math.round(weightKg / (heightM * heightM) * 10) / 10;
    // Calculate comorbidity_count
    const comorbidity_count = (patient.has_diabetes ? 1 : 0) + (patient.has_hypertension ? 1 : 0) + (patient.is_smoker ? 1 : 0);
    // Get chatbot answers
    const { data: responses, error: rError } = await supabase.from('session_responses').select('question_id, answer').eq('session_id', session_id);
    if (rError) throw new Error('Could not fetch session responses');
    // Build answer map: question_id → boolean
    const answers = {};
    (responses || []).forEach((r)=>{
      answers[r.question_id] = r.answer;
    });
    // ============================================
    // BUILD PAYLOAD — 31 features matching model
    // Question ID → Feature mapping:
    //   Q1  → chest_pain (gatekeeper)
    //   Q10 → severe_chest_pain
    //   Q11 → radiating_pain
    //   Q12 → shortness_of_breath
    //   Q13 → fainting
    //   Q14 → cold_sweating
    //   Q20 → chest_discomfort
    //   Q21 → pain_during_activity
    //   Q22 → pain_at_rest
    //   Q23 → pain_improves_with_rest
    //   Q24 → pain_over_10min
    //   Q25 → pain_worsening
    //   Q30 → palpitations (gatekeeper)
    //   Q31 → dizziness_with_palps
    //   Q32 → sob_with_palps
    //   Q33 → fainting_with_palps
    //   Q40 → sob_or_swelling (gatekeeper)
    //   Q41 → sob_lying_flat
    //   Q42 → wake_up_sob
    //   Q43 → leg_swelling
    //   Q44 → rapid_weight_gain
    //   Q45 → persistent_fatigue
    // ============================================
    const payload = {
      // 8 demographic features
      age: age,
      sex: (patient.gender || '').toLowerCase() === 'male' ? 1 : 0,
      has_diabetes: patient.has_diabetes ? 1 : 0,
      has_hypertension: patient.has_hypertension ? 1 : 0,
      is_smoker: patient.is_smoker ? 1 : 0,
      bmi: bmi,
      resting_bp_systolic: patient.resting_bp_systolic || 120,
      cholesterol_level: patient.cholesterol_level || 200,
      // 22 symptom features from chatbot
      chest_pain: answers[1] === true ? 1 : 0,
      palpitations: answers[30] === true ? 1 : 0,
      sob_or_swelling: answers[40] === true ? 1 : 0,
      severe_chest_pain: answers[10] === true ? 1 : 0,
      radiating_pain: answers[11] === true ? 1 : 0,
      shortness_of_breath: answers[12] === true ? 1 : 0,
      fainting: answers[13] === true ? 1 : 0,
      cold_sweating: answers[14] === true ? 1 : 0,
      chest_discomfort: answers[20] === true ? 1 : 0,
      pain_during_activity: answers[21] === true ? 1 : 0,
      pain_at_rest: answers[22] === true ? 1 : 0,
      pain_improves_with_rest: answers[23] === true ? 1 : 0,
      pain_over_10min: answers[24] === true ? 1 : 0,
      pain_worsening: answers[25] === true ? 1 : 0,
      dizziness_with_palps: answers[31] === true ? 1 : 0,
      sob_with_palps: answers[32] === true ? 1 : 0,
      fainting_with_palps: answers[33] === true ? 1 : 0,
      sob_lying_flat: answers[41] === true ? 1 : 0,
      wake_up_sob: answers[42] === true ? 1 : 0,
      leg_swelling: answers[43] === true ? 1 : 0,
      rapid_weight_gain: answers[44] === true ? 1 : 0,
      persistent_fatigue: answers[45] === true ? 1 : 0,
      // 1 derived feature
      comorbidity_count: comorbidity_count
    };
    console.log('AI Payload (31 features):', JSON.stringify(payload));
    // Call ML model
    const aiResponse = await fetch(AI_MODEL_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(payload)
    });
    if (!aiResponse.ok) {
      const errText = await aiResponse.text();
      console.error('ML model error response:', errText);
      throw new Error('ML model failed with status ' + aiResponse.status + ': ' + errText);
    }
    const aiResult = await aiResponse.json();
    console.log('AI Result:', JSON.stringify(aiResult));
    // ============================================
    // PARSE MODEL RESPONSE
    // Model returns:
    //   diagnosis_code: 1-5
    //   diagnosis_name: string
    //   urgency_level: string
    //   is_emergency: boolean
    //   probability: number (top confidence %)
    //   all_probabilities: { "ACS": 2.1, "Stable Angina": 15.3, ... }
    // ============================================
    const diagnosis_code = aiResult.diagnosis_code;
    const diagnosis_name = aiResult.diagnosis_name;
    const urgency_level = aiResult.urgency_level;
    const is_emergency = aiResult.is_emergency;
    const probability = aiResult.probability;
    const all_probabilities = aiResult.all_probabilities;
    // Convert probability from percentage to decimal for storage
    const probability_decimal = probability / 100;
    // Build symptoms summary from answers
    const symptomLabels = {
      1: 'chest pain',
      10: 'severe chest pain',
      11: 'radiating pain',
      12: 'shortness of breath',
      13: 'fainting',
      14: 'cold sweating',
      20: 'chest discomfort',
      21: 'pain during activity',
      22: 'pain at rest',
      23: 'pain improves with rest',
      24: 'pain over 10 min',
      25: 'pain worsening',
      30: 'palpitations',
      31: 'dizziness with palpitations',
      32: 'SOB with palpitations',
      33: 'fainting with palpitations',
      40: 'SOB or swelling',
      41: 'SOB lying flat',
      42: 'waking up SOB',
      43: 'leg swelling',
      44: 'rapid weight gain',
      45: 'persistent fatigue'
    };
    const reportedSymptoms = Object.entries(answers).filter(([_, val])=>val === true).map(([qid, _])=>symptomLabels[parseInt(qid)] || `Q${qid}`).filter((s)=>s);
    const symptomsSummary = reportedSymptoms.length > 0 ? reportedSymptoms.join(', ') : 'No significant symptoms reported';
    // Determine severity from model response
    const severityMap = {
      'Critical': 'critical',
      'High': 'high',
      'Medium': 'medium',
      'Low': 'low'
    };
    // Update session with AI results
    const { error: updateError } = await supabase.from('diagnostic_sessions').update({
      probability_score: probability_decimal,
      symptoms_summary: symptomsSummary,
      final_diagnosis_id: diagnosis_code,
      overall_severity: severityMap[urgency_level] || 'low',
      status: "completed",
      completed_at: new Date().toISOString()
    }).eq('session_id', session_id).eq("status", "awaiting_ai");
    if (updateError) {
      console.error('Failed to update session:', updateError.message);
      throw new Error('Failed to store AI results');
    }
    // Notify patient
    await supabase.from("patient_notifications").insert({
      patient_id: patient_id,
      notification_type: "ai_diagnosis_result",
      message: `Your symptom assessment is complete.\n` + `Diagnosis: ${diagnosis_name}\n` + `Urgency: ${urgency_level}\n` + `Confidence: ${probability}%\n` + `Please consult your doctor for clinical evaluation.`
    });
    // Notify doctor
    const { data: patientData } = await supabase.from('patients').select('assigned_doctor_id, first_name, last_name').eq('id', patient_id).single();
    if (patientData?.assigned_doctor_id) {
      await supabase.from("doctor_notifications").insert({
        doctor_id: patientData.assigned_doctor_id,
        notification_type: "ai_diagnosis_result",
        title: "AI Diagnosis Complete",
        message: `Patient ${patientData.first_name} ${patientData.last_name}: ` + `${diagnosis_name} (${urgency_level}, ${probability}% confidence)`
      });
    }
    // Return results
    return new Response(JSON.stringify({
      success: true,
      session_id: session_id,
      status: "completed",
      diagnosis_code: diagnosis_code,
      diagnosis_name: diagnosis_name,
      urgency_level: urgency_level,
      is_emergency: is_emergency,
      probability: probability,
      all_probabilities: all_probabilities,
      symptoms_summary: symptomsSummary
    }), {
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      },
      status: 200
    });
  } catch (err) {
    console.error('AI Diagnosis Error:', err.message);
    return new Response(JSON.stringify({
      success: false,
      error: err.message
    }), {
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      },
      status: 400
    });
  }
});
