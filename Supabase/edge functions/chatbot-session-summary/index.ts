import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "chatbot_session_summary",
  function_name: "chatbot-session-summary",
  generated_by: "system",
  title: "Chatbot Session Summary"
};
const COLORS = [
  "#1f4e6e",
  "#ef4444",
  "#f59e0b",
  "#10b981",
  "#8b5cf6",
  "#06b6d4",
  "#ec4899"
];
const SEV_COLORS = {
  Low: "#10b981",
  Medium: "#f59e0b",
  High: "#f97316",
  Critical: "#ef4444"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG: diagnosis pie chart ──
function polarToCartesian(cx, cy, r, angleDeg) {
  const rad = (angleDeg - 90) * Math.PI / 180;
  return {
    x: cx + r * Math.cos(rad),
    y: cy + r * Math.sin(rad)
  };
}
function pieSlicePath(cx, cy, r, start, end) {
  const s = polarToCartesian(cx, cy, r, end);
  const e = polarToCartesian(cx, cy, r, start);
  const large = end - start <= 180 ? "0" : "1";
  return `M ${cx} ${cy} L ${s.x.toFixed(2)} ${s.y.toFixed(2)} A ${r} ${r} 0 ${large} 0 ${e.x.toFixed(2)} ${e.y.toFixed(2)} Z`;
}
function renderDiagnosisPieSvg(chartData) {
  const W = 420, H = 185, cx = 120, cy = 90, r = 72;
  const total = chartData.reduce((a, x)=>a + (x.value || 0), 0);
  let slices = "";
  if (total > 0 && chartData.length === 1) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${COLORS[0]}"/>`;
  } else if (total > 0) {
    let angle = 0;
    chartData.forEach((s, i)=>{
      const sweep = s.value / total * 360;
      slices += `<path d="${pieSlicePath(cx, cy, r, angle, angle + sweep)}" fill="${COLORS[i % COLORS.length]}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    });
  } else {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="#94a3b8"/>`;
  }
  const legend = chartData.map((s, i)=>{
    const pct = total > 0 ? (s.value / total * 100).toFixed(0) : "0";
    const y = 20 + i * 18;
    return `<rect x="255" y="${y - 8}" width="8" height="8" fill="${COLORS[i % COLORS.length]}"/>` + `<text x="267" y="${y}" font-size="9" fill="#334155">${esc(s.label)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
}
// ── SVG: severity bar chart ──
function renderSeverityBarSvg(sevData) {
  const W = 520, H = 155, padLeft = 45, padBottom = 26, padTop = 10;
  const chartW = W - padLeft - 20, chartH = H - padBottom - padTop;
  const maxVal = Math.max(1, ...sevData.map((d)=>d.value));
  const barW = Math.min(50, chartW / Math.max(1, sevData.length) - 14);
  const gap = chartW / Math.max(1, sevData.length);
  let bars = "";
  sevData.forEach((d, i)=>{
    const x = padLeft + i * gap + (gap - barW) / 2;
    const h = d.value / maxVal * chartH;
    const y = padTop + (chartH - h);
    const color = SEV_COLORS[d.label] || "#94a3b8";
    bars += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${barW}" height="${h.toFixed(1)}" fill="${color}" rx="3"/>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${(y - 4).toFixed(1)}" text-anchor="middle" font-size="10" fill="${color}" font-weight="600">${d.value}</text>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="9" fill="#334155">${esc(d.label)}</text>`;
  });
  const axis = `<line x1="${padLeft}" y1="${padTop + chartH}" x2="${W - 20}" y2="${padTop + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axis}${bars}</svg>`;
}
// ── SVG: confidence bucket bar chart ──
function renderConfidenceBarSvg(confData) {
  const W = 520, H = 155, padLeft = 45, padBottom = 26, padTop = 10;
  const chartW = W - padLeft - 20, chartH = H - padBottom - padTop;
  const maxVal = Math.max(1, ...confData.map((d)=>d.count));
  const barW = Math.min(60, chartW / Math.max(1, confData.length) - 14);
  const gap = chartW / Math.max(1, confData.length);
  let bars = "";
  confData.forEach((d, i)=>{
    const x = padLeft + i * gap + (gap - barW) / 2;
    const h = d.count / maxVal * chartH;
    const y = padTop + (chartH - h);
    bars += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${barW}" height="${h.toFixed(1)}" fill="#1f4e6e" rx="3"/>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${(y - 4).toFixed(1)}" text-anchor="middle" font-size="10" fill="#1f4e6e" font-weight="600">${d.count}</text>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="9" fill="#334155">${esc(d.label)}</text>`;
  });
  const axis = `<line x1="${padLeft}" y1="${padTop + chartH}" x2="${W - 20}" y2="${padTop + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axis}${bars}</svg>`;
}
const STYLE = `
*{box-sizing:border-box}
body{font-family:'Segoe UI',Tahoma,Geneva,Verdana,sans-serif;background:#f3f4f6;padding-top:20px;margin:0}
.page-box{width:210mm;height:297mm;background:white;margin:0 auto 2rem;position:relative;overflow:hidden;display:flex;flex-direction:column;padding:1.5rem 2.5rem 3rem}
@media print{body{background:none;padding:0}.page-box{margin:0;page-break-after:always;page-break-inside:avoid}.page-box:last-child{page-break-after:avoid}}
.header-row{display:flex;justify-content:space-between;align-items:center;margin-bottom:.5rem;border-bottom:2px solid #1e293b;padding-bottom:.5rem}
.header-col{width:25%;text-align:center}
.header-col.mid{width:50%}
.header-row img{height:5rem;width:auto;margin:0 auto;object-fit:contain}
.header-row .mid img{height:6rem}
h1.report-title{text-align:center;font-size:1.25rem;font-weight:700;color:#1f4e6e;margin:0 0 2px}
p.report-sub{text-align:center;font-size:.75rem;color:#3b6b8b;margin:0 0 .75rem}
h2.section-title{font-size:.875rem;font-weight:700;color:#1f4e6e;border-bottom:1px solid #e2e8f0;padding-bottom:4px;margin:8px 0 8px}
.summary-grid{display:grid;grid-template-columns:1fr 1fr;gap:0 1rem;font-size:.75rem;margin-bottom:1rem}
.summary-row{display:flex;gap:4px;border-bottom:1px solid #f1f5f9;padding:2px 0}
.summary-label{color:#64748b;font-weight:500;width:9rem;text-transform:capitalize}
.summary-value{font-weight:600}
.kpi-grid{display:grid;grid-template-columns:repeat(2,1fr);gap:.75rem;margin-bottom:1.25rem}
.kpi-card{border-width:2px;border-style:solid;border-radius:.5rem;padding:.75rem;text-align:center}
.kpi-val{font-size:1.75rem;font-weight:700;margin:0}
.kpi-label{font-size:.75rem;color:#64748b;margin:4px 0 0}
.chart-wrap{display:flex;justify-content:center;margin-bottom:1rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:8px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin-bottom:1rem}
table.report-table{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
table.report-table.narrow{width:60%;margin:0 auto}
table.report-table th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.report-table td{border:1px solid #334155;padding:4px 4px;font-size:.75rem;text-align:center}
table.report-table td.left{text-align:left;padding-left:8px}
table.report-table td.strong{font-weight:700}
table.report-table td.blue{font-weight:700;color:#1f4e6e}
table.report-table tr.alt{background:#f0f9ff}
.badge{display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600}
.badge.Low{background:#ccfbf1;color:#0f766e}
.badge.Medium{background:#fef3c7;color:#92400e}
.badge.High{background:#ffedd5;color:#c2410c}
.badge.Critical{background:#fecaca;color:#7f1d1d}
.badge.Yes{background:#fecaca;color:#7f1d1d}
.badge.No{background:#f1f5f9;color:#475569}
.badge.Other{background:#f1f5f9;color:#475569}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.875rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:10rem;margin-left:8px}
`;
function badgeSev(v) {
  return [
    "Low",
    "Medium",
    "High",
    "Critical"
  ].includes(v) ? v : "Other";
}
function badgeFlag(v) {
  return [
    "Yes",
    "No"
  ].includes(v) ? v : "Other";
}
function renderHeader() {
  return `<div class="header-row">
    <div class="header-col"><img src="${esc(LOGO_MTI)}" alt="MTI"/></div>
    <div class="header-col mid"><img src="${esc(LOGO_MEDICLOUD)}" alt="MediCloud"/></div>
    <div class="header-col"><img src="${esc(LOGO_FACULTY)}" alt="Faculty"/></div>
  </div>`;
}
function renderFooter(n, total, reportTitle) {
  return `<div class="page-footer"><span>Page ${n} of ${total}</span><span>MediCloud — ${esc(reportTitle)}</span></div>`;
}
function buildReportHtml(data) {
  const s = data.summary || {};
  const rows = data.rows || [];
  const chartData = data.chart_data || [];
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  // ── Severity distribution (derived from rows) ──
  const sevMap = {};
  rows.forEach((r)=>{
    sevMap[r.severity] = (sevMap[r.severity] || 0) + 1;
  });
  const sevData = Object.entries(sevMap).map(([label, value])=>({
      label,
      value: value
    }));
  // ── Confidence buckets (derived from rows) ──
  const confBuckets = {
    "0–25%": 0,
    "26–50%": 0,
    "51–75%": 0,
    "76–100%": 0
  };
  rows.forEach((r)=>{
    const v = parseFloat(r.confidence);
    if (!isNaN(v)) {
      if (v <= 25) confBuckets["0–25%"]++;
      else if (v <= 50) confBuckets["26–50%"]++;
      else if (v <= 75) confBuckets["51–75%"]++;
      else confBuckets["76–100%"]++;
    }
  });
  const confData = Object.entries(confBuckets).map(([label, count])=>({
      label,
      count: count
    }));
  // ── Pagination for session log ──
  const LOG_ROWS_PER_PAGE = 14;
  const LOG_ROWS_LAST_PAGE = 9;
  const logChunks = (()=>{
    const total = rows.length;
    if (total <= LOG_ROWS_LAST_PAGE) return [
      rows
    ];
    const chunks = [];
    let i = 0;
    while(total - i > LOG_ROWS_LAST_PAGE){
      chunks.push(rows.slice(i, i + LOG_ROWS_PER_PAGE));
      i += LOG_ROWS_PER_PAGE;
    }
    chunks.push(rows.slice(i));
    return chunks;
  })();
  const TOTAL_PAGES = 2 + logChunks.length;
  // ── Page 1: Summary + KPIs + Diagnosis pie + Diagnosis table ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = `
    <div class="kpi-card" style="border-color:#1f4e6e"><p class="kpi-val" style="color:#1f4e6e">${esc(s.total_sessions ?? 0)}</p><p class="kpi-label">Total Sessions</p></div>
    <div class="kpi-card" style="border-color:#ef4444"><p class="kpi-val" style="color:#ef4444">${esc(s.red_flag_sessions ?? 0)}</p><p class="kpi-label">Red Flag Sessions</p></div>`;
  const diagTotal = chartData.reduce((a, x)=>a + (x.value || 0), 0);
  const diagTableRows = chartData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td class="left">${esc(r.label)}</td><td class="strong">${esc(r.value)}</td><td>${diagTotal > 0 ? (r.value / diagTotal * 100).toFixed(1) + "%" : "—"}</td></tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Session Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">Diagnosis Distribution</h2>
    <p class="chart-caption">Figure 1: Sessions by diagnosis</p>
    <div class="chart-wrap">${renderDiagnosisPieSvg(chartData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Sessions per diagnosis</p>
    <table class="report-table"><thead><tr><th>Diagnosis</th><th>Sessions</th><th>% of Total</th></tr></thead><tbody>${diagTableRows}</tbody></table>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Page 2: Severity bar + table + Confidence bar + table ──
  const sevTotal = sevData.reduce((a, x)=>a + x.value, 0);
  const sevTableRows = sevData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td><span class="badge ${badgeSev(r.label)}">${esc(r.label)}</span></td><td class="strong">${esc(r.value)}</td><td>${sevTotal > 0 ? (r.value / sevTotal * 100).toFixed(1) + "%" : "—"}</td></tr>`).join("");
  const confTableRows = confData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.label)}</td><td class="strong">${esc(r.count)}</td></tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title">Severity Breakdown</h2>
    <p class="chart-caption">Figure 2: Sessions by overall severity</p>
    <div class="chart-wrap">${renderSeverityBarSvg(sevData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Session counts by severity</p>
    <div class="chart-wrap"><table class="report-table narrow"><thead><tr><th>Severity</th><th>Sessions</th><th>% of Total</th></tr></thead><tbody>${sevTableRows}</tbody></table></div>
    <h2 class="section-title">Confidence Distribution</h2>
    <p class="chart-caption">Figure 3: Sessions by AI confidence range</p>
    <div class="chart-wrap">${renderConfidenceBarSvg(confData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 3: Session count per confidence range</p>
    <div class="chart-wrap"><table class="report-table narrow"><thead><tr><th>Confidence Range</th><th>Sessions</th></tr></thead><tbody>${confTableRows}</tbody></table></div>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Session log pages ──
  const logPages = logChunks.map((chunk, idx)=>{
    const pageNum = 3 + idx;
    const isLast = idx === logChunks.length - 1;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.time)}</td><td class="left">${esc(r.diagnosis)}</td><td><span class="badge ${badgeSev(r.severity)}">${esc(r.severity)}</span></td><td>${esc(r.confidence)}</td><td><span class="badge ${badgeFlag(r.red_flag)}">${esc(r.red_flag)}</span></td></tr>`).join("");
    const commentsBlock = isLast ? `<div style="margin-top:auto;padding-bottom:5rem">
      <h2 class="section-title">Comments</h2>
      <div class="comments-box"></div>
      <div class="sign-row">
        <div class="sign-label">Signature:<span class="sign-line"></span></div>
        <div class="sign-label">Generated: <span style="font-weight:700;color:#9ca3af;margin-left:8px;text-transform:uppercase">${esc(data.metadata?.generated_at)} ${esc(data.metadata?.generated_time)}</span></div>
      </div>
    </div>` : "";
    return `<div class="page-box">
      ${renderHeader()}
      <h2 class="section-title">Session Log${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 4: All chatbot sessions in the last 24 hours</p>
      <table class="report-table" style="margin-bottom:2rem"><thead><tr><th>Time</th><th>Diagnosis</th><th>Severity</th><th>Confidence</th><th>Red Flag</th></tr></thead><tbody>${rowsHtml}</tbody></table>
      ${commentsBlock}
      ${renderFooter(pageNum, TOTAL_PAGES, reportTitle)}
    </div>`;
  }).join("");
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>${esc(reportTitle)} - MediCloud</title>
<style>${STYLE}</style>
</head>
<body>
${page1}
${page2}
${logPages}
</body>
</html>`;
}
// ── fetchWithRetry ──
async function fetchWithRetry(url, init, maxRetries = 4) {
  for(let attempt = 0; attempt <= maxRetries; attempt++){
    const res = await fetch(url, init);
    if (res.status !== 429 && res.status < 500) return res;
    if (attempt === maxRetries) return res;
    const retryAfterHeader = res.headers.get("retry-after");
    const waitMs = retryAfterHeader ? Number(retryAfterHeader) * 1000 : 1000 * Math.pow(2, attempt) + Math.random() * 500;
    console.warn(`Api2Pdf ${res.status} — retrying in ${Math.round(waitMs)}ms (attempt ${attempt + 1}/${maxRetries})`);
    await new Promise((r)=>setTimeout(r, waitMs));
  }
  throw new Error("fetchWithRetry: exhausted retries");
}
// ── Process a single patient ──
async function processPatient(supabase, patientId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_chatbot_session_summary", {
    p_patient_id: patientId
  });
  if (rpcErr) {
    console.error(`[${patientId}] RPC error:`, rpcErr.message);
    throw new Error(`RPC error: ${rpcErr.message}`);
  }
  if (!reportData) {
    console.warn(`[${patientId}] No report data returned`);
    return;
  }
  if (!reportData.summary?.total_sessions || reportData.summary.total_sessions === 0) {
    console.warn(`[${patientId}] No sessions in last 24h — skipping`);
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
      fileName: `chatbot-session-${patientId}.pdf`,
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
    const errText = await api2pdfRes.text();
    console.error(`[${patientId}] Api2Pdf error ${api2pdfRes.status}:`, errText);
    throw new Error(`Api2Pdf ${api2pdfRes.status}: ${errText}`);
  }
  const api2pdfJson = await api2pdfRes.json();
  const pdfUrl = api2pdfJson.FileUrl ?? api2pdfJson.pdf;
  if (!pdfUrl) throw new Error("Api2Pdf returned no file URL");
  const pdfDownload = await fetch(pdfUrl);
  if (!pdfDownload.ok) throw new Error(`Failed to download PDF: ${pdfDownload.status}`);
  const pdfBinary = await pdfDownload.arrayBuffer();
  const filePath = `${REPORT_CONFIG.report_type}/${patientId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error(`Storage upload failed: ${storageErr.message}`);
  const fileUrl = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/system-reports/${filePath}`;
  const title = `${REPORT_CONFIG.title} — ${new Date().toLocaleDateString("en-GB")}`;
  const patientName = reportData.summary.patient_name ?? "Unknown Patient";
  const { data: patientMeta } = await supabase.from("patients").select("assigned_doctor_id").eq("id", patientId).single();
  const doctorId = patientMeta?.assigned_doctor_id ?? null;
  const systemReportRows = [
    {
      recipient_role: "patient",
      recipient_id: patientId
    },
    ...doctorId ? [
      {
        recipient_role: "doctor",
        recipient_id: doctorId
      }
    ] : []
  ].map(({ recipient_role, recipient_id })=>({
      generated_by: REPORT_CONFIG.generated_by,
      recipient_role,
      recipient_id,
      report_type: REPORT_CONFIG.report_type,
      title,
      file_url: fileUrl,
      is_read: false
    }));
  const { error: reportErr } = await supabase.from("system_reports").insert(systemReportRows);
  if (reportErr) console.error(`[${patientId}] system_reports insert failed:`, reportErr.message);
  await supabase.from("patient_notifications").insert({
    patient_id: patientId,
    notification_type: "new_report",
    title: REPORT_CONFIG.title,
    message: `Your Chatbot Session Summary for ${new Date().toLocaleDateString("en-GB")} is ready.`,
    reference_url: fileUrl,
    is_read: false
  });
  if (doctorId) {
    await supabase.from("doctor_notifications").insert({
      doctor_id: doctorId,
      notification_type: "new_report",
      title: REPORT_CONFIG.title,
      message: `Chatbot Session Summary for ${patientName} is ready.`,
      reference_url: fileUrl,
      is_read: false
    });
  }
  console.log(`[${patientId}] Done ✓ — notified patient${doctorId ? ", doctor" : ""}`);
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
    const { data: patients, error: pErr } = await supabase.from("patients").select("id").not("assigned_doctor_id", "is", null);
    if (pErr) throw new Error("Failed to fetch patients: " + pErr.message);
    const list = patients ?? [];
    console.log(`Dispatching ${list.length} patients...`);
    const work = Promise.allSettled(list.map((p)=>processPatient(supabase, p.id))).then((results)=>{
      const failed = results.filter((r)=>r.status === "rejected").length;
      const success = results.filter((r)=>r.status === "fulfilled").length;
      console.log(`Batch complete — success: ${success}, failed: ${failed}`);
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
