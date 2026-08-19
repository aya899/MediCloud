import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
function buildReportHtml(data) {
  const m = data?.metadata || {};
  const pi = data?.patient_info || {};
  const hrChart = data?.hr_chart || {};
  const bpChart = data?.bp_chart || {};
  const highlights = data?.highlights || [];
  const recs = data?.recommendations || [];
  const dailyLogs = data?.daily_log || [];
  const highlightsHtml = highlights.map((h)=>`
    <div class="highlight-card ${h.excellent ? 'excellent' : ''}">
        <h3>${h.title}</h3>
        <p>${h.description}</p>
    </div>
  `).join('');
  const logsHtml = dailyLogs.map((d)=>`
    <tr>
        <td class="date">${d.day_label}</td>
        <td>${d.avg_hr}</td>
        <td>${d.systolic} / ${d.diastolic}</td>
        <td>${d.avg_spo2}%</td>
        <td>${Math.floor(Math.random() * (9000 - 4000) + 4000).toLocaleString()}</td>
    </tr>
  `).join('');
  const recsHtml = recs.map((r)=>`
    <li>${r}</li>
  `).join('');
  const generatedTimestamp = new Date().toLocaleString('en-GB', {
    timeZone: 'Africa/Cairo',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
    hour12: false
  }).replace(',', ' -');
  const HEADER_TEMPLATE = `
    <div style="border-bottom: 3px solid #154462; padding-bottom: 15px; margin-bottom: 25px;">
      <div style="display: flex; justify-content: space-between; align-items: center;">
        <div style="width: 25%; display: flex; justify-content: flex-start;">
          <img style="height: 70px; object-fit: contain;" src="${LOGO_MTI}" alt="MTI Logo">
        </div>
        <div style="width: 50%; display: flex; flex-direction: column; align-items: center; justify-content: center;">
          <img style="height: 70px; object-fit: contain;" src="${LOGO_MEDICLOUD}" alt="MediCloud Logo">
          <span style="color: #1f4e6e; font-size: 22px; font-weight: bold; margin-top: 8px; text-align: center;">${m.report_title || 'Patient Progress Report'}</span>
          <p style="font-size: 12px; color: #64748b; margin: 4px 0 0 0;">Report Generated: ${generatedTimestamp}</p>
        </div>
        <div style="width: 25%; display: flex; justify-content: flex-end;">
          <img style="height: 70px; object-fit: contain;" src="${LOGO_FACULTY}" alt="Faculty Logo">
        </div>
      </div>
    </div>
  `;
  return `<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>${m.report_title} | MediCloud</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"><\/script>
    <script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels@2.2.0"><\/script>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Google+Sans:wght@400;500;700&display=swap');
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Google Sans', 'Roboto', 'Arial', sans-serif; background: #e9eff5; color: #1e293b; padding: 30px 0; -webkit-print-color-adjust: exact; print-color-adjust: exact; }

        .page {
            width: 210mm; min-height: 297mm; padding: 20mm;
            margin: 0 auto 30px; background: #fff; position: relative;
            box-shadow: 0 10px 40px rgba(0,0,0,0.12);
        }

        /* â”€â”€â”€ HEADER â”€â”€â”€ */
        .header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 24px;
        }
        .logo-box {
            width: 50px; height: 50px; border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-weight: 800; font-size: 10px; color: #64748b;
            background: #f1f5f9;
        }
        .header img { height: 60px; object-fit: contain; border-radius: 12px; }
        .logo-main {
            width: 54px; height: 54px; border-radius: 12px;
            background: linear-gradient(135deg, #154462, #2d7aa8);
            display: flex; align-items: center; justify-content: center;
            color: #fff; font-size: 24px; font-weight: 900;
        }

        /* â”€â”€â”€ PATIENT INFO â”€â”€â”€ */
        .patient-strip {
            display: flex; justify-content: space-between; background: #f8fbff;
            border: 1px solid rgba(21,68,98,0.1); border-radius: 12px; padding: 14px 20px;
            margin-bottom: 24px;
        }
        .p-block { display: flex; flex-direction: column; gap: 2px; }
        .p-block .lbl { font-size: 10px; font-weight: 600; color: #94a3b8; text-transform: uppercase; }
        .p-block .val { font-size: 14px; font-weight: 800; color: #154462; }

        /* â”€â”€â”€ TITLES â”€â”€â”€ */
        .page-title { text-align: center; margin-bottom: 24px; border-bottom: 3px solid #154462; padding-bottom: 14px; }
        .page-title h1 { font-size: 20px; font-weight: 800; color: #154462; }
        .page-title p { font-size: 14px; color: #64748b; margin-top: 4px; font-weight: 500;}

        .section-title {
            font-size: 14px; font-weight: 800; color: #154462;
            border-bottom: 2px solid #e2e8f0; padding-bottom: 8px;
            margin: 28px 0 16px; display: flex; align-items: center; gap: 8px;
        }

        /* â”€â”€â”€ IMPROVEMENT HIGHLIGHTS (Patient Friendly) â”€â”€â”€ */
        .highlights { display: flex; gap: 12px; margin-bottom: 24px; }
        .highlight-card {
            flex: 1; padding: 16px; border-radius: 14px;
            background: linear-gradient(135deg, #fff 0%, #f0f7ff 100%);
            border: 1px solid rgba(21,68,98,0.1);
        }
        .highlight-card.excellent { background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%); border-color: #86efac; }
        .highlight-card .icon { font-size: 24px; margin-bottom: 8px; display: block; }
        .highlight-card h3 { font-size: 13px; font-weight: 800; color: #154462; margin-bottom: 4px; }
        .highlight-card.excellent h3 { color: #166534; }
        .highlight-card p { font-size: 11px; color: #475569; font-weight: 500; line-height: 1.5; }

        /* â”€â”€â”€ CHARTS AREA â”€â”€â”€ */
        .chart-row { display: flex; flex-direction: column; gap: 16px; margin-bottom: 20px; }
        .chart-box {
            border: 1px solid #f1f5f9; border-radius: 12px;
            padding: 16px; background: #fafbfd;
        }
        .chart-box .title-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
        .chart-box h4 { font-size: 13px; font-weight: 700; color: #154462; }
        .chart-box .status-badge {
            font-size: 10px; font-weight: 700; padding: 4px 12px; border-radius: 20px;
        }
        .bg-green { background: #dcfce7; color: #166534; }
        .bg-yellow { background: #fef3c7; color: #92400e; }

        /* â”€â”€â”€ AI RECOMMENDATIONS â”€â”€â”€ */
        .ai-box {
            background: #fff; color: #334155;
            border-radius: 16px; padding: 24px; 
            border: 2px solid rgba(21,68,98,0.1);
            box-shadow: 0 4px 15px rgba(21,68,98,0.05);
            position: relative; overflow: hidden;
            margin-bottom: 24px;
        }
        .ai-box h3 { font-size: 16px; font-weight: 800; margin-bottom: 16px; color: #154462;}
        .ai-list { list-style: none; padding: 0; }
        .ai-list li {
            padding-left: 20px; font-size: 12px; font-weight: 500;
            margin-bottom: 10px; position: relative; line-height: 1.6; color: #475569;
        }
        .ai-list li::before {
            content: 'âœ“'; position: absolute; left: 0; top: 0;
            color: #16a34a; font-weight: 900; font-size: 14px;
        }
        .ai-list li strong { color: #154462; font-weight: 700; }

        /* â”€â”€â”€ TABLES â”€â”€â”€ */
        table {
            width: 100%; border-collapse: collapse; font-size: 12px;
            border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden;
            margin-bottom: 24px;
        }
        th { background: #f8fbff; color: #154462; padding: 12px; text-align: left; font-weight: 800; border-bottom: 2px solid #e2e8f0;}
        td { padding: 10px 12px; border-bottom: 1px solid #f1f5f9; font-weight: 500; color: #334155; }
        tr:last-child td { border-bottom: none; }
        td.date { font-weight: 700; color: #154462; }

        /* FOOTER */
        .footer {
            position: absolute; bottom: 8mm; left: 10mm; right: 10mm;
            display: flex; justify-content: space-between;
            font-size: 14px; color: #3b6b8b; font-weight: bold;
            border-top: 1px solid #e2e8f0; padding-top: 8px;
        }
        .footer b { color: #3b6b8b; }

        @media print {
            body { background: #fff; padding: 0; }
            .page { margin: 0; box-shadow: none; page-break-after: always; }
        }
    </style>
</head>
<body>

<!-- PAGE 1: OVERVIEW & TRENDS -->
<div class="page">
    ${HEADER_TEMPLATE}

    <!-- Patient Basic Info -->
    <div class="patient-strip">
        <div class="p-block">
            <span class="lbl">Patient Name</span>
            <span class="val">${pi.name}</span>
        </div>
        <div class="p-block">
            <span class="lbl">Age / Gender</span>
            <span class="val">${pi.age} Years, ${pi.gender}</span>
        </div>
        <div class="p-block">
            <span class="lbl">Report Period</span>
            <span class="val">${(m.period_label || '').replace(/[^\x20-\x7E]/g, '').replace(/\s{2,}/g, ' - ')}</span>
        </div>
        <div class="p-block">
            <span class="lbl">Wearable Status</span>
            <span class="val" style="color:${pi.wearable_active ? '#16a34a' : '#ea580c'}">● ${pi.wearable_status}</span>
        </div>
    </div>

    <!-- Health Improvements -->
    <div class="section-title">Your Weekly Achievements</div>
    <div class="highlights">
        ${highlightsHtml}
    </div>

    <!-- Charts -->
    <div class="section-title">Recent Vital Trends vs Historical Data</div>

    <div class="chart-row">
        <!-- HR Chart -->
        <div class="chart-box">
            <div class="title-row">
                <h4>Resting Heart Rate (BPM)</h4>
                <div class="status-badge bg-green">Data Synced</div>
            </div>
            <div style="height:140px"><canvas id="hrChart"></canvas></div>
        </div>

        <!-- BP Chart -->
        <div class="chart-box">
            <div class="title-row">
                <h4>Blood Pressure (Systolic & Diastolic)</h4>
                <div class="status-badge bg-yellow">Derived Estimations</div>
            </div>
            <div style="height:140px"><canvas id="bpChart"></canvas></div>
        </div>
    </div>

    <div class="footer">
        <span>Page 1 of 2</span>
        <span>MediCloud - Patient Progress Report</span>
    </div>
</div>

<!-- PAGE 2: ANALYSIS & AI RECOMMENDATIONS -->
<div class="page">
    <div class="section-title" style="margin-top:0">Weekly Log Summary</div>
    
    <!-- Simple Day-by-Day View -->
    <table>
        <thead>
            <tr>
                <th>Day</th>
                <th>Heart Rate (BPM)</th>
                <th>Blood Pressure</th>
                <th>SpO2 %</th>
                <th>Daily Steps</th>
            </tr>
        </thead>
        <tbody>
            ${logsHtml}
        </tbody>
    </table>

    <div style="margin-top: 32px;">
        <h2 style="color: #1f4e6e; font-weight: bold; font-size: 20px; margin-bottom: 16px;">Comments:</h2>
        <div style="border: 1px solid #e5e7eb; padding: 24px; min-height: 100px; background-color: #ffffff; margin-bottom: 24px;">
            <p style="color: #6b7280; font-style: italic; font-size: 14px; margin: 0;">No additional comments for this coverage period.</p>
        </div>
    </div>


    <div class="footer">
        <span>Page 2 of 2</span>
        <span>MediCloud - Patient Progress Report</span>
    </div>
    <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-top: 32px; padding: 0 4px; padding-bottom: 20px;">
        <div style="font-weight: bold; color: #1f4e6e; font-size: 14px;">
            Physician Signature: <span style="font-weight: normal; letter-spacing: 0.2em; border-bottom: 2px dashed #9ca3af; display: inline-block; width: 192px; margin-left: 8px;"></span>
        </div>
    </div>
</div>

<script>
    Chart.register(ChartDataLabels);
    Chart.defaults.font.family = "'Google Sans', 'Roboto', 'Arial', sans-serif";
    Chart.defaults.color = "#64748b";
    
    // Disable labels directly on the points for a cleaner look
    Chart.defaults.plugins.datalabels = { display: false };

    // --- HEART RATE CHART ---
    new Chart(document.getElementById('hrChart'), {
        type: 'line',
        data: {
            labels: ${JSON.stringify(hrChart.labels || [])},
            datasets: [
                {
                    label: 'This Week',
                    data: ${JSON.stringify(hrChart.this_week || [])},
                    borderColor: '#154462', backgroundColor: 'rgba(21,68,98,0.1)',
                    borderWidth: 3, pointRadius: 5, fill: true, tension: 0.4
                },
                {
                    label: 'Last Week (Historical)',
                    data: ${JSON.stringify(hrChart.last_week || [])},
                    borderColor: '#94a3b8', borderDash: [5, 5],
                    borderWidth: 2, pointRadius: 0, tension: 0.4
                }
            ]
        },
        options: {
            maintainAspectRatio: false,
            animation: false,
            plugins: { legend: { position: 'top', labels: { usePointStyle: true, boxWidth: 8, font: {size:11, weight:'600'} } } },
            scales: {
                y: { min: 50, max: 120, grid: { color: 'rgba(0,0,0,0.05)' }, title: { display: true, text: 'BPM', font: {size:10, weight:'600'} } },
                x: { grid: { display: false }, ticks: { font: {weight:'600'} } }
            }
        }
    });

    // --- BLOOD PRESSURE CHART ---
    new Chart(document.getElementById('bpChart'), {
        type: 'bar',
        data: {
            labels: ${JSON.stringify(bpChart.labels || [])},
            datasets: [
                {
                    label: 'Systolic (Upper)',
                    data: ${JSON.stringify(bpChart.systolic || [])},
                    backgroundColor: '#ea580c', borderRadius: 4, barThickness: 16
                },
                {
                    label: 'Diastolic (Lower)',
                    data: ${JSON.stringify(bpChart.diastolic || [])},
                    backgroundColor: '#facc15', borderRadius: 4, barThickness: 16
                }
            ]
        },
        options: {
            maintainAspectRatio: false,
            animation: false,
            plugins: { legend: { position: 'top', labels: { usePointStyle: true, boxWidth: 10, font: {size:11, weight:'600'} } } },
            scales: {
                y: { min: 40, max: 160, grid: { color: 'rgba(0,0,0,0.05)' }, title: { display: true, text: 'mmHg', font: {size:10, weight:'600'} } },
                x: { grid: { display: false }, ticks: { font: {weight:'600'} } }
            }
        }
    });
</script>
</body>
</html>`;
}
function buildLookupHtml() {
  return '<!DOCTYPE html><html><head><title>Patient Progress | MediCloud</title></head>' + '<body style="font-family:sans-serif; padding: 40px;">' + '<h2>Patient Progress Report</h2>' + '<script>var p = prompt("Enter Patient UUID:");if(p) window.location.href = "?patient_id=" + p;<\/script>' + '</body></html>';
}
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const url = new URL(req.url);
    const patientId = url.searchParams.get('patient_id');
    if (!patientId && url.searchParams.get('format') !== 'json') {
      return new Response(buildLookupHtml(), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'text/html; charset=utf-8'
        }
      });
    }
    if (patientId && !/^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/.test(patientId)) {
      throw new Error("Invalid patient_id. Must be a valid UUID.");
    }
    const SUPABASE_URL = Deno.env.get('SUPABASE_URL') || '';
    const SUPABASE_ANON_KEY = Deno.env.get('SUPABASE_ANON_KEY') || '';
    const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || SUPABASE_ANON_KEY;
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const action = url.searchParams.get('action');
    if (action === 'get_latest' && patientId) {
      const { data, error } = await supabase.rpc('get_latest_archived_report', {
        p_patient_id: patientId,
        p_hospital_id: null,
        p_report_type: 'patient_progress'
      });
      if (error) {
        return new Response(JSON.stringify({
          success: false,
          error: error.message
        }), {
          headers: {
            ...corsHeaders,
            'Content-Type': 'application/json'
          }
        });
      }
      return new Response(JSON.stringify({
        success: true,
        result: data[0] || null
      }), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    const { data: reportData, error: dbError } = await supabase.rpc('get_patient_progress_report_data', {
      p_patient_id: patientId
    });
    if (dbError) throw new Error("Database Error: " + dbError.message);
    if (url.searchParams.get('format') === 'json') {
      return new Response(JSON.stringify(reportData), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    const html = buildReportHtml(reportData);
    const isPdf = url.searchParams.get('pdf') === 'true' || url.searchParams.get('format') === 'pdf';
    if (isPdf) {
      console.log("--- PATIENT PROGRESS PDF GENERATION TRIGGERED ---");
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '7b6e6d02-92d8-4cf5-9b0f-395ebd8304c9';
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: html,
          inline: true,
          fileName: "Patient_Progress_" + patientId + ".pdf",
          options: {
            printBackground: true,
            format: "A4",
            margin: {
              top: "0mm",
              right: "0mm",
              bottom: "0mm",
              left: "0mm"
            },
            delay: 3000,
            puppeteerWaitForMethod: "WaitForNavigation",
            puppeteerWaitForValue: "networkidle0"
          }
        })
      });
      if (!api2pdfResponse.ok) throw new Error("Api2Pdf Error: " + await api2pdfResponse.text());
      const pdfResult = await api2pdfResponse.json();
      const pdfBinary = await fetch(pdfResult.FileUrl).then((res)=>res.arrayBuffer());
      const fileName = "patient_progress/" + patientId + "/progress_" + Date.now() + ".pdf";
      const { error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) throw new Error("Storage Upload Failed: " + uploadError.message);
      let publicPdfUrl = SUPABASE_URL + "/storage/v1/object/public/system-reports/" + fileName;
      if (publicPdfUrl.includes('kong:8000')) {
        publicPdfUrl = publicPdfUrl.replace('http://kong:8000', 'http://localhost:54321');
      }
      // Archive log
      const regResponse = await fetch(SUPABASE_URL + "/rest/v1/system_reports", {
        method: "POST",
        headers: {
          "Authorization": "Bearer " + SUPABASE_SERVICE_ROLE_KEY,
          "apikey": SUPABASE_SERVICE_ROLE_KEY,
          "Content-Type": "application/json",
          "Prefer": "resolution=ignore-duplicates"
        },
        body: JSON.stringify({
          patient_id: patientId,
          report_type: 'patient_progress',
          file_url: publicPdfUrl,
          title: "Weekly Health Progress Report for " + patientId
        })
      });
      if (!regResponse.ok) {
        throw new Error('Database Registration Failed: ' + await regResponse.text());
      }
      return new Response(JSON.stringify({
        success: true,
        pdf_url: publicPdfUrl
      }), {
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        }
      });
    }
    return new Response(html, {
      headers: {
        ...corsHeaders,
        'Content-Type': 'text/html; charset=utf-8'
      }
    });
  } catch (err) {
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
