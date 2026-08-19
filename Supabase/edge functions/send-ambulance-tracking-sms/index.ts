import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type"
};
// Infobip configuration (override via Supabase Edge Function secrets)
const INFOBIP_API_KEY = Deno.env.get("INFOBIP_API_KEY") ?? "2c7be4f20608258edf2b2d0639d8bffb-baa568b1-f931-42eb-8b30-bf10d36245fe";
const INFOBIP_BASE_URL = Deno.env.get("INFOBIP_BASE_URL") ?? "https://4k2wxm.api.infobip.com";
const INFOBIP_SENDER = Deno.env.get("INFOBIP_SENDER") ?? "ServiceSMS";
// Base URL for the live-tracking web page. The tracking_token is appended.
const TRACKING_BASE_URL = Deno.env.get("TRACKING_BASE_URL") ?? "https://medicloud-live.vercel.app/track";
function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json"
    }
  });
}
// Normalize Egyptian mobile numbers to Infobip's expected international format
function normalizePhone(phone) {
  const cleaned = phone.replace(/[^\d]/g, "");
  if (cleaned.startsWith("20")) return cleaned;
  if (cleaned.startsWith("0")) return "2" + cleaned;
  return cleaned;
}
// Safety net: truncates from the end if a message somehow still exceeds 160
// chars. Templates below are built so the tracking link sits before any
// trimmable text where possible, but this is the last-resort guard.
function truncate(text, maxLen = 160) {
  if (text.length <= maxLen) return text;
  return text.slice(0, maxLen - 3) + "...";
}
async function sendSms(to, text) {
  try {
    const finalNumber = normalizePhone(to);
    const finalText = truncate(text, 160);
    if (text.length > 160) {
      console.warn(`Message to ${finalNumber} was ${text.length} chars, truncated to ${finalText.length} to stay within 1 SMS segment.`);
    }
    const response = await fetch(`${INFOBIP_BASE_URL}/sms/2/text/advanced`, {
      method: "POST",
      headers: {
        "Authorization": `App ${INFOBIP_API_KEY}`,
        "Content-Type": "application/json",
        "Accept": "application/json"
      },
      body: JSON.stringify({
        messages: [
          {
            destinations: [
              {
                to: finalNumber
              }
            ],
            from: INFOBIP_SENDER,
            text: finalText
          }
        ]
      })
    });
    const data = await response.json();
    const msgResult = data?.messages?.[0];
    const groupName = msgResult?.status?.groupName;
    if (!response.ok || groupName === "REJECTED") {
      return {
        success: false,
        status: groupName,
        error: msgResult?.status?.description || "Infobip rejected the message"
      };
    }
    return {
      success: true,
      messageId: msgResult?.messageId,
      status: groupName
    };
  } catch (err) {
    return {
      success: false,
      error: err.message
    };
  }
}
Deno.serve(async (req)=>{
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: corsHeaders
    });
  }
  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({
        success: false,
        error: "Unauthorized"
      }, 401);
    }
    const payload = await req.json().catch(()=>({}));
    const { dispatch_id, tracking_token } = payload;
    if (!dispatch_id && !tracking_token) {
      return jsonResponse({
        success: false,
        error: "'dispatch_id' or 'tracking_token' is required"
      }, 400);
    }
    const supabase = createClient(Deno.env.get("SUPABASE_URL") ?? "", Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "");
    // 1. Load the dispatch record
    let dispatchQuery = supabase.from("ambulance_dispatches").select("dispatch_id, visit_id, tracking_token, eta_minutes");
    dispatchQuery = dispatch_id ? dispatchQuery.eq("dispatch_id", dispatch_id) : dispatchQuery.eq("tracking_token", tracking_token);
    const { data: dispatch, error: dispatchErr } = await dispatchQuery.maybeSingle();
    if (dispatchErr || !dispatch) {
      return jsonResponse({
        success: false,
        error: "Dispatch not found"
      }, 404);
    }
    // 2. Load the related hospital visit (patient, hospital)
    const { data: visit, error: visitErr } = await supabase.from("hospital_visits").select("visit_id, patient_id, doctor_id, hospital_id").eq("visit_id", dispatch.visit_id).maybeSingle();
    if (visitErr || !visit) {
      return jsonResponse({
        success: false,
        error: "Hospital visit not found"
      }, 404);
    }
    // 3. Patient name
    const { data: patient } = await supabase.from("patients").select("first_name, last_name").eq("id", visit.patient_id).maybeSingle();
    // 4. Hospital name
    let hospitalName = "the hospital";
    if (visit.hospital_id) {
      const { data: hospital } = await supabase.from("hospitals").select("name").eq("hospital_id", visit.hospital_id).maybeSingle();
      if (hospital?.name) hospitalName = hospital.name;
    }
    // 5. Emergency-contact relatives
    const { data: relatives } = await supabase.from("patient_relatives").select("relative_name, relative_phone").eq("patient_id", visit.patient_id).eq("receive_emergency_alerts", true);
    const patientName = patient ? `${patient.first_name} ${patient.last_name}`.trim() : "the patient";
    const trackingLink = `${TRACKING_BASE_URL}/${dispatch.tracking_token}`;
    const etaText = dispatch.eta_minutes ? `${Math.round(dispatch.eta_minutes)} min` : "shortly";
    const results = [];
    // SMS to each emergency-contact relative only. Hospital name is left out
    // of the message body (the relative doesn't need it to act, and the
    // tracking link already shows it) to leave room for the link, which is
    // the part of the message that must never get cut off.
    for (const relative of relatives ?? []){
      if (!relative.relative_phone) continue;
      const relativeMessage = `MediCloud: Ambulance en route to pick up ${patientName}, ` + `ETA ${etaText}. Track: ${trackingLink}`;
      const result = await sendSms(relative.relative_phone, relativeMessage);
      results.push({
        recipient_type: "relative",
        name: relative.relative_name,
        phone: relative.relative_phone,
        ...result
      });
    }
    return jsonResponse({
      success: true,
      dispatch_id: dispatch.dispatch_id,
      tracking_token: dispatch.tracking_token,
      tracking_link: trackingLink,
      notified: results
    });
  } catch (err) {
    console.error("send-ambulance-tracking-sms error:", err.message);
    return jsonResponse({
      success: false,
      error: err.message
    }, 500);
  }
});
