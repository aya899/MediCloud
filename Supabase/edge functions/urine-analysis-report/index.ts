import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";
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
    const supabaseUrl = Deno.env.get('SUPABASE_URL') || '';
    const supabaseKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || '';
    const supabase = createClient(supabaseUrl, supabaseKey);
    const url = new URL(req.url);
    const targetPatientId = url.searchParams.get('patient_id') || 'dummy-uuid';
    const customComment = url.searchParams.get('comment') || '';
    // Generate fallback dummy data
    const dateStr = new Date().toISOString().split('T')[0];
    const timeStr = new Date().toLocaleTimeString('en-GB', {
      hour12: false
    });
    let reportData = {
      patient: {
        name: "Yasmine Ahmed El-Khatib",
        age: "22 Y 0 M 0 D",
        sex: "Female",
        request_date: "08/04/2026 23:37",
        patient_no: "65594-1",
        report_date: "15/04/2026 12:21"
      },
      physical: [
        {
          test: "Colour",
          result: "Yellow",
          unit: ""
        },
        {
          test: "Appearance",
          result: "Turbid",
          unit: ""
        },
        {
          test: "pH",
          result: "5.0",
          unit: ""
        },
        {
          test: "Specific Gravity",
          result: "1020",
          unit: ""
        }
      ],
      chemical: [
        {
          test: "Glucose",
          result: "Nil",
          unit: ""
        },
        {
          test: "Bilirubin",
          result: "Nil",
          unit: ""
        },
        {
          test: "Ketone",
          result: "Nil",
          unit: ""
        },
        {
          test: "Protein in urine",
          result: "Nil",
          unit: ""
        },
        {
          test: "Urobilinogen",
          result: "Normal trace",
          unit: ""
        },
        {
          test: "Nitrite in urine",
          result: "Negative",
          unit: ""
        }
      ],
      microscopical: [
        {
          test: "WBC",
          result: "3 - 5",
          unit: "/HPF"
        },
        {
          test: "RBC",
          result: "1 - 3",
          unit: "/HPF"
        },
        {
          test: "Epithelial cells",
          result: "+++",
          unit: ""
        },
        {
          test: "Bacteria",
          result: "Nil",
          unit: ""
        },
        {
          test: "Casts",
          result: "Nil",
          unit: ""
        },
        {
          test: "Crystals",
          result: "Uric acid (few)",
          unit: ""
        },
        {
          test: "Amorphous",
          result: "Urates (+)",
          unit: ""
        },
        {
          test: "Ova",
          result: "Nil",
          unit: ""
        },
        {
          test: "Others",
          result: "Nil",
          unit: ""
        }
      ]
    };
    // Try fetching real DB data
    const { data: dbData, error } = await supabase.rpc('get_urine_analysis_data', {
      target_patient_id: targetPatientId
    });
    if (!error && dbData) {
      reportData = dbData;
    }
    const data = reportData;
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    const htmlContent = `
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; margin: 0; padding: 0; color: #1e293b; background: #ffffff; -webkit-print-color-adjust: exact; }
        .container { padding: 10px 40px; }
        thead { display: table-row-group; }
        
        .logo-table { width: 100%; margin-bottom: 20px; }
        .logo-table img { height: 85px; }

        .patient-box { border-top: 1px solid #e2e8f0; border-bottom: 1px solid #e2e8f0; padding: 15px 0; margin-bottom: 25px; font-size: 13px; }
        .patient-row { display: flex; justify-content: space-between; margin-bottom: 10px; }
        .patient-col { width: 48%; display: flex; }
        .label { font-weight: 700; width: 100px; color: #0f172a; }
        .val { color: #475569; font-weight: 500; flex: 1; }

        .report-title { text-align: center; font-size: 16px; font-weight: 800; color: #0f172a; margin: 30px 0; letter-spacing: 0.5px; }

        .results-table { width: 100%; border-collapse: collapse; font-size: 13px; margin-bottom: 40px; }
        .results-table th { text-align: left; background: #f8fafc; padding: 12px 10px; font-weight: 700; border-top: 1px solid #e2e8f0; border-bottom: 1px solid #e2e8f0; color: #0f172a; }
        .results-table td { padding: 8px 10px; color: #334155; }
        .category-header { font-weight: 700; text-decoration: underline; color: #0f172a; padding-top: 25px !important; padding-bottom: 10px !important; }

        .doc-signature { float: right; border: 1px solid #cbd5e1; padding: 15px 25px; text-align: center; font-size: 12px; border-radius: 2px; margin-bottom: 40px; }
        .doc-name { font-weight: 800; color: #0f172a; font-size: 14px; margin: 5px 0; }
        .clear { clear: both; }

        .system-footer { page-break-inside: avoid; margin-top: 40px; }
        .comment-box { background: #ffffff; padding: 15px; border-radius: 8px; border: 1px solid #cbd5e1; min-height: 50px; font-size: 13px; color: #475569; margin-bottom: 30px; }
    </style>
</head>
<body>
<div class="container">
    <table class="logo-table">
        <tr>
            <td style="text-align: left;"><img src="${facultyLogo}" alt="Faculty"></td>
            <td style="text-align: center;"><img src="${mtiLogo}" alt="University"></td>
            <td style="text-align: right;"><img src="${projectLogo}" alt="Project"></td>
        </tr>
    </table>

    <div class="patient-box">
        <div class="patient-row">
            <div class="patient-col"><div class="label">Name</div><div class="val">${data.patient.name}</div></div>
            <div class="patient-col"><div class="label">Request Date</div><div class="val">${data.patient.request_date}</div></div>
        </div>
        <div class="patient-row">
            <div class="patient-col"><div class="label">Age</div><div class="val">${data.patient.age}</div></div>
            <div class="patient-col"><div class="label">Patient No.</div><div class="val">${data.patient.patient_no}</div></div>
        </div>
        <div class="patient-row">
            <div class="patient-col"><div class="label">Sex</div><div class="val">${data.patient.sex}</div></div>
            <div class="patient-col"><div class="label">Report Date</div><div class="val">${data.patient.report_date}</div></div>
        </div>
    </div>

    <div class="report-title">Urine Analysis</div>

    <table class="results-table">
        <thead>
            <tr>
                <th style="width: 45%;">Test</th>
                <th style="width: 35%;">Result</th>
                <th style="width: 20%;">Unit</th>
            </tr>
        </thead>
        <tbody>
            <tr><td colspan="3" class="category-header">Physical Examination</td></tr>
            ${data.physical.map((item)=>`
            <tr>
                <td>${item.test}</td>
                <td style="font-weight: 600;">${item.result}</td>
                <td>${item.unit}</td>
            </tr>`).join('')}

            <tr><td colspan="3" class="category-header">Chemical Examination</td></tr>
            ${data.chemical.map((item)=>`
            <tr>
                <td>${item.test}</td>
                <td style="font-weight: 600;">${item.result}</td>
                <td>${item.unit}</td>
            </tr>`).join('')}

            <tr><td colspan="3" class="category-header">Microscopical Examination</td></tr>
            ${data.microscopical.map((item)=>`
            <tr>
                <td>${item.test}</td>
                <td style="font-weight: 600;">${item.result}</td>
                <td>${item.unit}</td>
            </tr>`).join('')}
        </tbody>
    </table>

    </table>

    <div class="system-footer">
        <div style="font-size: 14px; font-weight: 800; color: #425c9e; margin-bottom: 8px;">Comments:</div>
        <div class="comment-box">${customComment}</div>
        
        <table style="width: 100%;">
            <tr>
                <td style="width: 50%; vertical-align: top; padding: 0;">
                    <div style="font-size: 14px; font-weight: 800; color: #425c9e; margin-bottom: 15px;">Signature:</div>
                    <div style="width: 280px; border-bottom: 2px dotted #94a3b8;"></div>
                </td>
            </tr>
        </table>
    </div>
</div>
</body>
</html>`;
    const API2PDF_KEY = Deno.env.get('API2PDF_KEY');
    if (!API2PDF_KEY) {
      const fallbackHeaders = new Headers(corsHeaders);
      fallbackHeaders.set('Content-Type', 'text/html; charset=utf-8');
      return new Response(htmlContent, {
        headers: fallbackHeaders
      });
    }
    const marginBlock = "1.5in";
    // Using Api2Pdf to layout custom footers natively
    const api2pdfReq = await fetch('https://v2.api2pdf.com/chrome/pdf/html', {
      method: 'POST',
      headers: {
        'Authorization': API2PDF_KEY,
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
      body: JSON.stringify({
        html: htmlContent,
        inline: true,
        options: {
          delay: 1500,
          displayHeaderFooter: true,
          headerTemplate: "<span></span>",
          footerTemplate: "<div style='width: 100%; margin: 0 40px; border-top: 1px solid #cbd5e1; padding-top: 10px; font-size: 11px; font-family: sans-serif; color: #64748b; display: flex; justify-content: space-between;'><span style='text-align: left;'>Medicloud System - Confidential Report</span><span style='text-align: right;'>Page <span class='pageNumber'></span> of <span class='totalPages'></span></span></div>",
          marginTop: "10px",
          marginBottom: "60px"
        }
      })
    });
    const apiResult = await api2pdfReq.json();
    if (!apiResult.FileUrl) {
      throw new Error(JSON.stringify(apiResult));
    }
    const pdfBufferResp = await fetch(apiResult.FileUrl);
    const pdfBuffer = await pdfBufferResp.arrayBuffer();
    const uniqueId = Math.random().toString(36).substring(2, 8);
    const fileName = `urine-analysis-reports/urine_report_${dateStr}_${uniqueId}.pdf`;
    const { data: uploadData, error: uploadErr } = await supabase.storage.from('system-reports').upload(fileName, pdfBuffer, {
      contentType: 'application/pdf',
      upsert: false
    });
    if (uploadErr) throw uploadErr;
    const { data: publicUrlData } = supabase.storage.from('system-reports').getPublicUrl(fileName);
    const finalHeaders = new Headers(corsHeaders);
    finalHeaders.set('Location', publicUrlData.publicUrl);
    return new Response(null, {
      status: 302,
      headers: finalHeaders
    });
  } catch (error) {
    return new Response(JSON.stringify({
      error: error.message
    }), {
      status: 500,
      headers: corsHeaders
    });
  }
});
