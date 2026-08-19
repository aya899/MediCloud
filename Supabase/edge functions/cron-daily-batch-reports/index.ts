import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
Deno.serve(async (req)=>{
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? '';
    const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const url = new URL(req.url);
    const reportType = url.searchParams.get('type') || 'daily'; // 'daily' or 'biweekly'
    // 1. Fetch all active patients
    const { data: patients, error: patientsError } = await supabase.from('patients').select('id');
    if (patientsError) {
      throw new Error(`Failed to fetch patients: ${patientsError.message}`);
    }
    if (!patients || patients.length === 0) {
      return new Response(JSON.stringify({
        message: "No patients found."
      }), {
        status: 200,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    console.log(`Found ${patients.length} patients. Starting ${reportType} batch generation...`);
    const results = {
      total: patients.length,
      success: 0,
      failed: 0,
      errors: []
    };
    // 2. Loop through each patient and call the appropriate report generation endpoint
    for (const patient of patients){
      const patientId = patient.id;
      // Determine which function to call based on reportType
      const targetFunction = reportType === 'biweekly' ? 'remote-patient-monitoring' : 'clinical-status-report';
      const reportUrl = `${SUPABASE_URL}/functions/v1/${targetFunction}?patient_id=${patientId}`;
      try {
        console.log(`Generating ${reportType} report for: ${patientId}`);
        const response = await fetch(reportUrl, {
          method: 'GET',
          headers: {
            'Authorization': `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`
          }
        });
        if (response.ok) {
          results.success++;
        } else {
          results.failed++;
          results.errors.push(`Patient ${patientId}: HTTP ${response.status}`);
        }
      } catch (e) {
        results.failed++;
        results.errors.push(`Patient ${patientId}: Exception ${e.message}`);
      }
    }
    console.log("Batch generation completed:", results);
    return new Response(JSON.stringify(results), {
      status: 200,
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      }
    });
  } catch (err) {
    console.error("Batch Job Error:", err);
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500,
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      }
    });
  }
});
