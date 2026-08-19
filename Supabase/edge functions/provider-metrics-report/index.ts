import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
function buildReportHtml(data, supabaseUrl, supabaseAnonKey) {
  const m = data?.metadata || {};
  const sum = data?.summary || {};
  const eng = data?.engagement || [];
  const rsk = data?.risk_stratification || {};
  const phys = data?.physician_audit || {};
  // Table rows
  const engRows = eng.map((e)=>`<tr><td>${e.type}</td><td>${e.count} Cases</td><td>${e.level}</td></tr>`).join('');
  const riskRows = (rsk.table_rows || []).map((r)=>`<tr><td>${r.risk_level}</td><td>${r.patient_count}</td><td>${r.severity_level}</td></tr>`).join('');
  const physRows = (phys.table_rows || []).map((p)=>`<tr><td>${p.name}</td><td>${p.avg_response}</td><td>${p.status}</td></tr>`).join('');
  // Charts JSON
  const pieData = JSON.stringify(eng.map((e)=>e.count));
  const riskLabels = JSON.stringify(rsk.chart_labels || [
    'Critical (High Risk)',
    'Moderate',
    'Stable (Low Risk)'
  ]);
  const riskData = JSON.stringify(rsk.chart_data || [
    0,
    0,
    0
  ]);
  const physLabels = JSON.stringify(phys.chart_labels || [
    'No Data'
  ]);
  const physData = JSON.stringify(phys.chart_data || [
    0
  ]);
  // Adjust Risk Max scale dynamically
  const riskMax = Math.max(10, ...rsk.chart_data || [
    0
  ]) + 5;
  const physMax = Math.max(10, ...phys.chart_data || [
    0
  ]) + 5;
  return `<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Patient Care & Physician Metrics Report | MediCloud</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels@2.2.0"></script>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800;900&display=swap');
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Outfit', sans-serif; background: #e2e8f0; color: #1e293b; padding: 40px 0; -webkit-print-color-adjust: exact; print-color-adjust: exact; }

        .page {
            width: 210mm; min-height: 297mm; padding: 15mm 20mm;
            margin: 0 auto 30px; background: #fff; position: relative;
            box-shadow: 0 10px 40px rgba(0,0,0,0.15);
            border: 1px solid #d1d5db;
        }

        /* ─── HEADER ─── */
        .header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 20px; border-bottom: 2px solid #154462; padding-bottom: 15px;
        }
        .header img { height: 60px; object-fit: contain; }

        /* ─── TITLE ─── */
        .page-title { text-align: center; margin: 30px 0; }
        .page-title h1 { font-size: 28px; font-weight: 800; color: #154462; letter-spacing: -0.5px; }
        .page-title h3 { font-size: 16px; font-weight: 600; color: #64748b; margin-top: 5px; }

        /* ─── COMMON STYLES ─── */
        .section-header { 
            font-size: 18px; font-weight: 800; color: #154462; 
            margin: 25px 0 15px; display: flex; align-items: center; 
        }

        /* ─── TABLES ─── */
        table {
            width: 100%; border-collapse: collapse; font-size: 13px;
            margin-bottom: 25px; border-radius: 8px; overflow: hidden;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }
        th {
            background: #154462; color: #fff; padding: 12px 15px;
            text-align: center; font-weight: 700; border: 1px solid #0f3248;
        }
        td {
            padding: 10px 15px; border: 1px solid #e2e8f0;
            text-align: center; font-weight: 600; color: #334155;
            background: #f8fafc;
        }
        tr:nth-child(even) td { background: #eff6ff; }
        .highlight-row td { background: #dbeafe !important; font-weight: 800; color: #1e40af; }

        /* ─── CHART BOXES ─── */
        .chart-box {
            background: #fff; border: 1.5px solid #f1f5f9; border-radius: 16px;
            padding: 20px; text-align: center; margin-bottom: 30px;
        }
        .chart-box.no-border { border: none; padding: 0; }
        .chart-box h3 { font-size: 16px; font-weight: 800; color: #154462; margin-bottom: 20px; }

        /* ─── FOOTER ─── */
        .footer {
            position: absolute; bottom: 15mm; left: 20mm; right: 20mm;
            display: flex; justify-content: space-between; align-items: center;
            font-size: 12px; color: #64748b; font-weight: 700;
            border-top: 1px solid #e2e8f0; padding-top: 10px;
        }
        .footer b { color: #154462; }

        /* ─── PAGE 3 SPECIALS ─── */
        .comment-box {
            width: 100%; height: 200px; border: 2px solid #e2e8f0;
            border-radius: 20px; margin-top: 10px; padding: 20px;
            background: #fff;
        }
        .sig-container {
            display: flex; justify-content: space-between; align-items: flex-end;
            margin-top: 60px;
        }
        .sig-item { text-align: left; }
        .sig-label { font-size: 14px; font-weight: 800; color: #154462; margin-bottom: 10px; }
        .sig-line { width: 180px; border-bottom: 2px dashed #94a3b8; }

        @media print {
            body { background: #fff; padding: 0; }
            .page { margin: 0; box-shadow: none; border: none; page-break-after: always; }
        }
    </style>
</head>
<body>

<!-- ════════════════ PAGE 1 ════════════════ -->
<div class="page">
    <div class="header">
        <img src="${LOGO_MTI}" alt="MTI">
        <img src="${LOGO_MEDICLOUD}" alt="MediCloud">
        <img src="${LOGO_FACULTY}" alt="Faculty">
    </div>

    <div class="page-title">
        <h1>Patient Care & Physician Metrics Report</h1>
        <h3>${m.hospital_id || 'Global Network'}</h3>
    </div>

    <div class="section-header">Weekly Snapshot Table</div>
    <table>
        <thead>
            <tr>
                <th>Total Monitored Patients</th>
                <th>Active Supervising Doctors</th>
                <th>Critical Events Detected</th>
                <th>Avg. Physician Response Time</th>
            </tr>
        </thead>
        <tbody>
            <tr class="highlight-row">
                <td>${sum.total_monitored_patients || 0} Patients</td>
                <td>${sum.active_supervising_doctors || 0} Doctors</td>
                <td>${sum.critical_events_detected || 0} Events</td>
                <td>${sum.avg_physician_response_time || 'N/A'}</td>
            </tr>
        </tbody>
    </table>

    <div class="chart-box no-border">
        <h3>Weekly Patient Activity Distribution</h3>
        <div style="height: 350px; display: flex; justify-content: center;">
            <canvas id="activityPie"></canvas>
        </div>
    </div>

    <div class="section-header">Weekly Patient Engagement & Monitoring Distribution</div>
    <table>
        <thead>
            <tr>
                <th>Activity Type</th>
                <th>Weekly Count</th>
                <th>Engagement Level</th>
            </tr>
        </thead>
        <tbody>
            ${engRows}
        </tbody>
    </table>

    <div class="footer">
        <span>Page <b>1</b> of 3</span>
        <span><b>MediCloud</b></span>
    </div>
</div>

<!-- ════════════════ PAGE 2 ════════════════ -->
<div class="page">
    <div class="chart-box no-border">
        <h3>Weekly Risk Stratification</h3>
        <div style="height: 380px;">
            <canvas id="riskBar"></canvas>
        </div>
    </div>

    <div class="section-header">Patient Population Risk Classification</div>
    <table>
        <thead>
            <tr>
                <th>Risk Level</th>
                <th>Patient Count</th>
                <th>Severity Level</th>
            </tr>
        </thead>
        <tbody>
            ${riskRows}
        </tbody>
    </table>

    <div class="chart-box no-border" style="margin-top: 40px;">
        <h3>Physician Responsiveness to Critical AI Flags</h3>
        <div style="height: 350px;">
            <canvas id="physicianBar"></canvas>
        </div>
    </div>

    <div class="footer">
        <span>Page <b>2</b> of 3</span>
        <span><b>MediCloud</b></span>
    </div>
</div>

<!-- ════════════════ PAGE 3 ════════════════ -->
<div class="page">
    <div class="section-header">Urgent Alert Response Efficiency Audit</div>
    <table>
        <thead>
            <tr>
                <th>Physician Name</th>
                <th>Avg. Response Time</th>
                <th>Performance Status</th>
            </tr>
        </thead>
        <tbody>
            ${physRows}
        </tbody>
    </table>

    <div class="section-header" style="margin-top: 60px; border-top: 2px solid #154462; padding-top: 20px;">Comments</div>
    <div class="comment-box"></div>

    <div class="sig-container">
        <div class="sig-item">
            <div class="sig-label">Signature:</div>
            <div class="sig-line"></div>
        </div>
        <div class="sig-item" style="text-align: right;">
            <div class="sig-label">Report Generated:</div>
            <div style="font-size: 14px; color: #94a3b8; font-weight: 700;">${m.report_date || new Date().toLocaleDateString('en-GB')}</div>
        </div>
    </div>

    <div class="footer">
        <span>Page <b>3</b> of 3</span>
        <span><b>MediCloud</b></span>
    </div>
</div>

<script>
    Chart.register(ChartDataLabels);
    Chart.defaults.font.family = "'Outfit', sans-serif";
    Chart.defaults.animation = false;

    // 1. Activity Pie
    new Chart(document.getElementById('activityPie'), {
        type: 'pie',
        data: {
            labels: ['Wearable Monitoring', 'AI Chatbot Sessions', 'Remote Follow-ups'],
            datasets: [{
                data: ${pieData},
                backgroundColor: ['#1e4e6d', '#5587a8', '#94a3b8'],
                borderWidth: 3,
                borderColor: '#fff'
            }]
        },
        options: {
            maintainAspectRatio: false,
            plugins: {
                legend: { position: 'bottom', labels: { font: { size: 13, weight: '700' }, padding: 20 } },
                datalabels: {
                    color: '#fff',
                    font: { weight: '800', size: 14 },
                    formatter: (val, ctx) => {
                        let total = ctx.chart.data.datasets[0].data.reduce((a, b) => a + b, 0);
                        if (total === 0) return '0%';
                        return ((val / total) * 100).toFixed(1) + '%';
                    }
                }
            }
        }
    });

    // 2. Risk Bar (Vertical)
    new Chart(document.getElementById('riskBar'), {
        type: 'bar',
        data: {
            labels: ${riskLabels},
            datasets: [{
                data: ${riskData},
                backgroundColor: ['#b91c1c', '#f59e0b', '#10b981'],
                borderRadius: 4
            }]
        },
        options: {
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                datalabels: { anchor: 'end', align: 'top', font: { weight: '800', size: 14 }, color: '#154462' }
            },
            scales: {
                y: { 
                    beginAtZero: true, 
                    max: ${riskMax}, 
                    title: { display: true, text: 'Number of Patients', font: { weight: '700' } },
                    grid: { color: '#f1f5f9' }
                },
                x: { grid: { display: false }, ticks: { font: { weight: '700' } } }
            }
        }
    });

    // 3. Physician Bar (Horizontal)
    new Chart(document.getElementById('physicianBar'), {
        type: 'bar',
        data: {
            labels: ${physLabels},
            datasets: [{
                data: ${physData},
                backgroundColor: '#5587a8',
                borderRadius: 4
            }]
        },
        options: {
            indexAxis: 'y',
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                datalabels: { 
                    anchor: 'end', 
                    align: 'end', 
                    font: { weight: '800', size: 12 }, 
                    color: '#154462',
                    formatter: (v) => v + ' min'
                }
            },
            scales: {
                x: { 
                    beginAtZero: true, 
                    max: ${physMax}, 
                    title: { display: true, text: 'Avg. Response Time to AI Alerts (Minutes)', font: { weight: '700' } },
                    grid: { color: '#f1f5f9' }
                },
                y: { grid: { display: false }, ticks: { font: { weight: '700' } } }
            }
        }
    });
</script>
</body>
</html>`;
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
    const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? '';
    const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const SUPABASE_ANON_KEY = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const url = new URL(req.url);
    const hospital_id = url.searchParams.get('hospital_id');
    const custom_hospital_name = url.searchParams.get('hospital_name');
    const patient_id = url.searchParams.get('patient_id');
    if (!hospital_id && !patient_id) {
    // if both are missing, we assume global
    }
    const action = url.searchParams.get('action');
    if (action === 'get_latest') {
      const { data, error } = await supabase.rpc('get_latest_archived_report', {
        p_patient_id: patient_id,
        p_hospital_id: hospital_id,
        p_report_type: 'provider_metrics'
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
    const { data: reportData, error: dbError } = await supabase.rpc('get_provider_metrics_data', {
      p_hospital_id: hospital_id,
      p_patient_id: patient_id
    });
    if (dbError) throw new Error("Database Error: " + dbError.message);
    if (reportData && reportData.metadata && custom_hospital_name) {
      reportData.metadata.hospital_id = custom_hospital_name;
    }
    const html = buildReportHtml(reportData, SUPABASE_URL, SUPABASE_ANON_KEY);
    const isPdf = url.searchParams.get('pdf') === 'true' || url.searchParams.get('format') === 'pdf';
    if (isPdf) {
      console.log("--- PROVIDER METRICS PDF GENERATION TRIGGERED ---");
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || 'c0089449-021d-4707-9336-a99b3263f875';
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: html,
          inline: true,
          fileName: `Provider_Metrics_${hospital_id || 'Global'}.pdf`,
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
      if (!api2pdfResponse.ok) throw new Error(`Api2Pdf Error: ${await api2pdfResponse.text()}`);
      const pdfResult = await api2pdfResponse.json();
      const pdfBinary = await fetch(pdfResult.FileUrl).then((res)=>res.arrayBuffer());
      // AUTO-ARCHIVE TO STORAGE
      const prefix = patient_id ? `patient/${patient_id}` : hospital_id ? `hospital/${hospital_id}` : 'global';
      const fileName = `provider_metrics/${prefix}/metrics_${Date.now()}.pdf`;
      const { error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) throw new Error(`Storage Upload Failed: ${uploadError.message}`);
      // INDEX IN SYSTEM_REPORTS
      let publicPdfUrl = `${SUPABASE_URL}/storage/v1/object/public/system-reports/${fileName}`;
      if (publicPdfUrl.includes('kong:8000')) {
        publicPdfUrl = publicPdfUrl.replace('http://kong:8000', 'http://localhost:54321');
      }
      await fetch(`${SUPABASE_URL}/rest/v1/system_reports`, {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`,
          "apikey": SUPABASE_SERVICE_ROLE_KEY,
          "Content-Type": "application/json",
          "Prefer": "return=representation"
        },
        body: JSON.stringify({
          hospital_id: hospital_id || null,
          patient_id: patient_id || null,
          report_type: 'provider_metrics',
          file_url: publicPdfUrl,
          title: patient_id ? `Patient Care & Physician Metrics for Patient` : `Patient Care & Physician Metrics for ${hospital_id || 'Facility'}`
        })
      });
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
