// @ts-nocheck
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: corsHeaders
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const care_id = url.searchParams.get('care_id');
    const isPdf = url.searchParams.get('pdf') === 'true';
    if (!care_id) throw new Error("Missing care_id in URL");
    // Call the RPC function
    const { data: reportData, error: dbError } = await supabase.rpc('get_download_report_data', {
      p_care_id: care_id
    });
    if (dbError) throw new Error(`Database Error: ${dbError.message}`);
    if (!reportData) throw new Error("Report data not found");
    const patient = reportData.patient || {};
    const doctor = reportData.doctor || {};
    const hospital = reportData.hospital || {};
    const medications = reportData.medications || [];
    const lab_tests = reportData.lab_tests || [];
    const radiology = reportData.radiology || [];
    const doctorName = doctor.first_name ? `Dr. ${doctor.first_name} ${doctor.last_name || ''}`.trim() : "Dr. Eslam Omar";
    const clean_care_id = care_id.substring(0, 8);
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    const pdfFileName = `Prescription_${clean_care_id}.pdf`;
    const htmlContent = `
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Patient Medical Prescription</title>
    <style>
        body { 
            font-family: 'Helvetica Neue', Arial, sans-serif; 
            color: #1e293b; 
            margin: 0; 
            padding: 0;
            background: #fff;
        }
        .page {
            width: 210mm;
            margin: 0 auto;
            padding: 10mm 15mm;
            box-sizing: border-box;
            background: #fff;
            min-height: 297mm;
            display: flex;
            flex-direction: column;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
        }
        .logo-side { height: 45px; width: 65px; object-fit: contain; }
        .logo-center { height: 55px; object-fit: contain; }
        
        .report-title-container {
            text-align: center;
            margin-bottom: 20px;
        }
        .report-title { 
            margin: 0 0 8px 0; 
            font-family: 'Helvetica Neue', Arial, sans-serif; 
            font-size: 30px; 
            font-weight: 700; 
            letter-spacing: 0.5px; 
            color: #1F4E79; 
        }
        .title-line {
            width: 100%;
            height: 2px;
            background-color: #1F4E79;
            margin-bottom: 25px;
        }
        
        .patient-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
            display: flex;
            justify-content: space-between;
        }
        .info-col h3 { 
            margin: 0 0 12px 0; 
            font-size: 13px; 
            color: #64748b; 
            text-transform: uppercase; 
            letter-spacing: 1px;
        }
        .data-row { display: flex; margin-bottom: 8px; font-size: 14px; }
        .data-label { width: 120px; font-weight: 600; color: #475569; }
        .data-val { font-weight: 700; color: #1F4E79; text-transform: capitalize; }

        .section {
            margin-bottom: 20px;
            page-break-inside: avoid;
        }
        .section-header {
            font-size: 14px;
            font-weight: 800;
            color: #1F4E79;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            text-transform: capitalize;
        }
        .section-header::before {
            content: '';
            display: inline-block;
            width: 4px;
            height: 14px;
            background: #1F4E79;
            margin-right: 10px;
        }
        .section-body {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 15px;
            font-size: 13px;
            line-height: 1.6;
        }

        table { width: 100%; border-collapse: collapse; }
        th { 
            background: #f1f5f9; 
            color: #1F4E79; 
            font-weight: 700; 
            padding: 10px; 
            text-align: left; 
            font-size: 11px; 
            border-bottom: 2px solid #cbd5e1;
        }
        td { 
            padding: 12px 10px; 
            border-bottom: 1px solid #e2e8f0; 
            color: #334155; 
            font-size: 12px;
        }
        
        .footer {
            margin-top: auto;
            padding-top: 20px;
        }
        .comment-box-title { font-weight: 700; color: #1F4E79; margin-bottom: 8px; font-size: 13px; }
        .comment-box {
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            padding: 15px;
            min-height: 50px;
            margin-bottom: 25px;
            font-size: 12px;
            color: #475569;
        }
        .signature-row {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            padding-bottom: 10px;
        }
        .signature-label { font-weight: 700; color: #1F4E79; font-size: 12px; }
        .signature-line { border-bottom: 1px solid #64748b; width: 150px; display: inline-block; margin-left: 10px; }
        
        .confidential-note {
            text-align: center;
            font-size: 10px;
            color: #94a3b8;
            font-weight: 700;
            text-transform: uppercase;
            padding-top: 15px;
            border-top: 1px solid #e2e8f0;
        }
        
        @media print {
            .page { width: 100%; margin: 0; padding: 10mm 15mm; }
        }
    </style>
</head>
<body>
    <div class="page">
        <div class="header">
            <img src="${mtiLogo}" class="logo-side">
            <img src="${projectLogo}" class="logo-center">
            <img src="${facultyLogo}" class="logo-side">
        </div>

        <div class="report-title-container">
            <h1 class="report-title">Patient Medical Prescription</h1>
            <div class="title-line"></div>
        </div>

        <div class="patient-card">
            <div class="info-col">
                <h3>Patient Details</h3>
                <div class="data-row">
                    <span class="data-label">Name:</span>
                    <span class="data-val">${patient.first_name || 'N/A'} ${patient.last_name || ''}</span>
                </div>
                <div class="data-row">
                    <span class="data-label">Age:</span>
                    <span class="data-val">${patient.age || 'N/A'} Years</span>
                </div>
                <div class="data-row">
                    <span class="data-label">National ID:</span>
                    <span class="data-val">${patient.national_id || 'N/A'}</span>
                </div>
            </div>
            <div class="info-col">
                <h3>Visit Metadata</h3>
                <div class="data-row">
                    <span class="data-label">Doctor:</span>
                    <span class="data-val">${doctorName}</span>
                </div>
                <div class="data-row">
                    <span class="data-label">Date:</span>
                    <span class="data-val">${reportData?.created_at ? new Date(reportData.created_at).toLocaleDateString('en-GB') : 'N/A'}</span>
                </div>
                <div class="data-row">
                    <span class="data-label">Report ID:</span>
                    <span class="data-val">${clean_care_id}</span>
                </div>
            </div>
        </div>

        <div class="section">
            <div class="section-header">Diagnosis</div>
            <div class="section-body">
                ${reportData?.diagnosis_details || 'No diagnosis details provided.'}
            </div>
        </div>

        <div class="section">
            <div class="section-header">Medications</div>
            <div class="section-body" style="padding: 0;">
                <table>
                    <thead>
                        <tr>
                            <th>Medicine</th>
                            <th>Dosage</th>
                            <th>Duration</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${medications.length > 0 ? medications.map((med)=>`
                        <tr>
                            <td>
                                <strong>${med.medicine_name}</strong>
                                <div style="font-size: 10px; color: #64748b;">${med.instructions || ''}</div>
                            </td>
                            <td>${med.dosage}</td>
                            <td>${med.duration}</td>
                        </tr>
                        `).join('') : '<tr><td colspan="3">No medications prescribed.</td></tr>'}
                    </tbody>
                </table>
            </div>
        </div>

        ${lab_tests.length > 0 ? `
        <div class="section">
            <div class="section-header">Lab tests</div>
            <div class="section-body">
                ${lab_tests.map((t)=>`<div style="margin-bottom: 5px;">• ${t.test_name}</div>`).join('')}
            </div>
        </div>` : ''}

        ${radiology.length > 0 ? `
        <div class="section">
            <div class="section-header">Radiology</div>
            <div class="section-body">
                ${radiology.map((r)=>`<div style="margin-bottom: 5px;">• ${r.radiology_type}</div>`).join('')}
            </div>
        </div>` : ''}

        <div class="section">
            <div class="section-header">Clinical notes</div>
            <div class="section-body">
                ${reportData?.clinical_notes || 'No additional notes provided.'}
            </div>
        </div>

        <div class="footer">
            <div class="comment-box-title">Doctor's clinical comments</div>
            <div class="comment-box">
                <!-- Data from database or empty box -->
                ${reportData?.clinical_comments || ''}
            </div>

            <div class="signature-row">
                <div>
                    <span class="signature-label">Doctor's signature:</span>
                    <span class="signature-line"></span>
                </div>
                <div class="signature-label">
                    Report generated: <span style="font-weight: normal; color: #64748b;">${new Date().toLocaleDateString('en-GB')}</span>
                </div>
            </div>

            <div class="confidential-note">
                Medicloud System - Confidential Report
            </div>
        </div>
    </div>
</body>
</html>`;
    if (isPdf) {
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '6d3eee18-3598-4080-8f4a-91e5590d7a5b';
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: htmlContent,
          inline: true,
          fileName: pdfFileName,
          options: {
            printBackground: true,
            format: "A4",
            displayHeaderFooter: true,
            headerTemplate: "<span></span>",
            footerTemplate: "<div style='width: 100%; margin: 0 40px; border-top: 1px solid #cbd5e1; padding-top: 10px; font-size: 8px; font-family: Helvetica; color: #64748b; display: flex; justify-content: space-between;'><span>Medicloud System - Confidential Report</span><span>Page <span class='pageNumber'></span> of <span class='totalPages'></span></span></div>",
            marginTop: "10mm",
            marginBottom: "15mm"
          }
        })
      });
      if (!api2pdfResponse.ok) throw new Error("PDF Conversion Failed");
      const pdfResult = await api2pdfResponse.json();
      const pdfBuffer = await (await fetch(pdfResult.FileUrl)).arrayBuffer();
      const filePath = `download-medical-report/${care_id}/${Date.now()}.pdf`;
      await supabase.storage.from('system-reports').upload(filePath, pdfBuffer, {
        contentType: 'application/pdf',
        upsert: true
      });
      return new Response(pdfBuffer, {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/pdf"
        }
      });
    }
    return new Response(htmlContent, {
      headers: {
        ...corsHeaders,
        "Content-Type": "text/html; charset=utf-8"
      }
    });
  } catch (err) {
    return new Response(`Error: ${err.message}`, {
      status: 500,
      headers: corsHeaders
    });
  }
});
