import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "weekly_health_trend",
  function_name: "report-weekly-health-trend",
  generated_by: "system",
  title: "Weekly Health Trend Report"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG: dual line chart (avg HR + avg SpO2 per day) ──
function renderTrendLineSvg(chart) {
  const W = 560, H = 190, padL = 40, padR = 16, padT = 14, padB = 26;
  const chartW = W - padL - padR, chartH = H - padT - padB;
  if (chart.length === 0) return `<svg width="${W}" height="${H}" xmlns="http://www.w3.org/2000/svg"><text x="${W / 2}" y="${H / 2}" text-anchor="middle" font-size="11" fill="#94a3b8">No data</text></svg>`;
  const hrVals = chart.map((d)=>d.avg_hr ?? 0);
  const spo2Vals = chart.map((d)=>d.avg_spo2 ?? 0);
  const minHR = Math.max(0, Math.min(...hrVals) - 8);
  const maxHR = Math.max(...hrVals) + 8;
  const minSpo2 = Math.max(0, Math.min(...spo2Vals) - 4);
  const maxSpo2 = 100;
  const xScale = (i)=>padL + i / Math.max(1, chart.length - 1) * chartW;
  const yScaleHR = (v)=>padT + chartH - (v - minHR) / Math.max(1, maxHR - minHR) * chartH;
  const yScaleSpo2 = (v)=>padT + chartH - (v - minSpo2) / Math.max(1, maxSpo2 - minSpo2) * chartH;
  const hrPts = chart.map((d, i)=>`${xScale(i).toFixed(1)},${yScaleHR(d.avg_hr ?? 0).toFixed(1)}`).join(" ");
  const spo2Pts = chart.map((d, i)=>`${xScale(i).toFixed(1)},${yScaleSpo2(d.avg_spo2 ?? 0).toFixed(1)}`).join(" ");
  const dotsHR = chart.map((d, i)=>`<circle cx="${xScale(i).toFixed(1)}" cy="${yScaleHR(d.avg_hr ?? 0).toFixed(1)}" r="3" fill="#dc2626"/>`).join("");
  const dotsSpo2 = chart.map((d, i)=>`<circle cx="${xScale(i).toFixed(1)}" cy="${yScaleSpo2(d.avg_spo2 ?? 0).toFixed(1)}" r="3" fill="#0d9488"/>`).join("");
  const xLabels = chart.map((d, i)=>`<text x="${xScale(i).toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="8" fill="#334155">${esc(d.label)}</text>`).join("");
  const legend = `<rect x="${W - 165}" y="8"  width="8" height="8" fill="#dc2626"/><text x="${W - 153}" y="16" font-size="9" fill="#334155">Avg Heart Rate (bpm)</text>` + `<rect x="${W - 165}" y="24" width="8" height="8" fill="#0d9488"/><text x="${W - 153}" y="32" font-size="9" fill="#334155">Avg SpO₂ (%)</text>`;
  const axis = `<line x1="${padL}" y1="${padT + chartH}" x2="${padL + chartW}" y2="${padT + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    ${axis}
    <polyline points="${hrPts}" fill="none" stroke="#dc2626" stroke-width="2.5"/>
    <polyline points="${spo2Pts}" fill="none" stroke="#0d9488" stroke-width="2.5"/>
    ${dotsHR}${dotsSpo2}${xLabels}${legend}
  </svg>`;
}
// ── SVG: stacked bar (warnings + criticals per day) ──
function renderWarnCritBarSvg(rows) {
  const W = 540, H = 165, padL = 36, padB = 24, padT = 10;
  const chartW = W - padL - 16, chartH = H - padB - padT;
  const maxVal = Math.max(1, ...rows.map((d)=>(d.warnings || 0) + (d.criticals || 0)));
  const barW = Math.min(34, chartW / Math.max(1, rows.length) - 8);
  const gap = chartW / Math.max(1, rows.length);
  let bars = "";
  rows.forEach((d, i)=>{
    const x = padL + i * gap + (gap - barW) / 2;
    const hW = (d.warnings || 0) / maxVal * chartH;
    const hC = (d.criticals || 0) / maxVal * chartH;
    const yW = padT + chartH - hW;
    const yC = yW - hC;
    bars += `<rect x="${x.toFixed(1)}" y="${yW.toFixed(1)}" width="${barW}" height="${hW.toFixed(1)}" fill="#f59e0b"/>`;
    bars += `<rect x="${x.toFixed(1)}" y="${yC.toFixed(1)}" width="${barW}" height="${hC.toFixed(1)}" fill="#ef4444" rx="2"/>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="8" fill="#334155">${esc(d.day)}</text>`;
  });
  const legend = `<rect x="${W - 140}" y="8"  width="8" height="8" fill="#ef4444"/><text x="${W - 128}" y="16" font-size="9" fill="#334155">Critical</text>` + `<rect x="${W - 140}" y="22" width="8" height="8" fill="#f59e0b"/><text x="${W - 128}" y="30" font-size="9" fill="#334155">Warning</text>`;
  const axis = `<line x1="${padL}" y1="${padT + chartH}" x2="${W - 16}" y2="${padT + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axis}${bars}${legend}</svg>`;
}
const STYLE = `
*{box-sizing:border-box}
body{font-family:'Segoe UI',Tahoma,Geneva,Verdana,sans-serif;background:#f3f4f6;padding-top:20px;margin:0}
.page-box{width:210mm;height:297mm;background:white;margin:0 auto 2rem;position:relative;overflow:hidden;display:flex;flex-direction:column;padding:1.5rem 2.5rem 3rem}
@media print{body{background:none;padding:0}.page-box{margin:0;page-break-after:always;page-break-inside:avoid}.page-box:last-child{page-break-after:avoid}}
.header-row{display:flex;justify-content:space-between;align-items:center;margin-bottom:.5rem;border-bottom:2px solid #1e293b;padding-bottom:.5rem}
.header-col{width:25%;text-align:center}.header-col.mid{width:50%}
.header-row img{height:5rem;width:auto;margin:0 auto;object-fit:contain}
.header-row .mid img{height:6rem}
h1.report-title{text-align:center;font-size:1.25rem;font-weight:700;color:#1f4e6e;margin:0 0 2px}
p.report-sub{text-align:center;font-size:.75rem;color:#3b6b8b;margin:0 0 .75rem}
h2.section-title{font-size:.875rem;font-weight:700;color:#1f4e6e;border-bottom:1px solid #e2e8f0;padding-bottom:4px;margin:8px 0 8px}
.summary-grid{display:grid;grid-template-columns:1fr 1fr;gap:0 1rem;font-size:.75rem;margin-bottom:1rem}
.summary-row{display:flex;gap:4px;border-bottom:1px solid #f1f5f9;padding:2px 0}
.summary-label{color:#64748b;font-weight:500;width:9rem;text-transform:capitalize}
.summary-value{font-weight:600}
.kpi-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:.75rem;margin-bottom:1.25rem}
.kpi-card{border-width:2px;border-style:solid;border-radius:.5rem;padding:.75rem;text-align:center}
.kpi-val{font-size:1.5rem;font-weight:700;margin:0}
.kpi-label{font-size:.75rem;color:#64748b;margin:4px 0 0}
.chart-wrap{display:flex;justify-content:center;margin-bottom:.75rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:6px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin:.75rem 0}
table.rt{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
table.rt th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.rt td{border:1px solid #334155;padding:4px;font-size:.75rem;text-align:center}
table.rt td.strong{font-weight:700}
table.rt tr.alt{background:#f0f9ff}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.875rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:10rem;margin-left:8px}
`;
function renderHeader() {
  return `<div class="header-row">
    <div class="header-col"><img src="${esc(LOGO_MTI)}" alt="MTI"/></div>
    <div class="header-col mid"><img src="${esc(LOGO_MEDICLOUD)}" alt="MediCloud"/></div>
    <div class="header-col"><img src="${esc(LOGO_FACULTY)}" alt="Faculty"/></div>
  </div>`;
}
function renderFooter(n, total, title) {
  return `<div class="page-footer"><span>Page ${n} of ${total}</span><span>MediCloud — ${esc(title)}</span></div>`;
}
function buildReportHtml(data) {
  const s = data.summary || {};
  const chart = data.chart_data || [];
  const rows = data.rows || [];
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  const TOTAL_PAGES = 2;
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = `
    <div class="kpi-card" style="border-color:#dc2626"><p class="kpi-val" style="color:#dc2626">${esc(s.avg_heart_rate ?? "—")}</p><p class="kpi-label">Avg Heart Rate (bpm)</p></div>
    <div class="kpi-card" style="border-color:#0d9488"><p class="kpi-val" style="color:#0d9488">${esc(s.avg_spo2 ?? "—")}</p><p class="kpi-label">Avg SpO₂ (%)</p></div>
    <div class="kpi-card" style="border-color:#ef4444"><p class="kpi-val" style="color:#ef4444">${esc(s.total_emergencies ?? 0)}</p><p class="kpi-label">Emergencies</p></div>
    <div class="kpi-card" style="border-color:#1f4e6e"><p class="kpi-val" style="color:#1f4e6e">${esc(s.chatbot_sessions ?? 0)}</p><p class="kpi-label">Chatbot Sessions</p></div>`;
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(s.week_start)} – ${esc(s.week_end)} &nbsp;|&nbsp; ${esc(data.metadata?.generated_at)} ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Weekly Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">7-Day Trend</h2>
    <p class="chart-caption">Figure 1: Average Heart Rate &amp; SpO₂ per day</p>
    <div class="chart-wrap">${renderTrendLineSvg(chart)}</div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  const rowsTable = rows.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.day)}</td><td>${esc(r.avg_hr)}</td><td>${esc(r.avg_spo2)}</td><td style="color:#d97706;font-weight:700">${esc(r.warnings)}</td><td style="color:#dc2626;font-weight:700">${esc(r.criticals)}</td></tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title" style="margin-top:0">Daily Warnings &amp; Criticals</h2>
    <p class="chart-caption">Figure 2: Warning vs Critical readings per day</p>
    <div class="chart-wrap">${renderWarnCritBarSvg(rows)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Daily breakdown</p>
    <table class="rt" style="margin-bottom:1.5rem"><thead><tr><th>Day</th><th>Avg HR</th><th>Avg SpO₂</th><th>Warnings</th><th>Criticals</th></tr></thead><tbody>${rowsTable}</tbody></table>
    <div style="margin-top:auto;padding-bottom:5rem">
      <h2 class="section-title">Comments</h2>
      <div class="comments-box"></div>
      <div class="sign-row">
        <div class="sign-label">Signature:<span class="sign-line"></span></div>
        <div class="sign-label">Generated: <span style="font-weight:700;color:#9ca3af;margin-left:8px;text-transform:uppercase">${esc(data.metadata?.generated_at)} ${esc(data.metadata?.generated_time)}</span></div>
      </div>
    </div>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  return `<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><title>${esc(reportTitle)} — MediCloud</title><style>${STYLE}</style></head>
<body>${page1}${page2}</body></html>`;
}
async function fetchWithRetry(url, init, maxRetries = 4) {
  for(let attempt = 0; attempt <= maxRetries; attempt++){
    const res = await fetch(url, init);
    if (res.status !== 429 && res.status < 500) return res;
    if (attempt === maxRetries) return res;
    const waitMs = res.headers.get("retry-after") ? Number(res.headers.get("retry-after")) * 1000 : 1000 * Math.pow(2, attempt) + Math.random() * 500;
    console.warn(`Api2Pdf ${res.status} — retrying in ${Math.round(waitMs)}ms (attempt ${attempt + 1}/${maxRetries})`);
    await new Promise((r)=>setTimeout(r, waitMs));
  }
  throw new Error("fetchWithRetry: exhausted retries");
}
async function processPatient(supabase, patientId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_weekly_health_trend", {
    p_patient_id: patientId
  });
  if (rpcErr) {
    console.error(`[${patientId}] RPC error:`, rpcErr.message);
    throw new Error(rpcErr.message);
  }
  if (!reportData) {
    console.warn(`[${patientId}] No data`);
    return;
  }
  if (!reportData.rows || reportData.rows.length === 0) {
    console.warn(`[${patientId}] No vitals in last 7 days — skipping`);
    return;
  }
  reportData.metadata = {
    report_title: REPORT_CONFIG.title,
    generated_at: new Date().toLocaleDateString("en-GB", {
      timeZone: "Africa/Cairo"
    }),
    generated_time: new Date().toLocaleTimeString("en-US", {
      timeZone: "Africa/Cairo",
      hour: "2-digit",
      minute: "2-digit",
      hour12: true
    })
  };
  const html = buildReportHtml(reportData);
  console.log(`[${patientId}] HTML built (pure static), calling Api2Pdf...`);
  const api2pdfKey = Deno.env.get("API2PDF_KEY1");
  if (!api2pdfKey) throw new Error("API2PDF_KEY1 env var is not set");
  const api2pdfRes = await fetchWithRetry("https://v2.api2pdf.com/chrome/html", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": api2pdfKey
    },
    body: JSON.stringify({
      html,
      inlinePdf: true,
      fileName: `weekly-health-trend-${patientId}.pdf`,
      options: {
        printBackground: true,
        marginTop: "0in",
        marginBottom: "0in",
        marginLeft: "0in",
        marginRight: "0in",
        delay: 1500
      }
    })
  });
  if (!api2pdfRes.ok) {
    const t = await api2pdfRes.text();
    console.error(`[${patientId}] Api2Pdf ${api2pdfRes.status}:`, t);
    throw new Error(`Api2Pdf ${api2pdfRes.status}: ${t}`);
  }
  const { FileUrl, pdf } = await api2pdfRes.json();
  const pdfUrl = FileUrl ?? pdf;
  if (!pdfUrl) throw new Error("Api2Pdf returned no file URL");
  const dl = await fetch(pdfUrl);
  if (!dl.ok) throw new Error(`PDF download failed: ${dl.status}`);
  const pdfBinary = await dl.arrayBuffer();
  const filePath = `${REPORT_CONFIG.report_type}/${patientId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error("Storage upload failed: " + storageErr.message);
  const fileUrl = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/system-reports/${filePath}`;
  const title = `${REPORT_CONFIG.title} — ${new Date().toLocaleDateString("en-GB")}`;
  await supabase.from("system_reports").insert({
    generated_by: "system",
    recipient_role: "patient",
    recipient_id: patientId,
    report_type: REPORT_CONFIG.report_type,
    title,
    file_url: fileUrl,
    is_read: false
  });
  await supabase.from("patient_notifications").insert({
    patient_id: patientId,
    notification_type: "new_report",
    message: "Your Weekly Health Trend report is ready. Tap to view.",
    is_read: false
  });
  console.log(`[${patientId}] Done ✓`);
}
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type"
};
serve(async (req)=>{
  if (req.method === "OPTIONS") return new Response("ok", {
    headers: corsHeaders
  });
  try {
    const supabase = createClient(Deno.env.get("SUPABASE_URL"), Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));
    const { patient_id } = await req.json().catch(()=>({}));
    if (patient_id) {
      await processPatient(supabase, patient_id);
      return new Response(JSON.stringify({
        ok: true,
        patient_id
      }), {
        status: 200
      });
    }
    const { data: patients, error: pErr } = await supabase.from("patients").select("id");
    if (pErr) throw new Error("Failed to fetch patients: " + pErr.message);
    const list = patients ?? [];
    console.log(`Dispatching ${list.length} patients...`);
    const work = Promise.allSettled(list.map((p)=>processPatient(supabase, p.id))).then((results)=>{
      console.log(`Batch complete — success: ${results.filter((r)=>r.status === "fulfilled").length}, failed: ${results.filter((r)=>r.status === "rejected").length}`);
    });
    if (typeof globalThis.EdgeRuntime !== "undefined") {
      globalThis.EdgeRuntime.waitUntil(work);
    } else {
      await work;
    }
    return new Response(JSON.stringify({
      ok: true,
      dispatched: list.length
    }), {
      status: 200
    });
  } catch (e) {
    console.error("Unhandled error:", e);
    return new Response(JSON.stringify({
      error: e.message
    }), {
      status: 500
    });
  }
});
