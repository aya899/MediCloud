
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
serve(async (req)=>{
  try {
    const payload = await req.json();
    const { trigger_type, session_id, patient_id, severity, heart_rate, blood_oxygen, source, decision, doctor_notes } = payload;
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    // Infobip Configuration
    // NOTE: consider moving these to Edge Function secrets (Deno.env.get) instead of hardcoding
    const INFOBIP_API_KEY = Deno.env.get("INFOBIP_API_KEY") ?? "";
    const INFOBIP_BASE_URL = Deno.env.get("INFOBIP_BASE_URL") ?? "https://4k2wxm.api.infobip.com";
    // Get patient, assigned doctor info
    const { data: patient, error: pError } = await supabase.from('patients').select(`
        first_name, last_name, has_diabetes, has_hypertension, is_smoker,
        hospitals (name, phone),
        doctors!assigned_doctor_id (first_name, last_name, phone_number)
      `).eq('id', patient_id).single();
    if (pError || !patient) throw new Error("Patient/Doctor data not found");
    // Retrieve diagnostic data
    const { data: session } = await supabase.from('diagnostic_sessions').select('medical_diagnoses(diagnosis_name)').eq('session_id', session_id).single();
    // Obtain relative info
    const { data: relative } = await supabase.from('patient_relatives').select('relative_phone, relative_name').eq('patient_id', patient_id).single();
    const patientName = `${patient.first_name} ${patient.last_name}`;
    const doctorName = patient.doctors ? `Dr. ${patient.doctors.first_name}` : "Assigned Doctor";
    const diagnosisName = session?.medical_diagnoses?.diagnosis_name || "Heart Condition";
    // Fixed 24-hour HH:MM:SS format — toLocaleTimeString() is locale-dependent and can
    // append "AM"/"PM" depending on the runtime's default locale, which was pushing
    // messages over the 160-char single-segment limit unpredictably.
    const now = new Date();
    const uniqueId = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}:${String(now.getSeconds()).padStart(2, '0')}`;
    // Tracks which normalized phone numbers have already been texted in this
    // invocation, so the same person never receives the same alert twice
    // (e.g. if a relative's number ever happens to match the hospital's number).
    const sentNumbers = new Set();
    // Hard safety net: no message ever leaves this function above 160 chars,
    // regardless of how long a name/diagnosis/notes field turns out to be.
    // This guarantees a single SMS segment every time, no matter what.
    const truncate = (text, maxLen = 160)=>{
      if (text.length <= maxLen) return text;
      return text.slice(0, maxLen - 3) + '...';
    };
    // Infobip SMS Function
    const sendSms = async (toNumber, rawContent)=>{
      if (!toNumber) return;
      const finalNumber = toNumber.startsWith('0') ? '2' + toNumber : toNumber;
      if (sentNumbers.has(finalNumber)) {
        console.log(`Skipped duplicate SMS to ${finalNumber} (already sent this run).`);
        return;
      }
      sentNumbers.add(finalNumber);
      const content = truncate(rawContent, 160);
      if (rawContent.length > 160) {
        console.warn(`Message to ${finalNumber} was ${rawContent.length} chars, truncated to ${content.length} to keep it as 1 SMS segment.`);
      }
      try {
        const res = await fetch(`${INFOBIP_BASE_URL}/sms/2/text/advanced`, {
          method: "POST",
          headers: {
            "Authorization": `App ${INFOBIP_API_KEY}`,
            "Content-Type": "application/json"
          },
          body: JSON.stringify({
            messages: [
              {
                destinations: [
                  {
                    to: finalNumber
                  }
                ],
                from: "ServiceSMS",
                text: content
              }
            ]
          })
        });
        const result = await res.json();
        if (!res.ok) {
          console.error(`Infobip rejected SMS to ${finalNumber} (status ${res.status}):`, JSON.stringify(result));
        } else {
          console.log(`Infobip accepted SMS to ${finalNumber}:`, JSON.stringify(result));
        }
      } catch (fetchErr) {
        console.error(`Network error sending SMS to ${finalNumber}:`, fetchErr.message);
      }
    };
    const alertLevel = severity?.toLowerCase() === 'critical' ? 'Critical' : 'Warning';
    // Wearable Alert Message (Relative Only)
    const wearableAlertMessage = `MediCloud ${alertLevel}: ${patientName}'s wearable reported heart issue. We notified ${doctorName}. HR: ${heart_rate || '--'} BPM | SpO2: ${blood_oxygen || '--'}%. Check them now. Ref:${uniqueId}`;
    // Chatbot Critical (To Relative) - hospital details removed (not needed by the
    // relative, and already sent separately to the hospital in hospitalErMessage) to
    // keep this reliably under 160 chars regardless of how long the diagnosis name is.
    const relativeCriticalMessage = `MediCloud Alert: ${patientName} is CRITICAL (${diagnosisName}). ${doctorName} has been notified. Please reach out immediately. Ref:${uniqueId}`;
    // Chatbot High (To Relative)
    const relativeHighMessage = `MediCloud Update: ${patientName} shows high-risk signs of ${diagnosisName}. Consultation with ${doctorName} is recommended soon. Ref:${uniqueId}`;
    // Hospital Referral — doctor_notes is free text with no length limit on input,
    // so it's pre-trimmed here to keep the message readable (the global truncate()
    // in sendSms is still the final safety net in case other fields are also long).
    const notesText = doctor_notes && doctor_notes.length > 50 ? `${doctor_notes.slice(0, 47)}...` : doctor_notes || 'No notes';
    const hospitalErMessage = `MediCloud ER: Patient ${patientName} referred by ${doctorName}. Vitals: HR ${heart_rate || '--'} | SpO2 ${blood_oxygen || '--'}%. Notes: ${notesText}. Ref:${uniqueId}`;
    // Trigger Logic
    // Wearable Case
    if (trigger_type === 'wearable_alert') {
      await sendSms(relative?.relative_phone, wearableAlertMessage);
      console.log("Wearable alert processed for Relative.");
    } else if (trigger_type === 'chat_completed_alert') {
      if (severity === 'critical') {
        await sendSms(relative?.relative_phone, relativeCriticalMessage);
        console.log("Critical chatbot alert processed.");
      } else if (severity === 'high') {
        await sendSms(relative?.relative_phone, relativeHighMessage);
        console.log("High severity alert processed for Relative.");
      }
    } else if (trigger_type === 'doctor_decision' && decision === 'ER') {
      await sendSms(patient.hospitals?.phone, hospitalErMessage);
      console.log("ER Referral processed for Hospital.");
    }
    return new Response(JSON.stringify({
      message: "Success"
    }), {
      status: 200
    });
  } catch (err) {
    console.error("Error:", err.message);
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500
    });
  }
}); 