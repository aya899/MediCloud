import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "care_plan_acknowledgement_report",
  function_name: "report-careplan-ack",
  generated_by: "system",
  title: "Care Plan Acknowledgement Report"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG: simple grouped bar (Acknowledged vs Pending) ──
function renderAckBarSvg(acknowledged, pending) {
  const W = 420, H = 160, padLeft = 50, padBottom = 30, padTop = 10;
  const chartH = H - padBottom - padTop;
  const maxVal = Math.max(1, acknowledged, pending);
  const barW = 60, gap = 90;
  const bars = [
    {
      label: "Acknowledged",
      val: acknowledged,
      color: "#10b981"
    },
    {
      label: "Pending",
      val: pending,
      color: "#f59e0b"
    }
  ].map((b, i)=>{
    const x = padLeft + i * gap;
    const h = b.val / maxVal * chartH;
    const y = padTop + (chartH - h);
    return `<rect x="${x}" y="${y.toFixed(1)}" width="${barW}" height="${h.toFixed(1)}" fill="${b.color}" rx="3"/>` + `<text x="${x + barW / 2}" y="${(y - 4).toFixed(1)}" text-anchor="middle" font-size="11" fill="${b.color}" font-weight="600">${b.val}</text>` + `<text x="${x + barW / 2}" y="${H - 8}" text-anchor="middle" font-size="9" fill="#334155">${b.label}</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    <line x1="${padLeft}" y1="${padTop + chartH}" x2="${padLeft + 2 * gap}" y2="${padTop + chartH}" stroke="#e2e8f0"/>
    ${bars}
  </svg>`;
}
// ── SVG: stacked bar chart by date ──
function renderStackedBarSvg(stackedData) {
  const W = 540, H = 175, padLeft = 40, padBottom = 28, padTop = 10;
  const chartW = W - padLeft - 20, chartH = H - padBottom - padTop;
  const maxVal = Math.max(1, ...stackedData.map((d)=>(d.Acknowledged || 0) + (d.Pending || 0)));
  const barW = Math.min(30, chartW / Math.max(1, stackedData.length) - 6);
  const gap = chartW / Math.max(1, stackedData.length);
  let bars = "";
  stackedData.forEach((d, i)=>{
    const x = padLeft + i * gap + (gap - barW) / 2;
    const hA = (d.Acknowledged || 0) / maxVal * chartH;
    const hP = (d.Pending || 0) / maxVal * chartH;
    const yA = padTop + chartH - hA;
    const yP = padTop + chartH - hA - hP;
    bars += `<rect x="${x.toFixed(1)}" y="${yA.toFixed(1)}" width="${barW}" height="${hA.toFixed(1)}" fill="#10b981"/>`;
    bars += `<rect x="${x.toFixed(1)}" y="${yP.toFixed(1)}" width="${barW}" height="${hP.toFixed(1)}" fill="#f59e0b" rx="2"/>`;
    if (i % Math.ceil(stackedData.length / 8) === 0) {
      const label = (d.date || "").split(" ").slice(0, 2).join(" ");
      bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="7" fill="#334155">${esc(label)}</text>`;
    }
  });
  const legend = `<rect x="${W - 130}" y="8" width="8" height="8" fill="#10b981"/><text x="${W - 118}" y="16" font-size="9" fill="#334155">Acknowledged</text>` + `<rect x="${W - 130}" y="24" width="8" height="8" fill="#f59e0b"/><text x="${W - 118}" y="32" font-size="9" fill="#334155">Pending</text>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    <line x1="${padLeft}" y1="${padTop + chartH}" x2="${W - 20}" y2="${padTop + chartH}" stroke="#e2e8f0"/>
    ${bars}${legend}
  </svg>`;
}
// ── SVG: pie for overall proportion ──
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
function renderAckPieSvg(acknowledged, pending) {
  const W = 360, H = 155, cx = 110, cy = 72, r = 60;
  const total = acknowledged + pending;
  let slices = "";
  if (total === 0) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="#94a3b8"/>`;
  } else if (pending === 0) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="#10b981"/>`;
  } else if (acknowledged === 0) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="#f59e0b"/>`;
  } else {
    const sweepA = acknowledged / total * 360;
    slices = `<path d="${pieSlicePath(cx, cy, r, 0, sweepA)}" fill="#10b981" stroke="white" stroke-width="1"/>` + `<path d="${pieSlicePath(cx, cy, r, sweepA, 360)}" fill="#f59e0b" stroke="white" stroke-width="1"/>`;
  }
  const pctA = total > 0 ? (acknowledged / total * 100).toFixed(0) : "0";
  const pctP = total > 0 ? (pending / total * 100).toFixed(0) : "0";
  const legend = `<rect x="240" y="28" width="10" height="10" fill="#10b981"/><text x="255" y="37" font-size="10" fill="#334155">Acknowledged (${pctA}%)</text>` + `<rect x="240" y="48" width="10" height="10" fill="#f59e0b"/><text x="255" y="57" font-size="10" fill="#334155">Pending (${pctP}%)</text>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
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
.kpi-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:.75rem;margin-bottom:1.25rem}
.kpi-card{border-width:2px;border-style:solid;border-radius:.5rem;padding:.75rem;text-align:center}
.kpi-val{font-size:1.75rem;font-weight:700;margin:0}
.kpi-label{font-size:.75rem;color:#64748b;margin:4px 0 0}
.chart-wrap{display:flex;justify-content:center;margin-bottom:1rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:8px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin-bottom:1rem}
table.report-table{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
table.report-table.narrow{width:66%;margin:0 auto}
table.report-table th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.report-table td{border:1px solid #334155;padding:4px 4px;font-size:.75rem;text-align:center}
table.report-table td.left{text-align:left;padding-left:8px}
table.report-table td.teal{font-weight:700;color:#0d9488}
table.report-table td.amber{font-weight:700;color:#d97706}
table.report-table td.strong{font-weight:700}
table.report-table tr.alt{background:#f0f9ff}
.badge{display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600}
.badge.Acknowledged{background:#ccfbf1;color:#0f766e}
.badge.Pending{background:#fef3c7;color:#92400e}
.badge.Other{background:#f1f5f9;color:#475569}
.warning-banner{background:#fffbeb;border:1px solid #fcd34d;border-radius:.5rem;padding:.75rem;font-size:.75rem;color:#92400e;margin-top:.5rem}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.875rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:10rem;margin-left:8px}
`;
function badgeClass(v) {
  return [
    "Acknowledged",
    "Pending"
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
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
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
  // ── Page 1: Summary + KPIs + Ack bar + Table ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = `
    <div class="kpi-card" style="border-color:#1f4e6e"><p class="kpi-val" style="color:#1f4e6e">${esc(s.total_plans ?? 0)}</p><p class="kpi-label">Total Plans</p></div>
    <div class="kpi-card" style="border-color:#10b981"><p class="kpi-val" style="color:#10b981">${esc(s.total_signed ?? 0)}</p><p class="kpi-label">Acknowledged</p></div>
    <div class="kpi-card" style="border-color:#f59e0b"><p class="kpi-val" style="color:#f59e0b">${esc(s.still_pending ?? 0)}</p><p class="kpi-label">Still Pending</p></div>`;
  const ackData = [
    {
      label: "Acknowledged",
      count: s.total_signed ?? 0
    },
    {
      label: "Pending",
      count: s.still_pending ?? 0
    }
  ];
  const totalPlans = s.total_plans ?? 0;
  const ackTableRows = ackData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td><span class="badge ${badgeClass(r.label)}">${esc(r.label)}</span></td><td class="strong">${esc(r.count)}</td><td>${totalPlans > 0 ? (r.count / totalPlans * 100).toFixed(1) + "%" : "—"}</td></tr>`).join("");
  const warningBanner = (s.still_pending ?? 0) > 0 ? `<div class="warning-banner">⚠ ${esc(s.still_pending)} care plan(s) still pending patient acknowledgement. Please follow up promptly before treatment proceeds.</div>` : "";
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Doctor Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">Acknowledgement Status</h2>
    <p class="chart-caption">Figure 1: Acknowledged vs Pending care plans</p>
    <div class="chart-wrap">${renderAckBarSvg(s.total_signed ?? 0, s.still_pending ?? 0)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Acknowledgement breakdown</p>
    <div class="chart-wrap"><table class="report-table narrow"><thead><tr><th>Status</th><th>Count</th><th>% of Total</th></tr></thead><tbody>${ackTableRows}</tbody></table></div>
    ${warningBanner}
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Page 2: Stacked bar by date + table + Pie + table ──
  const dateMap = {};
  rows.forEach((r)=>{
    const d = (r.plan_created || "").split(" ").slice(0, 3).join(" ");
    if (!d) return;
    if (!dateMap[d]) dateMap[d] = {
      date: d,
      Acknowledged: 0,
      Pending: 0
    };
    dateMap[d][r.status] = (dateMap[d][r.status] || 0) + 1;
  });
  const stackedData = Object.values(dateMap).sort((a, b)=>new Date(a.date).getTime() - new Date(b.date).getTime());
  const stackedTableRows = stackedData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.date)}</td><td class="teal">${esc(r.Acknowledged ?? 0)}</td><td class="amber">${esc(r.Pending ?? 0)}</td><td class="strong">${esc((r.Acknowledged ?? 0) + (r.Pending ?? 0))}</td></tr>`).join("");
  const propTableRows = ackData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td><span class="badge ${badgeClass(r.label)}">${esc(r.label)}</span></td><td class="strong">${esc(r.count)}</td><td>${totalPlans > 0 ? (r.count / totalPlans * 100).toFixed(1) + "%" : "—"}</td></tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title">Plans Created Over Time</h2>
    <p class="chart-caption">Figure 2: Acknowledged vs Pending per creation date</p>
    <div class="chart-wrap">${renderStackedBarSvg(stackedData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Care plan counts by creation date</p>
    <table class="report-table" style="margin-bottom:1rem"><thead><tr><th>Date</th><th>Acknowledged</th><th>Pending</th><th>Total</th></tr></thead><tbody>${stackedTableRows}</tbody></table>
    <h2 class="section-title">Overall Proportion</h2>
    <p class="chart-caption">Figure 3: Acknowledged vs Pending share</p>
    <div class="chart-wrap">${renderAckPieSvg(s.total_signed ?? 0, s.still_pending ?? 0)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 3: Overall acknowledged vs pending proportion</p>
    <div class="chart-wrap"><table class="report-table narrow"><thead><tr><th>Status</th><th>Count</th><th>% of Total</th></tr></thead><tbody>${propTableRows}</tbody></table></div>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Log pages ──
  const logPages = logChunks.map((chunk, idx)=>{
    const pageNum = 3 + idx;
    const isLast = idx === logChunks.length - 1;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td class="left">${esc(r.patient)}</td><td>${esc(r.plan_created)}</td><td>${esc(r.acknowledged_at)}</td><td><span class="badge ${badgeClass(r.status)}">${esc(r.status)}</span></td></tr>`).join("");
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
      <h2 class="section-title">Care Plan Log${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 4: All care plan acknowledgement statuses</p>
      <table class="report-table" style="margin-bottom:2rem"><thead><tr><th>Patient</th><th>Plan Created</th><th>Acknowledged At</th><th>Status</th></tr></thead><tbody>${rowsHtml}</tbody></table>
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
// ── Process a single doctor ──
async function processDoctor(supabase, doctorId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_care_plan_ack_daily", {
    p_doctor_id: doctorId
  });
  if (rpcErr) {
    console.error(`[${doctorId}] RPC error:`, rpcErr.message);
    throw new Error(`RPC error: ${rpcErr.message}`);
  }
  if (!reportData) {
    console.warn(`[${doctorId}] No data`);
    return;
  }
  if (!reportData.summary?.total_signed || reportData.summary.total_signed === 0) {
    console.warn(`[${doctorId}] No acknowledgements in last 24h — skipping`);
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
  console.log(`[${doctorId}] HTML built (pure static), calling Api2Pdf...`);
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
      fileName: `careplan-ack-${doctorId}.pdf`,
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
    console.error(`[${doctorId}] Api2Pdf error ${api2pdfRes.status}:`, errText);
    throw new Error(`Api2Pdf ${api2pdfRes.status}: ${errText}`);
  }
  const api2pdfJson = await api2pdfRes.json();
  const pdfUrl = api2pdfJson.FileUrl ?? api2pdfJson.pdf;
  if (!pdfUrl) throw new Error("Api2Pdf returned no file URL");
  const pdfDownload = await fetch(pdfUrl);
  if (!pdfDownload.ok) throw new Error(`Failed to download PDF: ${pdfDownload.status}`);
  const pdfBinary = await pdfDownload.arrayBuffer();
  const filePath = `${REPORT_CONFIG.report_type}/${doctorId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error(`Storage upload failed: ${storageErr.message}`);
  const fileUrl = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/system-reports/${filePath}`;
  const title = `${REPORT_CONFIG.title} — ${new Date().toLocaleDateString("en-GB")}`;
  const { error: reportErr } = await supabase.from("system_reports").insert({
    generated_by: REPORT_CONFIG.generated_by,
    recipient_role: "doctor",
    recipient_id: doctorId,
    report_type: REPORT_CONFIG.report_type,
    title,
    file_url: fileUrl,
    is_read: false
  });
  if (reportErr) console.error(`[${doctorId}] system_reports insert failed:`, reportErr.message);
  await supabase.from("doctor_notifications").insert({
    doctor_id: doctorId,
    notification_type: "new_report",
    title: REPORT_CONFIG.title,
    message: `Your Care Plan Acknowledgement Report for ${new Date().toLocaleDateString("en-GB")} is ready.`,
    reference_url: fileUrl,
    is_read: false
  });
  console.log(`[${doctorId}] Done ✓`);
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
    const { doctor_id } = await req.json().catch(()=>({}));
    if (doctor_id) {
      await processDoctor(supabase, doctor_id);
      return new Response(JSON.stringify({
        ok: true,
        doctor_id
      }), {
        status: 200
      });
    }
    const { data: doctors, error: dErr } = await supabase.from("doctors").select("doctor_id").eq("status", "active");
    if (dErr) throw new Error("Failed to fetch doctors: " + dErr.message);
    const list = doctors ?? [];
    console.log(`Dispatching ${list.length} doctors...`);
    const work = Promise.allSettled(list.map((d)=>processDoctor(supabase, d.doctor_id))).then((results)=>{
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
