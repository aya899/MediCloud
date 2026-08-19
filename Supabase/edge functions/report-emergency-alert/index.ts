import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "emergency_alert_report",
  function_name: "report-emergency-alert",
  generated_by: "system",
  title: "Emergency Alert Report"
};
const SEV_COLORS = {
  Critical: "#ef4444",
  Warning: "#f59e0b",
  Resolved: "#14b8a6",
  Active: "#f97316"
};
const DEFAULT_COLOR = "#94a3b8";
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG: grouped bar chart (critical vs warning by hour) ──
function renderHourlyBarSvg(chartData) {
  const W = 540, H = 165, padLeft = 30, padBottom = 22, padTop = 10;
  const chartW = W - padLeft - 10, chartH = H - padBottom - padTop;
  const maxVal = Math.max(1, ...chartData.flatMap((d)=>[
      d.critical || 0,
      d.warning || 0
    ]));
  const groupW = chartData.length > 0 ? chartW / chartData.length : 0;
  const barW = Math.min(8, groupW / 2 - 2);
  let bars = "";
  chartData.forEach((d, i)=>{
    const x = padLeft + i * groupW;
    const hC = (d.critical || 0) / maxVal * chartH;
    const hW = (d.warning || 0) / maxVal * chartH;
    bars += `<rect x="${(x + groupW / 2 - barW - 1).toFixed(1)}" y="${(padTop + chartH - hC).toFixed(1)}" width="${barW}" height="${hC.toFixed(1)}" fill="#ef4444" rx="1"/>`;
    bars += `<rect x="${(x + groupW / 2 + 1).toFixed(1)}"         y="${(padTop + chartH - hW).toFixed(1)}" width="${barW}" height="${hW.toFixed(1)}" fill="#f59e0b" rx="1"/>`;
    if (i % 2 === 0) bars += `<text x="${(x + groupW / 2).toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="7" fill="#334155">${esc(d.label)}</text>`;
  });
  const legend = `<rect x="${W - 120}" y="8" width="8" height="8" fill="#ef4444"/><text x="${W - 108}" y="16" font-size="9" fill="#334155">Critical</text>` + `<rect x="${W - 120}" y="22" width="8" height="8" fill="#f59e0b"/><text x="${W - 108}" y="30" font-size="9" fill="#334155">Warning</text>`;
  const axis = `<line x1="${padLeft}" y1="${padTop + chartH}" x2="${W - 10}" y2="${padTop + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axis}${bars}${legend}</svg>`;
}
// ── SVG: severity pie ──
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
function renderSeverityPieSvg(sevDist) {
  const W = 400, H = 180, cx = 130, cy = 85, r = 68;
  const total = sevDist.reduce((a, x)=>a + (x.value || 0), 0);
  let slices = "";
  if (total > 0 && sevDist.length === 1) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${SEV_COLORS[sevDist[0].label] || DEFAULT_COLOR}"/>`;
  } else if (total > 0) {
    let angle = 0;
    for (const s of sevDist){
      const sweep = s.value / total * 360;
      const color = SEV_COLORS[s.label] || DEFAULT_COLOR;
      slices += `<path d="${pieSlicePath(cx, cy, r, angle, angle + sweep)}" fill="${color}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    }
  } else {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${DEFAULT_COLOR}"/>`;
  }
  const legend = sevDist.map((s, i)=>{
    const color = SEV_COLORS[s.label] || DEFAULT_COLOR;
    const pct = total > 0 ? (s.value / total * 100).toFixed(0) : "0";
    const y = 28 + i * 20;
    return `<rect x="275" y="${y - 9}" width="10" height="10" fill="${color}"/>` + `<text x="290" y="${y}" font-size="10" fill="#334155">${esc(s.label)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
}
// ── SVG: horizontal grouped bar (critical vs warning per type) ──
function renderTypeBarSvg(typeStats) {
  const W = 540, padLeft = 120, padRight = 50, padTop = 8;
  const barH = 7, rowH = 20;
  const H = Math.max(60, typeStats.length * rowH * 2 + padTop * 2);
  const maxVal = Math.max(1, ...typeStats.flatMap((d)=>[
      d.critical || 0,
      d.warning || 0
    ]));
  const chartW = W - padLeft - padRight;
  let bars = "";
  typeStats.forEach((d, i)=>{
    const yBase = padTop + i * rowH * 2;
    const wC = (d.critical || 0) / maxVal * chartW;
    const wW = (d.warning || 0) / maxVal * chartW;
    bars += `<text x="${padLeft - 6}" y="${yBase + barH + 2}" text-anchor="end" font-size="8" fill="#334155">${esc(d.type)}</text>`;
    bars += `<rect x="${padLeft}" y="${yBase}"         width="${wC.toFixed(1)}" height="${barH}" fill="#ef4444" rx="1"/>`;
    bars += `<text x="${(padLeft + wC + 3).toFixed(1)}" y="${yBase + barH - 1}" font-size="8" fill="#ef4444" font-weight="600">${d.critical}</text>`;
    bars += `<rect x="${padLeft}" y="${yBase + barH + 3}" width="${wW.toFixed(1)}" height="${barH}" fill="#f59e0b" rx="1"/>`;
    bars += `<text x="${(padLeft + wW + 3).toFixed(1)}" y="${yBase + barH * 2 + 2}" font-size="8" fill="#f59e0b" font-weight="600">${d.warning}</text>`;
  });
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${bars}</svg>`;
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
.chart-wrap{display:flex;justify-content:center;margin-bottom:1rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:8px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin-bottom:1rem}
table.report-table{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
table.report-table.narrow{width:60%;margin:0 auto}
table.report-table th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.report-table td{border:1px solid #334155;padding:4px 4px;font-size:.75rem;text-align:center}
table.report-table td.left{text-align:left;padding-left:8px}
table.report-table td.red{font-weight:700;color:#ef4444}
table.report-table td.amber{font-weight:700;color:#d97706}
table.report-table td.strong{font-weight:700}
table.report-table tr.alt{background:#f0f9ff}
.badge{display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600}
.badge.Critical{background:#fecaca;color:#7f1d1d}
.badge.Warning{background:#fef3c7;color:#92400e}
.badge.Resolved{background:#ccfbf1;color:#0f766e}
.badge.Active{background:#fecaca;color:#c2410c}
.badge.Other{background:#f1f5f9;color:#475569}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.875rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:10rem;margin-left:8px}
`;
function badgeClass(v) {
  return [
    "Critical",
    "Warning",
    "Resolved",
    "Active"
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
  const sevDist = data.severity_distribution || [];
  const typeStats = data.alert_type_stats || [];
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  const ALERT_ROWS_PER_PAGE = 14;
  const ALERT_ROWS_LAST_PAGE = 9;
  const alertChunks = (()=>{
    const total = rows.length;
    if (total <= ALERT_ROWS_LAST_PAGE) return [
      rows
    ];
    const chunks = [];
    let i = 0;
    while(total - i > ALERT_ROWS_LAST_PAGE){
      chunks.push(rows.slice(i, i + ALERT_ROWS_PER_PAGE));
      i += ALERT_ROWS_PER_PAGE;
    }
    chunks.push(rows.slice(i));
    return chunks;
  })();
  const TOTAL_PAGES = 2 + alertChunks.length;
  // ── Page 1 ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const hourlyTableRows = chartData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.label)}</td><td class="red">${esc(r.critical || 0)}</td><td class="amber">${esc(r.warning || 0)}</td><td class="strong">${(r.critical || 0) + (r.warning || 0)}</td></tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Patient &amp; Context</h2>
    <div class="summary-grid">${summaryRows}</div>
    <h2 class="section-title">Alert Timeline (Hourly)</h2>
    <p class="chart-caption">Figure 1: Critical vs Warning alerts over 24 hours</p>
    <div class="chart-wrap">${renderHourlyBarSvg(chartData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Hourly breakdown of alerts</p>
    <table class="report-table"><thead><tr><th>Hour</th><th>Critical</th><th>Warning</th><th>Total</th></tr></thead><tbody>${hourlyTableRows}</tbody></table>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Page 2 ──
  const sevTotal = sevDist.reduce((a, x)=>a + (x.value || 0), 0);
  const sevTableRows = sevDist.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td><span class="badge ${badgeClass(r.label)}">${esc(r.label)}</span></td><td class="strong">${esc(r.value)}</td><td>${sevTotal > 0 ? (r.value / sevTotal * 100).toFixed(1) + "%" : "—"}</td></tr>`).join("");
  const typeTableRows = typeStats.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td class="left">${esc(r.type)}</td><td class="red">${esc(r.critical)}</td><td class="amber">${esc(r.warning)}</td><td class="strong">${esc(r.total)}</td></tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title">Severity Distribution</h2>
    <p class="chart-caption">Figure 2: Proportion of alerts by severity</p>
    <div class="chart-wrap">${renderSeverityPieSvg(sevDist)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Severity counts and percentages</p>
    <div class="chart-wrap"><table class="report-table narrow"><thead><tr><th>Severity</th><th>Count</th><th>% of Total</th></tr></thead><tbody>${sevTableRows}</tbody></table></div>
    <h2 class="section-title">Alerts by Type</h2>
    <p class="chart-caption">Figure 3: Critical vs Warning count per alert type</p>
    <div class="chart-wrap">${renderTypeBarSvg(typeStats)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 3: Alert counts grouped by type</p>
    <table class="report-table"><thead><tr><th>Alert Type</th><th>Critical</th><th>Warning</th><th>Total</th></tr></thead><tbody>${typeTableRows}</tbody></table>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Alert log pages ──
  const logPages = alertChunks.map((chunk, idx)=>{
    const pageNum = 3 + idx;
    const isLast = idx === alertChunks.length - 1;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.time)}</td><td><span class="badge ${badgeClass(r.severity)}">${esc(r.severity)}</span></td><td>${esc(r.trigger)}</td><td>${esc(r.hr)}</td><td>${esc(r.spo2)}</td><td>${esc(r.decision)}</td><td><span class="badge ${badgeClass(r.status)}">${esc(r.status)}</span></td></tr>`).join("");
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
      <h2 class="section-title">Alert Log${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 4: All alerts in the last 24 hours</p>
      <table class="report-table" style="margin-bottom:2rem"><thead><tr><th>Time</th><th>Severity</th><th>Trigger</th><th>HR</th><th>SpO₂</th><th>Decision</th><th>Status</th></tr></thead><tbody>${rowsHtml}</tbody></table>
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
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_emergency_alert_report", {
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
  if (!reportData.summary?.total_alerts || reportData.summary.total_alerts === 0) {
    console.warn(`[${patientId}] No alerts in last 24h — skipping`);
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
      fileName: `emergency-alert-${patientId}.pdf`,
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
  const { data: patientMeta } = await supabase.from("patients").select("assigned_doctor_id, assigned_hospital_id").eq("id", patientId).single();
  const doctorId = patientMeta?.assigned_doctor_id ?? null;
  const hospitalId = patientMeta?.assigned_hospital_id ?? null;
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
    ] : [],
    ...hospitalId ? [
      {
        recipient_role: "hospital",
        recipient_id: hospitalId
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
    message: "An Emergency Alert Report has been generated for you. Tap to view.",
    reference_url: fileUrl,
    is_read: false
  });
  if (doctorId) {
    await supabase.from("doctor_notifications").insert({
      doctor_id: doctorId,
      notification_type: "new_report",
      title: REPORT_CONFIG.title,
      message: `Emergency Alert Report for ${patientName} is ready. Tap to view.`,
      reference_url: fileUrl,
      is_read: false
    });
  }
  if (hospitalId) {
    await supabase.from("hospital_notifications").insert({
      hospital_id: hospitalId,
      notification_type: "new_report",
      title: REPORT_CONFIG.title,
      message: `Emergency Alert Report for ${patientName} is ready. Tap to view.`,
      reference_url: fileUrl,
      is_read: false
    });
  }
  console.log(`[${patientId}] Done ✓ — notified patient${doctorId ? ", doctor" : ""}${hospitalId ? ", hospital" : ""}`);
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
