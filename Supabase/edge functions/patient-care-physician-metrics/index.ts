// @ts-nocheck
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";
import { PDFDocument, rgb, StandardFonts, PageSizes } from "https://esm.sh/pdf-lib@1.17.1";
const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
Deno.serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: CORS
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const isPdf = url.searchParams.get('pdf') === 'true';
    const comment = url.searchParams.get('comment') || 'Operational performance is within established clinical thresholds for this weekly reporting period. No immediate escalations required.';
    // Fetch live data
    const { data: rpcResult, error: rpcError } = await supabase.rpc('get_weekly_physician_performance_report');
    if (rpcError) console.error('RPC Error:', rpcError.message);
    const dbData = rpcResult || {};
    const snapshot = {
      total_patients: dbData?.snapshot?.total_patients ?? 0,
      active_doctors: dbData?.snapshot?.total_doctors ?? 0,
      critical_events: dbData?.snapshot?.critical_events ?? 0,
      avg_response_mins: dbData?.snapshot?.avg_response_mins ?? 0
    };
    const activity = Array.isArray(dbData?.activity) && dbData.activity.length > 0 ? dbData.activity : [
      {
        type: 'Wearable Monitoring',
        count: 0,
        pct: 0
      },
      {
        type: 'AI Chatbot Sessions',
        count: 0,
        pct: 0
      },
      {
        type: 'Remote Follow-ups',
        count: 0,
        pct: 0
      }
    ];
    const risk = Array.isArray(dbData?.risk) && dbData.risk.length > 0 ? dbData.risk : [
      {
        level: 'Stable',
        count: 0,
        severity: 'Normal'
      }
    ];
    const physician = Array.isArray(dbData?.physician) && dbData.physician.length > 0 ? dbData.physician : [];
    const reportDate = dbData?.report_date || new Date().toLocaleDateString('en-GB').replace(/\//g, '-');
    // ── PDF MODE ─────────────────────────────────────────────────────────────
    if (isPdf) {
      const pdfDoc = await PDFDocument.create();
      const page = pdfDoc.addPage(PageSizes.A4);
      const { width, height } = page.getSize();
      const bold = await pdfDoc.embedFont(StandardFonts.HelveticaBold);
      const reg = await pdfDoc.embedFont(StandardFonts.Helvetica);
      // Color palette
      const C = {
        blue: rgb(0.259, 0.361, 0.620),
        teal: rgb(0.165, 0.596, 0.561),
        red: rgb(0.937, 0.267, 0.267),
        amber: rgb(0.961, 0.620, 0.043),
        gray: rgb(0.580, 0.639, 0.722),
        lightGray: rgb(0.945, 0.961, 0.980),
        dark: rgb(0.118, 0.161, 0.235),
        white: rgb(1, 1, 1),
        midGray: rgb(0.2, 0.2, 0.2)
      };
      // ── Header Bar ────────────────────────────────────────────────────────
      page.drawRectangle({
        x: 0,
        y: height - 58,
        width,
        height: 58,
        color: C.blue
      });
      page.drawText('Weekly Physician Performance Summary', {
        x: 20,
        y: height - 28,
        size: 17,
        font: bold,
        color: C.white
      });
      page.drawText(`Clinical Quality & Operational Oversight   •   ${reportDate}`, {
        x: 20,
        y: height - 47,
        size: 8.5,
        font: reg,
        color: rgb(0.8, 0.87, 1)
      });
      let y = height - 75;
      // ── KPI Cards ─────────────────────────────────────────────────────────
      const kpis = [
        {
          label: 'TOTAL PATIENTS',
          value: String(snapshot.total_patients),
          color: C.blue
        },
        {
          label: 'ACTIVE DOCTORS',
          value: String(snapshot.active_doctors),
          color: C.teal
        },
        {
          label: 'ALERTS (7 DAYS)',
          value: String(snapshot.critical_events),
          color: C.red
        },
        {
          label: 'AVG RESPONSE',
          value: `${snapshot.avg_response_mins}m`,
          color: C.amber
        }
      ];
      const cardW = (width - 50) / 4 - 4;
      kpis.forEach((k, i)=>{
        const cx = 20 + i * (cardW + 5);
        page.drawRectangle({
          x: cx,
          y: y - 38,
          width: cardW,
          height: 42,
          color: C.lightGray
        });
        page.drawRectangle({
          x: cx,
          y: y - 38,
          width: 4,
          height: 42,
          color: k.color
        });
        page.drawText(k.value, {
          x: cx + 10,
          y: y - 14,
          size: 15,
          font: bold,
          color: k.color
        });
        page.drawText(k.label, {
          x: cx + 10,
          y: y - 30,
          size: 6.5,
          font: bold,
          color: C.gray
        });
      });
      y -= 52;
      // ─────────────────────────────────────────────────────────────────────
      // Helper: draw a simple table
      // cols: { label, width }[]
      // rows: string[][]
      // ─────────────────────────────────────────────────────────────────────
      const drawTable = (startY, title, cols, rows)=>{
        // Section heading
        page.drawText(title, {
          x: 20,
          y: startY,
          size: 9,
          font: bold,
          color: C.teal
        });
        page.drawLine({
          start: {
            x: 20,
            y: startY - 3
          },
          end: {
            x: width - 20,
            y: startY - 3
          },
          thickness: 0.6,
          color: C.lightGray
        });
        let ty = startY - 18;
        const totalW = cols.reduce((s, c)=>s + c.width, 0);
        // Header row
        page.drawRectangle({
          x: 20,
          y: ty - 4,
          width: totalW,
          height: 16,
          color: C.lightGray
        });
        let cx = 20;
        cols.forEach((c)=>{
          page.drawText(c.label.toUpperCase(), {
            x: cx + 4,
            y: ty + 2,
            size: 6.5,
            font: bold,
            color: C.gray
          });
          cx += c.width;
        });
        ty -= 16;
        // Data rows
        rows.forEach((row, ri)=>{
          if (ri % 2 === 0) {
            page.drawRectangle({
              x: 20,
              y: ty - 4,
              width: totalW,
              height: 15,
              color: rgb(0.98, 0.99, 1)
            });
          }
          cx = 20;
          row.forEach((cell, ci)=>{
            const txt = cell.length > 22 ? cell.slice(0, 21) + '…' : cell;
            page.drawText(txt, {
              x: cx + 4,
              y: ty + 1,
              size: 8,
              font: ci === 0 ? bold : reg,
              color: C.dark
            });
            cx += cols[ci].width;
          });
          page.drawLine({
            start: {
              x: 20,
              y: ty - 4
            },
            end: {
              x: 20 + totalW,
              y: ty - 4
            },
            thickness: 0.3,
            color: C.lightGray
          });
          ty -= 15;
        });
        return ty - 8 // return new y position
        ;
      };
      // ── Risk Table ────────────────────────────────────────────────────────
      const riskRows = risk.map((r)=>[
          r.level,
          `${r.count} Patients`,
          r.severity
        ]);
      y = drawTable(y, 'PATIENT RISK MANAGEMENT', [
        {
          label: 'Risk',
          width: 130
        },
        {
          label: 'Count',
          width: 100
        },
        {
          label: 'Severity',
          width: 100
        }
      ], riskRows);
      // ── Physician Table ───────────────────────────────────────────────────
      const physicianRows = physician.length === 0 ? [
        [
          'No active physicians found',
          '',
          '',
          ''
        ]
      ] : physician.slice(0, 5).map((p)=>[
          p.name,
          p.time > 0 ? `${p.time} min` : '-',
          `${p.ack_count ?? '-'}/${p.total_alerts ?? '-'}`,
          p.status
        ]);
      y = drawTable(y, 'PERFORMANCE AUDITING & ACCOUNTABILITY', [
        {
          label: 'Physician',
          width: 120
        },
        {
          label: 'Avg Response',
          width: 80
        },
        {
          label: 'Alerts',
          width: 60
        },
        {
          label: 'Rating',
          width: 80
        }
      ], physicianRows);
      // ── Activity Table ────────────────────────────────────────────────────
      const activityRows = activity.map((a)=>[
          a.type,
          `${a.count} sessions`,
          `${a.pct}%`
        ]);
      y = drawTable(y, 'ENGAGEMENT & ACTIVITY ANALYSIS', [
        {
          label: 'Method',
          width: 150
        },
        {
          label: 'Weekly Activity',
          width: 110
        },
        {
          label: 'Engagement %',
          width: 80
        }
      ], activityRows);
      // ── Comments Box ──────────────────────────────────────────────────────
      y -= 4;
      page.drawText('CLINICAL SUPERINTENDENT COMMENTS:', {
        x: 20,
        y,
        size: 8,
        font: bold,
        color: C.blue
      });
      y -= 8;
      page.drawRectangle({
        x: 20,
        y: y - 36,
        width: width - 40,
        height: 40,
        color: C.lightGray
      });
      // Wrap comment text
      const maxLineW = width - 60;
      const words = comment.split(' ');
      let line = '';
      let lineY = y - 15;
      for (const w of words){
        const test = line ? `${line} ${w}` : w;
        if (reg.widthOfTextAtSize(test, 8) > maxLineW && line) {
          page.drawText(line, {
            x: 26,
            y: lineY,
            size: 8,
            font: reg,
            color: C.dark
          });
          line = w;
          lineY -= 11;
        } else {
          line = test;
        }
      }
      if (line) page.drawText(line, {
        x: 26,
        y: lineY,
        size: 8,
        font: reg,
        color: C.dark
      });
      y -= 50;
      // ── Signature ─────────────────────────────────────────────────────────
      page.drawLine({
        start: {
          x: 20,
          y: y - 8
        },
        end: {
          x: 200,
          y: y - 8
        },
        thickness: 1,
        color: C.gray,
        dashArray: [
          3,
          3
        ]
      });
      page.drawText('Authorized Physician Signature', {
        x: 20,
        y: y - 20,
        size: 7.5,
        font: bold,
        color: C.blue
      });
      page.drawText(`Finalized: ${new Date().toLocaleDateString('en-GB')}`, {
        x: width - 140,
        y: y - 8,
        size: 7,
        font: reg,
        color: C.gray
      });
      page.drawText(`Record ID: MC-${Math.floor(Math.random() * 90000) + 10000}`, {
        x: width - 140,
        y: y - 18,
        size: 7,
        font: reg,
        color: C.gray
      });
      // ── Footer Bar ────────────────────────────────────────────────────────
      page.drawRectangle({
        x: 0,
        y: 0,
        width,
        height: 22,
        color: C.lightGray
      });
      page.drawText('MEDICLOUD SYSTEM  -  RESTRICTED CONFIDENTIAL MEDICAL SUMMARY', {
        x: 20,
        y: 8,
        size: 6.5,
        font: bold,
        color: C.gray
      });
      page.drawText(`Page 1 of 1`, {
        x: width - 55,
        y: 8,
        size: 6.5,
        font: reg,
        color: C.gray
      });
      // ── Finalize ──────────────────────────────────────────────────────────
      const pdfBytes = await pdfDoc.save();
      const fname = `weekly-physician-performance/${reportDate}_${Date.now()}.pdf`;
      // Background upload to storage
      supabase.storage.from('system-reports').upload(fname, pdfBytes, {
        contentType: 'application/pdf',
        upsert: true
      }).then(({ error: e })=>{
        if (e) console.error('Storage err:', e.message);
      });
      return new Response(pdfBytes, {
        status: 200,
        headers: {
          ...CORS,
          'Content-Type': 'application/pdf',
          'Content-Disposition': `inline; filename="Physician_Performance_Report.pdf"`
        }
      });
    }
    // ── HTML PREVIEW MODE ─────────────────────────────────────────────────
    const html = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Weekly Physician Performance Summary</title>
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2/dist/chart.umd.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels@2.2.0/dist/chartjs-plugin-datalabels.min.js"></script>
  <style>
    body { font-family:'Segoe UI',sans-serif; color:#1e293b; margin:0; background:#fff; }
    .page { width:210mm; min-height:297mm; margin:0 auto; padding:8mm 12mm; box-sizing:border-box; }
    .header { display:flex; justify-content:space-between; align-items:center; padding-bottom:8px; border-bottom:2px solid #f1f5f9; margin-bottom:8px; }
    h1 { margin:0; font-size:20px; font-weight:800; color:#425C9E; text-align:center; }
    .sub { font-size:11px; color:#64748b; text-align:center; margin-top:2px; }
    .metrics-row { display:grid; grid-template-columns:repeat(4,1fr); gap:8px; margin:12px 0; }
    .stat-box { padding:10px; border-radius:8px; text-align:center; border-left:4px solid #425C9E; background:#f8fafc; }
    .stat-val { font-size:20px; font-weight:800; color:#425C9E; display:block; }
    .stat-label { font-size:10px; color:#64748b; font-weight:700; text-transform:uppercase; }
    .section-h { font-size:14px; font-weight:800; color:#2A988F; margin:14px 0 6px; }
    table { width:100%; border-collapse:collapse; }
    th { color:#94a3b8; font-weight:700; padding:6px 8px; text-align:left; font-size:10px; text-transform:uppercase; border-bottom:1px solid #f1f5f9; }
    td { padding:6px 8px; border-bottom:1px solid #f8f9fa; font-size:12px; }
    .badge { padding:3px 8px; border-radius:5px; font-size:9px; font-weight:800; text-transform:uppercase; }
    .bg-green{background:#dcfce7;color:#166534} .bg-yellow{background:#fef3c7;color:#92400e}
    .bg-red{background:#fee2e2;color:#991b1b} .bg-blue{background:#dbeafe;color:#1e40af} .bg-gray{background:#f1f5f9;color:#475569}
    .grid-2 { display:grid; grid-template-columns:1fr 1fr; gap:12px; margin-bottom:12px; }
    .card { background:#fcfcfc; border:1px solid #f1f5f9; border-radius:10px; padding:12px; }
    .chart-box { height:140px; }
    .footer { margin-top:20px; padding-top:8px; border-top:1px solid #f1f5f9; }
    .comment-area { border:1px solid #f1f5f9; border-radius:8px; padding:8px; min-height:40px; font-size:12px; color:#475569; margin:6px 0 14px; }
    .sig-section { display:flex; justify-content:space-between; }
    .sig-line { border-bottom:2px dotted #cbd5e1; height:24px; width:180px; margin-bottom:4px; }
    .sig-text { font-size:13px; font-weight:700; color:#425C9E; }
    .bottom-note { text-align:center; margin-top:10px; font-size:10px; color:#94a3b8; font-weight:600; text-transform:uppercase; }
    .dl-btn {
      display:block; margin:12px auto; padding:10px 28px;
      background:#425C9E; color:#fff; border:none; border-radius:8px;
      font-size:13px; font-weight:700; cursor:pointer; text-align:center; text-decoration:none; width:fit-content;
    }
    .dl-btn:hover { background:#2A988F; }
  </style>
</head>
<body>
<div class="page">
  <a class="dl-btn" href="?pdf=true" target="_blank">⬇ Download as PDF</a>
  <h1>Weekly Physician Performance Summary</h1>
  <div class="sub">Clinical Quality &amp; Operational Oversight &bull; ${reportDate}</div>

  <div class="metrics-row">
    <div class="stat-box"><span class="stat-val">${snapshot.total_patients}</span><span class="stat-label">Total Patients</span></div>
    <div class="stat-box" style="border-left-color:#2A988F"><span class="stat-val" style="color:#2A988F">${snapshot.active_doctors}</span><span class="stat-label">Active Doctors</span></div>
    <div class="stat-box" style="border-left-color:#ef4444"><span class="stat-val" style="color:#ef4444">${snapshot.critical_events}</span><span class="stat-label">Alerts (7 Days)</span></div>
    <div class="stat-box" style="border-left-color:#f59e0b"><span class="stat-val" style="color:#f59e0b">${snapshot.avg_response_mins}m</span><span class="stat-label">Avg Response</span></div>
  </div>

  <div class="section-h">Patient Risk Management</div>
  <div class="grid-2">
    <div class="card"><table><thead><tr><th>Risk</th><th>Patients</th><th>Severity</th></tr></thead><tbody>
      ${risk.map((r)=>`<tr><td><strong>${r.level}</strong></td><td>${r.count}</td><td><span class="badge ${r.severity === 'Critical' ? 'bg-red' : r.severity === 'Warning' ? 'bg-yellow' : 'bg-green'}">${r.severity}</span></td></tr>`).join('')}
    </tbody></table></div>
    <div class="card"><div class="chart-box"><canvas id="riskChart"></canvas></div></div>
  </div>

  <div class="section-h">Performance Auditing &amp; Accountability</div>
  <div class="grid-2">
    <div class="card"><table><thead><tr><th>Physician</th><th>Avg Resp</th><th>Alerts</th><th>Rating</th></tr></thead><tbody>
      ${physician.length === 0 ? '<tr><td colspan="4" style="text-align:center;color:#94a3b8;font-style:italic">No active physicians</td></tr>' : physician.slice(0, 5).map((p)=>`<tr>
            <td><strong>${p.name}</strong></td>
            <td>${p.time > 0 ? p.time + ' min' : '-'}</td>
            <td>${p.ack_count ?? '-'}/${p.total_alerts ?? '-'}</td>
            <td><span class="badge ${p.status === 'Excellent' ? 'bg-green' : p.status === 'Target Met' ? 'bg-blue' : p.status === 'Acceptable' ? 'bg-yellow' : p.status === 'No Alerts' ? 'bg-gray' : 'bg-red'}">${p.status}</span></td>
          </tr>`).join('')}
    </tbody></table></div>
    <div class="card"><div class="chart-box"><canvas id="physicianChart"></canvas></div></div>
  </div>

  <div class="section-h">Engagement &amp; Activity Analysis</div>
  <div class="grid-2">
    <div class="card"><table><thead><tr><th>Method</th><th>Activity</th><th>%</th></tr></thead><tbody>
      ${activity.map((a)=>`<tr><td><strong>${a.type}</strong></td><td>${a.count} sessions</td><td style="color:#2A988F;font-weight:800">${a.pct}%</td></tr>`).join('')}
    </tbody></table></div>
    <div class="card"><div class="chart-box"><canvas id="activityChart"></canvas></div></div>
  </div>

  <div class="footer">
    <div style="font-size:13px;font-weight:800;color:#425C9E;text-transform:uppercase">Clinical Superintendent Comments:</div>
    <div class="comment-area">${comment}</div>
    <div class="sig-section">
      <div><div class="sig-line"></div><div class="sig-text">Authorized Physician Signature</div></div>
      <div style="text-align:right;font-size:10px;color:#64748b">
        Finalized: ${new Date().toLocaleDateString('en-GB')}<br>
        Record: MC-${Math.floor(Math.random() * 90000) + 10000}
      </div>
    </div>
    <div class="bottom-note">MediCloud System - Restricted Confidential Medical Summary</div>
  </div>
</div>
<script>
  Chart.register(ChartDataLabels);
  const riskLabels = ${JSON.stringify(risk.map((r)=>r.level))};
  const riskCounts = ${JSON.stringify(risk.map((r)=>Number(r.count)))};
  const actLabels  = ${JSON.stringify(activity.map((a)=>a.type))};
  const actPcts    = ${JSON.stringify(activity.map((a)=>Number(a.pct)))};
  const phNames    = ${JSON.stringify(physician.slice(0, 5).map((p)=>p.name.split(' ')[0]))};
  const phTimes    = ${JSON.stringify(physician.slice(0, 5).map((p)=>Number(p.time)))};
  const BLUE=['#425C9E','#2A988F','#f59e0b','#ef4444','#94a3b8'];
  const TEAL=['#2A988F','#425C9E','#94a3b8','#f59e0b','#ef4444'];
  new Chart('riskChart',{type:'pie',data:{labels:riskLabels,datasets:[{data:riskCounts,backgroundColor:BLUE.slice(0,riskLabels.length),borderWidth:1,borderColor:'#fff'}]},options:{animation:false,responsive:true,maintainAspectRatio:false,plugins:{legend:{position:'right',labels:{boxWidth:8,font:{size:10}}},datalabels:{color:'#fff',font:{weight:'800',size:9},formatter:(v,c)=>{const t=c.dataset.data.reduce((a,b)=>a+b,0);return t>0?Math.round(v/t*100)+'%':''}}}}});
  new Chart('activityChart',{type:'doughnut',data:{labels:actLabels,datasets:[{data:actPcts,backgroundColor:TEAL.slice(0,actLabels.length),borderWidth:1,borderColor:'#fff'}]},options:{animation:false,responsive:true,maintainAspectRatio:false,cutout:'60%',plugins:{legend:{position:'right',labels:{boxWidth:8,font:{size:10}}},datalabels:{color:'#fff',font:{weight:'800',size:9},formatter:v=>v>0?v+'%':''}}}});
  new Chart('physicianChart',{type:'bar',data:{labels:phNames,datasets:[{label:'Response (min)',data:phTimes,backgroundColor:BLUE.slice(0,phNames.length),borderRadius:4}]},options:{animation:false,responsive:true,maintainAspectRatio:false,plugins:{legend:{display:true,labels:{boxWidth:8,font:{size:9}}},datalabels:{display:false}},scales:{y:{beginAtZero:true,grid:{display:false}},x:{grid:{display:false}}}}});
</script>
</body>
</html>`;
    return new Response(html, {
      status: 200,
      headers: {
        ...CORS,
        'Content-Type': 'text/html; charset=utf-8'
      }
    });
  } catch (err) {
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500,
      headers: {
        ...CORS,
        'Content-Type': 'application/json'
      }
    });
  }
});
