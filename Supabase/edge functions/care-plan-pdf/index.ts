import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import pdfParse from "https://esm.sh/pdf-parse@1.1.1";
serve(async (req)=>{
  try {
    const { patientId, doctorId, filePath } = await req.json();
    const supabase = createClient(Deno.env.get('APP_URL') ?? '', Deno.env.get('APP_SERVICE_KEY') ?? '');
    //Download the file from Storage
    const { data: fileData, error: downloadError } = await supabase.storage.from('care-plans').download(filePath);
    if (downloadError) throw downloadError;
    //Converting PDF to text
    const arrayBuffer = await fileData.arrayBuffer();
    const buffer = new Uint8Array(arrayBuffer);
    // Parse using pdf-parse natively
    const data = await pdfParse(buffer);
    const extractedText = data.text;
    //Save the text in the table
    const { error: insertError } = await supabase.from('care_plans').insert({
      patient_id: patientId,
      doctor_id: doctorId,
      plan_content: extractedText,
      pdf_url: filePath
    });
    if (insertError) throw insertError;
    return new Response(JSON.stringify({
      success: true,
      text: extractedText
    }), {
      headers: {
        "Content-Type": "application/json"
      }
    });
  } catch (err) {
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500
    });
  }
});
