import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
function buildLookupHtml() {
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Wearable Dashboard Lookup | MediCloud</title>
  <style>
    *{margin:0;padding:0;box-sizing:border-box}
    body{font-family:'Segoe UI',Roboto,sans-serif;background:#f0f4f8;display:flex;justify-content:center;align-items:center;min-height:100vh}
    .card{background:#fff;border-radius:24px;box-shadow:0 12px 40px rgba(0,0,0,.15);overflow:hidden;width:450px;border-top:8px solid #1e4e6d}
    .card-top{background:#1e4e6d;padding:45px 35px;text-align:center}
    .card-top h1{color:#fff;font-size:35px;font-weight:900;font-style:italic}
    .card-top p{color:#a8d4f5;font-size:12px;text-transform:uppercase;letter-spacing:4px;margin-top:10px}
    .card-body{padding:40px 35px}
    .card-body h2{color:#1e4e6d;font-size:22px;font-weight:700;margin-bottom:10px;text-align:center}
    .card-body .desc{color:#64748b;font-size:14px;text-align:center;margin-bottom:30px}
    .card-body input{width:100%;padding:16px 20px;border:2px solid #e2e8f0;border-radius:14px;font-size:16px;color:#1e4e6d;font-weight:600;outline:none;transition:all .3s}
    .card-body input:focus{border-color:#1e4e6d;box-shadow:0 0 0 4px rgba(30,78,109,0.1)}
    .card-body button{width:100%;padding:16px;background:#1e4e6d;color:#fff;border:none;border-radius:14px;font-size:17px;font-weight:700;cursor:pointer;margin-top:20px;transition:all .3s;box-shadow:0 4px 12px rgba(30,78,109,0.2)}
    .card-body button:hover{background:#163a51;transform:translateY(-2px)}
  </style>
</head>
<body>
  <div class="card">
    <div class="card-top"><h1>MediCloud</h1><p>Patient Dashboard Portal</p></div>
    <div class="card-body">
      <h2>Wearable Dashboard</h2>
      <p class="desc">Access the patient's individual wearable health data.</p>
      <input type="text" id="pid" placeholder="e.g. a0000000-0000-0000-0000-000000000001">
      <button onclick="go()">Open Dashboard</button>
    </div>
  </div>
  <script>
    function go(){var id=document.getElementById('pid').value;if(!id){alert('Please enter a Patient ID');return;}var u=new URL(window.location.href);u.searchParams.set('patient_id',id);window.location.href=u.toString();}
  <\/script>
</body>
</html>`;
}
// Cache Chart.js source code to inline it in PDF (avoids CDN loading issues in headless browser)
let _chartJsCache = null;
async function getChartJsSource() {
  if (!_chartJsCache) {
    const res = await fetch('https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js');
    _chartJsCache = await res.text();
  }
  return _chartJsCache;
}
function buildDashboardHtml(data, supabaseUrl, supabaseAnonKey, chartJsInline) {
  const p1 = data?.page_1 || {};
  const p2 = data?.page_2 || {};
  const p3 = data?.page_3 || {};
  const p4 = data?.page_4 || {};
  const pat = p1.patient || {};
  // P1 Chart Data
  const hourlyLabels = JSON.stringify((p1.hourly || []).map((h)=>h.label));
  const hourlyValues = JSON.stringify((p1.hourly || []).map((h)=>h.pct));
  const severityLabels = JSON.stringify((p1.severity || []).map((s)=>s.label));
  const severityValues = JSON.stringify((p1.severity || []).map((s)=>s.pct));
  // P2 Scatter Data
  const rawScatter = p2.scatter || [];
  const formattedScatter = rawScatter.map((d, i)=>{
    let nx = d.x;
    let ny = d.y;
    // Convert raw minute to an actual sequential time string so they don't overlap vertically
    if (typeof nx === 'number') {
      // Spread them out by assigning sequential seconds (since they are ordered by DESC)
      const seconds = Math.max(0, 59 - i * 3);
      nx = '14:' + String(nx).padStart(2, '0') + ':' + String(seconds).padStart(2, '0');
    }
    // Revert the delta offsets (e.g. -10 becomes 70) if we detect an old schema value
    if (typeof ny === 'number' && ny < 60) {
      ny = ny + 80;
    }
    return {
      x: nx,
      y: ny
    };
  });
  // Chart.js requires the timeline to be sorted ascendingly (oldest to newest) to draw lines left-to-right
  const scatterData = JSON.stringify(formattedScatter.reverse());
  const alertHoursRows = (p2.alertHours || []).map((ah, i)=>`
    <tr style="background:${i % 2 !== 0 ? '#daeaf3' : '#ffffff'}">
      <td style="padding:15px 25px; text-align:left">${ah.hour}</td>
      <td style="padding:15px 25px; text-align:center">${ah.count}</td>
    </tr>
  `).join('');
  // P3 Bar Data
  const barCurr = JSON.stringify([
    p3.hr?.curr || 0,
    p3.o2?.curr || 0,
    p3.bp?.curr || 0
  ]);
  const barLast = JSON.stringify([
    p3.hr?.last || 0,
    p3.o2?.last || 0,
    p3.bp?.last || 0
  ]);
  // P4 Timestamps Row
  const tsRows = (p4.timestamps || []).map((t, i)=>{
    const statusColor = t.status === 'Critical' ? '#c84131' : '#df8217';
    return `
    <tr style="background:${i % 2 !== 0 ? '#daeaf3' : '#ffffff'}">
      <td style="padding:15px; text-align:center">${t.ts}</td>
      <td style="padding:15px; text-align:center">${Math.round(t.hr)} bpm</td>
      <td style="padding:15px; text-align:center">${Number(t.o2).toFixed(1)}%</td>
      <td style="padding:15px; text-align:center; color:${statusColor}; font-weight:800">${t.status}</td>
      <td style="padding:15px; text-align:center; color:#333">${t.note}</td>
    </tr>`;
  }).join('');
  const dateStr = new Date().toLocaleString('en-GB', {
    timeZone: 'Africa/Cairo',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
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
          <span style="color: #1f4e6e; font-size: 22px; font-weight: bold; margin-top: 8px; text-align: center;">Wearable Device Dashboard Metrics</span>
          <p style="font-size: 12px; color: #64748b; margin: 4px 0 0 0;">Report Generated: ${dateStr}</p>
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
  <title>Wearable Dashboard | ${pat.name || 'Patient'}</title>
  ${chartJsInline ? `<script>${chartJsInline}<\/script>` : `<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"><\/script>`}
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Google+Sans:wght@400;500;700&display=swap');
    
    * { margin:0; padding:0; box-sizing:border-box; }
    body { font-family:'Google Sans', 'Roboto', 'Arial', sans-serif; background:#f5f7f9; color:#334155; padding:40px 0; -webkit-print-color-adjust:exact; print-color-adjust:exact; }
    
    .page-box { width:210mm; min-height:297mm; background:#fff; margin:0 auto 40px; box-shadow:0 10px 30px rgba(0,0,0,.1); position:relative; padding:50px 70px 80px; }
    
    .header { display:flex; justify-content:space-between; align-items:center; padding-bottom:20px; border-bottom:3px solid #000; margin-bottom:30px; }
    .header img { height:75px; object-fit:contain; }
    
    /* Typography */
    .main-title { text-align:center; font-size:26px; font-weight:900; color:#153e5c; margin-bottom:50px; }
    .sub-title { font-size:18px; font-weight:800; color:#2a72a0; margin-bottom:15px; border-bottom:1px solid #daeaf3; padding-bottom:10px; }
    .center-title { text-align:center; font-size:18px; font-weight:800; color:#153e5c; margin-bottom:30px; }
    
    /* Tables */
    table { width:100%; border-collapse:collapse; margin-bottom:40px; font-size:14px; font-weight:600; }
    th { background:#173752; color:#fff; font-weight:800; padding:15px; text-align:center; border:none; }
    td { padding:15px; text-align:center; border:none; color:#1e293b; }
    
    /* Simple Info Table Override */
    .info-table td { background:#daeaf3; }
    .info-table th { font-weight:700; }

    /* Layout Grids */
    .pie-grid { display:grid; grid-template-columns:1fr 1fr; gap:20px; align-items:center; margin-bottom:50px; }
    .pie-wrap { position:relative; height:300px; display:flex; justify-content:center; }
    
    .text-analysis { margin-bottom:20px; font-size:15px; line-height:2.0; color:#475569; }
    .text-analysis strong { color:#1e293b; font-weight:800; }
    
    .chart-box { border:1px solid #e2e8f0; border-radius:4px; padding:20px; height:450px; margin-bottom:30px; }
    
    .stamp-row { margin-top:80px; font-size:15px; font-weight:800; color:#153e5c; display:flex; justify-content:space-between; }
    .date-val { color:#94a3b8; font-weight:600; }
    .medicloud-logo { margin-top:40px; font-size:15px; font-weight:900; color:#153e5c; }
    .comment-box { width:100%; min-height:160px; border:2px solid #cbd5e1; border-radius:16px; padding:20px; margin-top:16px; margin-bottom:24px; background:#f8fafc; }
    .footer { position:absolute; bottom:8mm; left:10mm; right:10mm; display:flex; justify-content:space-between; font-size:14px; color:#3b6b8b; font-weight:bold; border-top:1px solid #e2e8f0; padding-top:8px; }
    .footer b { color:#3b6b8b; }

    @media print { body { background:none; padding:0; } .page-box { margin:0; box-shadow:none; page-break-after:always; } }
  </style>
</head>
<body>

  <!-- PAGE 1 -->
  <div class="page-box">
    ${HEADER_TEMPLATE}
    
    <div class="sub-title">Patient Identification Data</div>
    <table class="info-table">
      <thead><tr><th>Patient ID</th><th>Patient Name</th><th>Gender</th><th>Age</th></tr></thead>
      <tbody><tr><td>${pat.id}</td><td>${pat.name}</td><td>${pat.gender}</td><td>${pat.age}</td></tr></tbody>
    </table>

    <div class="center-title">24-Hour Clock Pie Chart</div>
    <div class="pie-grid">
      <div class="pie-wrap"><canvas id="pieClock"></canvas></div>
      <div class="pie-wrap"><canvas id="pieSeverity"></canvas></div>
    </div>

    ${p1.text?.hr ? `
    <div style="background:#e0f2fe; border-radius:20px; padding:25px; margin-top:20px; border:1px solid #bae6fd">
      <h4 style="color:#0369a1; margin-bottom:10px; font-weight:900">Summary Analysis</h4>
      <p style="font-size:14px; line-height:1.6; color:#0c4a6e">
        Between <strong>${p1.text?.start}</strong> and <strong>${p1.text?.end}</strong>, the patient maintained an average heart rate of <strong>${p1.text?.hr} bpm</strong>. 
        This period represents the most consistent link with the wearable device. Data sync density was highest in the late afternoon.
      </p>
    </div>` : ''}
    <div class="footer"><span>Page 1 of 4</span><span>MediCloud - Wearable Device Dashboard</span></div>
  </div>

  <!-- PAGE 2 -->
  <div class="page-box">
    <div class="sub-title" style="margin-top:20px">Recovery Rate</div>
    
    <div class="chart-box">
      <canvas id="scatterRecovery"></canvas>
    </div>

    ${p2.summary || p2.alertHours && p2.alertHours.length > 0 ? `
    <div class="text-analysis" style="margin-bottom:30px">
      <p>Text Analysis:</p>
      <p>â†’ ${p2.summary}</p>
    </div>

    ${p2.alertHours && p2.alertHours.length > 0 ? `
    <table>
      <thead>
        <tr><th style="text-align:left; padding-left:25px">Hour Block</th><th>Alert Count</th></tr>
      </thead>
      <tbody>
        ${alertHoursRows}
      </tbody>
    </table>` : ''}
    ` : '<p style="text-align:center; color:#94a3b8; font-style:italic">No recent alert activity detected for this period.</p>'}
    <div class="footer"><span>Page 2 of 4</span><span>MediCloud - Wearable Device Dashboard</span></div>
  </div>

  <!-- PAGE 3 -->
  <div class="page-box">
    <div class="chart-box" style="margin-top:40px; height:500px">
      <canvas id="barComparison"></canvas>
    </div>

    <div class="sub-title" style="margin-top:20px">Text Analysis or Comparison Table</div>
    <table>
      <thead>
        <tr><th style="text-align:left; padding-left:25px">Metric</th><th>Current Month</th><th>Last Month</th></tr>
      </thead>
      <tbody>
        <tr>
          <td style="text-align:left; padding-left:25px; font-weight:800">Heart Rate</td>
          <td>${p3.hr?.curr} BPM</td>
          <td>${p3.hr?.last ? p3.hr.last + ' BPM' : 'â€”'}</td>
        </tr>
        <tr style="background:#daeaf3">
          <td style="text-align:left; padding-left:25px; font-weight:800">Oxygen Level</td>
          <td>${Number(p3.o2?.curr).toFixed(1)}%</td>
          <td>${p3.o2?.last ? Number(p3.o2.last).toFixed(1) + '%' : 'â€”'}</td>
        </tr>
        <tr>
          <td style="text-align:left; padding-left:25px; font-weight:800">Blood Pressure</td>
          <td>${p3.bp?.curr} mmHg</td>
          <td>${p3.bp?.last ? p3.bp.last + ' mmHg' : 'â€”'}</td>
        </tr>
      </tbody>
    </table>
    <div class="footer"><span>Page 3 of 4</span><span>MediCloud - Wearable Device Dashboard</span></div>
  </div>

  <!-- PAGE 4 -->
  <div class="page-box">
    ${p4.timestamps && p4.timestamps.length > 0 ? `
    <div class="sub-title" style="margin-top:40px">Final Table of Exact Timestamps</div>
    
    <table>
      <thead>
        <tr><th>Timestamp</th><th>Heart Rate</th><th>Blood Oâ‚‚</th><th>Status</th><th>Notes</th></tr>
      </thead>
      <tbody>
        ${tsRows}
      </tbody>
    </table>` : '<div class="sub-title" style="margin-top:40px">Anomalous Event Log</div><p style="text-align:center; color:#94a3b8; font-style:italic; margin-top:50px">No critical anomalies recorded for this patient.</p>'}

    <div style="margin-top: 32px;">
        <h2 style="color: #1f4e6e; font-weight: bold; font-size: 20px; margin-bottom: 16px;">Comments:</h2>
        <div style="border: 1px solid #e5e7eb; padding: 24px; min-height: 100px; background-color: #ffffff; margin-bottom: 24px;">
            <p style="color: #6b7280; font-style: italic; font-size: 14px; margin: 0;">No additional comments for this coverage period.</p>
        </div>
    </div>
    <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-top: 32px; padding: 0 16px; padding-bottom: 20px;">
      <div style="font-weight: bold; color: #1f4e6e; font-size: 14px;">
        Physician Signature: <span style="font-weight: normal; letter-spacing: 0.2em; border-bottom: 2px dashed #9ca3af; display: inline-block; width: 192px; margin-left: 8px;"></span>
      </div>
    </div>

    <div class="medicloud-logo">MediCloud</div>
    <div class="footer"><span>Page 4 of 4</span><span>MediCloud - Wearable Device Dashboard</span></div>
  </div>

  <!-- Scripts -->
  <script type="module">
    import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js/+esm';
    const supabase = createClient('${supabaseUrl}', '${supabaseAnonKey}');
    supabase.channel('dashboard_realtime')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'heart_health_readings', filter: 'patient_id=eq.${data.patient_id}' }, () => window.location.reload())
      .on('postgres_changes', { event: '*', schema: 'public', table: 'emergency_alerts', filter: 'patient_id=eq.${data.patient_id}' }, () => window.location.reload())
      .subscribe();
  <\/script>

  <script>
    Chart.defaults.font.family = "'Google Sans', 'Roboto', 'Arial', sans-serif";
    Chart.defaults.color = "#64748b";
    Chart.defaults.animation = false;

    // 1. Clock Pie (Doughnut)
    new Chart(document.getElementById('pieClock'), {
      type: 'doughnut',
      data: {
        labels: ${hourlyLabels},
        datasets: [{
          data: ${hourlyValues},
          backgroundColor: ['#179b81','#c84131','#de4332','#154462','#e19717','#7ebae1','#a3aeb6'],
          borderWidth: 2,
          borderColor: '#fff'
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { position: 'left', labels: { boxWidth: 12, font: {size:11} } }
        },
        cutout: '45%'
      }
    });

    // 2. Severity Pie (Solid Pie)
    new Chart(document.getElementById('pieSeverity'), {
      type: 'pie',
      data: {
        labels: ${severityLabels},
        datasets: [{
          // Override to exact array from design: High->Blue, Medium->Purple, Low->Orange
          data: ${severityValues},
          backgroundColor: ['#5192c7','#a556a9','#df8217'],
          borderWidth: 2,
          borderColor: '#fff'
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { position: 'left', labels: { boxWidth: 12, font: {size:11} } }
        }
      }
    });

    // 3. Recovery Trend (Line with dots)
    new Chart(document.getElementById('scatterRecovery'), {
      type: 'line',
      data: {
        datasets: [{
          label: 'Heart Rate',
          data: ${scatterData},
          borderColor: '#2e79b7',
          backgroundColor: 'rgba(46, 121, 183, 0.2)',
          fill: true,
          tension: 0.3,
          pointRadius: 6,
          pointHoverRadius: 8
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: { 
            legend: { display: false },
            tooltip: { callbacks: { label: (ctx) => \`HR: \${ctx.parsed.y} BPM at \${ctx.parsed.x}\` } }
        },
        scales: {
          x: { 
            title: { display: true, text: 'Time of Reading (HH:MM:SS)', font: { weight: '800' } }, 
            grid: { color: '#f1f5f9' }
          },
          y: { 
            title: { display: true, text: 'Heart Rate (BPM)', font: { weight: '800' } }, 
            grid: { color: '#f1f5f9' },
            beginAtZero: false,
            suggestedMin: 60
          }
        }
      }
    });

    // 4. Comparison Bar
    new Chart(document.getElementById('barComparison'), {
      type: 'bar',
      data: {
        labels: ['Heart Rate (BPM)', 'Oxygen Level (%)', 'Blood Pressure (mmHg)'],
        datasets: [
          {
            label: 'Current Month',
            data: ${barCurr},
            backgroundColor: '#2772a0',
            barPercentage: 0.8,
            categoryPercentage: 0.8
          },
          {
            label: 'Last Month',
            data: ${barLast},
            backgroundColor: '#8dc5e6',
            barPercentage: 0.8,
            categoryPercentage: 0.8
          }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: { 
          legend: { position: 'top', labels: { boxWidth: 25, boxHeight: 8, font: {size:11} } }
        },
        scales: {
          y: { 
            beginAtZero: true, 
            grid: { color: '#f1f5f9' }
          },
          x: { 
            grid: { display: false }
          }
        }
      }
    });

    // Signal to PDF renderer that all charts are ready
    window.chartsReady = true;
  <\/script>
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
    // Reject hospital IDs (non-UUID format)
    const isUUID = /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/.test(patientId);
    if (!isUUID) {
      throw new Error("Invalid Request: This report requires a Patient UUID but you provided a Hospital ID. Use 'local-health-report' or 'weekly-wearable-connectivity' for hospital reports.");
    }
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const action = url.searchParams.get('action');
    if (action === 'get_latest') {
      const { data, error } = await supabase.rpc('get_latest_archived_report', {
        p_patient_id: patientId,
        p_hospital_id: null,
        p_report_type: 'wearable_dashboard'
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
    const { data: reportData, error: dbError } = await supabase.rpc('get_wearable_device_dashboard', {
      p_patient_id: patientId
    });
    if (dbError) throw new Error("Database Error: " + dbError.message);
    // Inject ID for Realtime
    if (reportData) {
      reportData.patient_id = patientId;
    }
    if (url.searchParams.get('format') === 'json') {
      return new Response(JSON.stringify(reportData), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    const isPdf = url.searchParams.get('pdf') === 'true' || url.searchParams.get('format') === 'pdf';
    // For PDF: fetch Chart.js source and inline it to avoid CDN loading issues in headless browser
    let chartJsInline;
    if (isPdf) {
      try {
        chartJsInline = await getChartJsSource();
      } catch (e) {
        console.warn('Failed to fetch Chart.js for inlining, falling back to CDN:', e);
      }
    }
    const html = buildDashboardHtml(reportData, SUPABASE_URL, SUPABASE_ANON_KEY, chartJsInline);
    if (isPdf) {
      console.log("--- DASHBOARD PDF GENERATION TRIGGERED ---");
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '3162c591-127f-4412-bc3c-ec515ec52f6f';
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: html,
          inline: true,
          fileName: `Wearable_Dashboard_${patientId}.pdf`,
          options: {
            printBackground: true,
            format: "A4",
            margin: {
              top: "0mm",
              right: "0mm",
              bottom: "0mm",
              left: "0mm"
            },
            delay: 5000
          }
        })
      });
      if (!api2pdfResponse.ok) throw new Error(`Api2Pdf Error: ${await api2pdfResponse.text()}`);
      const pdfResult = await api2pdfResponse.json();
      const pdfBinary = await fetch(pdfResult.FileUrl).then((res)=>res.arrayBuffer());
      // AUTO-ARCHIVE TO STORAGE
      const fileName = `wearable_dashboard/${patientId}/view_${Date.now()}.pdf`;
      const { error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) throw new Error(`Storage Upload Failed: ${uploadError.message}`);
      // INDEX IN MEDICAL_DOCUMENTS
      let publicPdfUrl = `${SUPABASE_URL}/storage/v1/object/public/system-reports/${fileName}`;
      if (publicPdfUrl.includes('kong:8000')) {
        publicPdfUrl = publicPdfUrl.replace('http://kong:8000', 'http://localhost:54321');
      }
      const regResponse = await fetch(`${SUPABASE_URL}/rest/v1/system_reports`, {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`,
          "apikey": SUPABASE_SERVICE_ROLE_KEY,
          "Content-Type": "application/json",
          "Prefer": "resolution=ignore-duplicates"
        },
        body: JSON.stringify({
          patient_id: patientId,
          report_type: 'wearable_dashboard',
          file_url: publicPdfUrl,
          title: `Live Generated Wearable Dashboard for ${patientId}`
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
