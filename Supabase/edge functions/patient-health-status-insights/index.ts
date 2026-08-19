// @ts-nocheck
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const patient_id = url.searchParams.get('patient_id');
    const isPdf = url.searchParams.get('pdf') === 'true';
    if (!patient_id) {
      return new Response("Missing patient_id in URL", {
        status: 400,
        headers: corsHeaders
      });
    }
    // Call the RPC function to get patient info + latest reading
    const { data: reportData, error: dbError } = await supabase.rpc('get_health_insights_data', {
      p_patient_id: patient_id
    });
    if (dbError) {
      throw new Error(`Database Error: ${dbError.message}`);
    }
    if (!reportData || !reportData.latest_reading) {
      return new Response("No reading records found for this patient", {
        status: 404,
        headers: corsHeaders
      });
    }
    const patient = reportData.patient || {};
    const doctor = reportData.doctor || {};
    const reading = reportData.latest_reading || {};
    const heartRate = reading.heart_rate || 0;
    const isHighRisk = heartRate > 100;
    const doctorName = doctor.first_name ? `Dr. ${doctor.first_name} ${doctor.last_name || ''}`.trim() : "Dr. Eslam Omar";
    const patientName = patient.first_name ? `${patient.first_name} ${patient.last_name || ''}`.trim() : "Youssef Ali";
    const procedure = "Remote Monitoring";
    // Format Date "04-04-2026"
    const dateObj = reading.created_at ? new Date(reading.created_at) : new Date();
    const formattedDate = `${String(dateObj.getDate()).padStart(2, '0')}-${String(dateObj.getMonth() + 1).padStart(2, '0')}-${dateObj.getFullYear()}`;
    // Styling constants based on risk
    const heartRateColor = isHighRisk ? '#dc2626' : '#ea4335';
    const boxBg = isHighRisk ? '#fef2f2' : '#f0fdf4';
    const boxBorder = isHighRisk ? '#ef4444' : '#22c55e';
    const badgeColor = isHighRisk ? '#ef4444' : '#22c55e';
    const badgeShadow = isHighRisk ? 'rgba(239, 68, 68, 0.4)' : 'rgba(34, 197, 94, 0.4)';
    const statusTitle = isHighRisk ? 'Health Status - Critical' : 'Health Status - Stable';
    const statusMsg = isHighRisk ? 'Immediate medical intervention required due to elevated heart rate detected during remote monitoring.' : 'I recommend full coverage for the Remote Monitoring on a routine, elective basis.';
    const badgeText = isHighRisk ? 'HIGH RISK' : 'NORMAL';
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    const renderHtml = `
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Health Insights</title>
    <style>
        body { margin: 0; background-color: white; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
        @media print {
            body { background: white; padding: 0; }
            .main-bg { padding: 0 !important; background: white !important; }
            .card { box-shadow: none !important; margin: 0 !important; border-radius: 0 !important; max-width: 100% !important; }
        }
    </style>
</head>
<body>
    <div class="main-bg" style="font-family: 'Helvetica Neue', Arial, sans-serif; background-color: #f8fafc; padding: 30px;">
        <div class="card" style="max-width: 850px; margin: 0 auto; background: white; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.05); overflow: hidden;">
            
            <!-- Logos Header -->
            <div style="display: flex; justify-content: space-between; align-items: center; padding: 30px 40px 20px 40px;">
                <img src="${mtiLogo}" alt="MTI Logo" style="height: 60px; object-fit: contain;">
                <img src="${projectLogo}" alt="MediCloud Logo" style="height: 50px; object-fit: contain;">
                <img src="${facultyLogo}" alt="Faculty Logo" style="height: 60px; object-fit: contain;">
            </div>

            <!-- Header -->
            <div style="background-color: #0d5635; padding: 35px 30px; text-align: center; color: white;">
                <h1 style="margin: 0 0 10px 0; font-size: 28px; font-weight: 700; letter-spacing: 0.5px;">Patient Health Insights</h1>
                <div style="font-size: 15px; opacity: 0.9;">MediCloud Official Report</div>
            </div>

            <!-- Body -->
            <div style="padding: 40px;">
                
                <div style="display: flex; justify-content: space-between; padding: 18px 0; border-bottom: 1px solid #f1f5f9; font-size: 16px;">
                    <span style="color: #64748b; font-weight: 500;">Claim Id</span>
                    <span style="color: #0f172a; font-weight: 700;">#${reading.id ? String(reading.id).substring(0, 8) : '7'}</span>
                </div>

                <div style="display: flex; justify-content: space-between; padding: 18px 0; border-bottom: 1px solid #f1f5f9; font-size: 16px;">
                    <span style="color: #64748b; font-weight: 500;">Patient Id</span>
                    <span style="color: #0f172a; font-weight: 700;">PID-${patient_id.substring(0, 8).toUpperCase()}</span>
                </div>

                <div style="display: flex; justify-content: space-between; padding: 18px 0; border-bottom: 1px solid #f1f5f9; font-size: 16px;">
                    <span style="color: #64748b; font-weight: 500;">Patient Name</span>
                    <span style="color: #0f172a; font-weight: 700;">${patientName}</span>
                </div>

                <div style="display: flex; justify-content: space-between; padding: 18px 0; border-bottom: 1px solid #f1f5f9; font-size: 16px;">
                    <span style="color: #64748b; font-weight: 500;">Procedure</span>
                    <span style="color: #0f172a; font-weight: 700;">${procedure}</span>
                </div>

                <div style="display: flex; justify-content: space-between; padding: 18px 0; border-bottom: 1px solid #f1f5f9; font-size: 16px;">
                    <span style="color: #64748b; font-weight: 500;">Date Created</span>
                    <span style="color: #0f172a; font-weight: 700;">${formattedDate}</span>
                </div>

                <div style="display: flex; justify-content: space-between; padding: 18px 0; border-bottom: 1px solid #f1f5f9; font-size: 17px;">
                    <span style="color: #64748b; font-weight: 500;">Heart Rate</span>
                    <span style="color: ${heartRateColor}; font-weight: 800;">${heartRate} BPM</span>
                </div>

                <!-- Recommendation Box -->
                <div style="margin-top: 35px; background-color: ${boxBg}; border-left: 6px solid ${boxBorder}; border-radius: 8px; padding: 25px; position: relative;">
                    
                    <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 15px;">
                        <div style="color: ${isHighRisk ? '#991b1b' : '#065f46'}; font-size: 13px; font-weight: 700;">Attending Doctor Recommendation</div>
                        <div style="background-color: ${badgeColor}; color: white; padding: 5px 14px; border-radius: 20px; font-size: 11px; font-weight: 800; letter-spacing: 0.5px; box-shadow: 0 4px 10px ${badgeShadow};">${badgeText}</div>
                    </div>

                    <h2 style="margin: 0 0 10px 0; font-size: 20px; color: ${isHighRisk ? '#7f1d1d' : '#064e3b'};">${statusTitle}</h2>
                    <div style="font-size: 15px; line-height: 1.6; color: ${isHighRisk ? '#991b1b' : '#065f46'}; opacity: 0.9;">
                        ${statusMsg}
                    </div>

                </div>

                <!-- Signature -->
                <div style="margin-top: 60px; display: flex; justify-content: flex-end;">
                    <div style="text-align: center; width: 220px;">
                        <div style="font-family: 'Georgia', serif; font-style: italic; font-size: 18px; color: #1e293b; margin-bottom: 5px;">
                            ${doctorName}
                        </div>
                        <div style="border-top: 2px solid #334155; margin-bottom: 10px;"></div>
                        <span style="font-size: 12px; font-weight: 700; color: #64748b;">Doctor's Signature</span>
                    </div>
                </div>

            </div>
        </div>
    </div>
</body>
</html>`;
    // --- PDF Generation via api2pdf ---
    if (isPdf) {
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '6d3eee18-3598-4080-8f4a-91e5590d7a5b';
      const pdfFileName = `Insight_${patient_id.substring(0, 8)}.pdf`;
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: renderHtml,
          inline: true,
          fileName: pdfFileName,
          options: {
            printBackground: true,
            format: "A4",
            delay: 1000,
            displayHeaderFooter: true,
            headerTemplate: "<span></span>",
            footerTemplate: "<div style='font-size: 10px; color: #999; text-align: center; width: 100%; padding: 5px 0;'>Page <span class='pageNumber'></span> of <span class='totalPages'></span></div>",
            marginTop: "20px",
            marginBottom: "40px"
          }
        })
      });
      if (!api2pdfResponse.ok) {
        const errText = await api2pdfResponse.text().catch(()=>'Unknown error');
        throw new Error(`PDF Conversion Failed: ${errText}`);
      }
      const pdfResult = await api2pdfResponse.json();
      if (!pdfResult?.FileUrl) {
        throw new Error("PDF Conversion returned no file URL");
      }
      const pdfFetchResponse = await fetch(pdfResult.FileUrl);
      if (!pdfFetchResponse.ok) {
        throw new Error(`Failed to download PDF (${pdfFetchResponse.status})`);
      }
      const pdfBuffer = await pdfFetchResponse.arrayBuffer();
      // -------------------------------------------------------------
      // SAVE TO SUPABASE STORAGE
      // -------------------------------------------------------------
      const filePath = `patient-health-status-insights/${patient_id}/${Date.now()}.pdf`;
      const { error: uploadError } = await supabase.storage.from('system-reports').upload(filePath, pdfBuffer, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) {
        console.error("Storage upload error:", uploadError);
      } else {
        const { data: publicUrlData } = supabase.storage.from('system-reports').getPublicUrl(filePath);
        if (publicUrlData?.publicUrl) {
          // Update the heart_health_readings record that generated this insight!
          await supabase.from('heart_health_readings').update({
            pdf_url: publicUrlData.publicUrl
          }).eq('id', reading.id);
        }
      }
      // -------------------------------------------------------------
      return new Response(pdfBuffer, {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/pdf",
          "Content-Disposition": `inline; filename="${pdfFileName}"`
        }
      });
    }
    // Default HTML Response
    return new Response(renderHtml, {
      headers: {
        ...corsHeaders,
        'Content-Type': 'text/html; charset=utf-8'
      }
    });
  } catch (err) {
    console.error(err);
    return new Response(`<h1>Error</h1><p>${err.message}</p>`, {
      status: 500,
      headers: corsHeaders
    });
  }
});
