import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "daily_vitals_summary",
  function_name: "report-daily-vitals",
  generated_by: "system",
  recipient_role: "patient",
  title: "Daily Vitals Summary"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG: dual area chart (heart rate + SpO2) ──
function renderAreaChartSvg(chart) {
  const W = 560, H = 170, padLeft = 38, padBottom = 22, padTop = 10;
  const chartW = W - padLeft - 10, chartH = H - padBottom - padTop;
  if (chart.length === 0) return `<svg width="${W}" height="${H}" xmlns="http://www.w3.org/2000/svg"><text x="${W / 2}" y="${H / 2}" text-anchor="middle" font-size="11" fill="#94a3b8">No data</text></svg>`;
  const hrVals = chart.map((d)=>d.heart_rate ?? 0);
  const spo2Vals = chart.map((d)=>d.spo2 ?? 0);
  const minHR = Math.max(0, Math.min(...hrVals) - 10);
  const maxHR = Math.max(...hrVals) + 10;
  const minSpo2 = Math.max(0, Math.min(...spo2Vals) - 5);
  const maxSpo2 = Math.max(...spo2Vals) + 5;
  const xScale = (i)=>padLeft + i / Math.max(1, chart.length - 1) * chartW;
  const yScaleHR = (v)=>padTop + chartH - (v - minHR) / (maxHR - minHR || 1) * chartH;
  const yScaleSpo2 = (v)=>padTop + chartH - (v - minSpo2) / (maxSpo2 - minSpo2 || 1) * chartH;
  const hrPoints = chart.map((d, i)=>`${xScale(i).toFixed(1)},${yScaleHR(d.heart_rate ?? 0).toFixed(1)}`).join(" ");
  const spo2Points = chart.map((d, i)=>`${xScale(i).toFixed(1)},${yScaleSpo2(d.spo2 ?? 0).toFixed(1)}`).join(" ");
  const baseline = `${padLeft},${padTop + chartH} ${xScale(chart.length - 1).toFixed(1)},${padTop + chartH}`;
  const xLabels = chart.map((d, i)=>{
    if (i % Math.ceil(chart.length / 8) !== 0) return "";
    return `<text x="${xScale(i).toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="7" fill="#334155">${esc(d.label)}</text>`;
  }).join("");
  const legend = `<rect x="${W - 170}" y="8"  width="8" height="8" fill="#1f4e6e" opacity=".7"/><text x="${W - 158}" y="16" font-size="9" fill="#334155">Heart Rate (bpm)</text>` + `<rect x="${W - 170}" y="24" width="8" height="8" fill="#10b981" opacity=".7"/><text x="${W - 158}" y="32" font-size="9" fill="#334155">SpO₂ (%)</text>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    <defs>
      <linearGradient id="gHR"   x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#1f4e6e" stop-opacity=".3"/><stop offset="100%" stop-color="#1f4e6e" stop-opacity="0"/></linearGradient>
      <linearGradient id="gSpo2" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#10b981" stop-opacity=".3"/><stop offset="100%" stop-color="#10b981" stop-opacity="0"/></linearGradient>
    </defs>
    <polygon points="${hrPoints} ${baseline}" fill="url(#gHR)"/>
    <polyline points="${hrPoints}" fill="none" stroke="#1f4e6e" stroke-width="2"/>
    <polygon points="${spo2Points} ${baseline}" fill="url(#gSpo2)"/>
    <polyline points="${spo2Points}" fill="none" stroke="#10b981" stroke-width="2"/>
    <line x1="${padLeft}" y1="${padTop + chartH}" x2="${W - 10}" y2="${padTop + chartH}" stroke="#e2e8f0"/>
    ${xLabels}${legend}
  </svg>`;
}
// ── SVG: grouped status bar ──
function renderStatusBarSvg(normal, warning, critical) {
  const W = 400, H = 145, padLeft = 50, padBottom = 30, padTop = 10;
  const chartH = H - padBottom - padTop;
  const maxVal = Math.max(1, normal, warning, critical);
  const barW = 60, gap = 90;
  const bars = [
    {
      label: "Normal",
      val: normal,
      color: "#10b981"
    },
    {
      label: "Warning",
      val: warning,
      color: "#f59e0b"
    },
    {
      label: "Critical",
      val: critical,
      color: "#ef4444"
    }
  ].map((b, i)=>{
    const x = padLeft + i * gap;
    const h = b.val / maxVal * chartH;
    const y = padTop + (chartH - h);
    return `<rect x="${x}" y="${y.toFixed(1)}" width="${barW}" height="${h.toFixed(1)}" fill="${b.color}" rx="3"/>` + `<text x="${x + barW / 2}" y="${(y - 4).toFixed(1)}" text-anchor="middle" font-size="10" fill="${b.color}" font-weight="600">${b.val}</text>` + `<text x="${x + barW / 2}" y="${H - 8}" text-anchor="middle" font-size="9" fill="#334155">${b.label}</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    <line x1="${padLeft}" y1="${padTop + chartH}" x2="${padLeft + 3 * gap}" y2="${padTop + chartH}" stroke="#e2e8f0"/>
    ${bars}
  </svg>`;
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
table.report-table th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.report-table td{border:1px solid #334155;padding:4px 4px;font-size:.75rem;text-align:center}
table.report-table td.strong{font-weight:700}
table.report-table tr.alt{background:#f0f9ff}
.badge{display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600}
.badge.Normal{background:#ccfbf1;color:#0f766e}
.badge.Warning{background:#fef3c7;color:#92400e}
.badge.Critical{background:#fecaca;color:#7f1d1d}
.badge.Other{background:#f1f5f9;color:#475569}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.875rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:10rem;margin-left:8px}
`;
function badgeClass(v) {
  return [
    "Normal",
    "Warning",
    "Critical"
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
  const chart = data.chart_data || [];
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  // ─────────────────────────────────────────────────────────────
  // PAGINATION PLAN
  //
  // Page 1:  Summary + Area Chart (Figure 1) ONLY. No table — the chart
  //          table moves to its own paginated section so it can never
  //          collide with the footer.
  //
  // Chart-table pages (Table 1): chart rows chunked just like the
  //          readings log. If chart rows fit in one page, this becomes
  //          a single page combined with the status chart (page after).
  //
  // Status page: status distribution chart (Figure 2) + status table
  //          (Table 2) + first chunk of readings log (Table 3).
  //
  // Continuation pages: remaining readings log rows, Comments +
  //          Signature always on the very last page.
  // ─────────────────────────────────────────────────────────────
  const CHART_ROWS_PER_PAGE = 22; // chart-table-only pages (no other content competing for space)
  const chartChunks = (()=>{
    const total = chart.length;
    if (total === 0) return [
      []
    ];
    const chunks = [];
    let i = 0;
    while(i < total){
      chunks.push(chart.slice(i, i + CHART_ROWS_PER_PAGE));
      i += CHART_ROWS_PER_PAGE;
    }
    return chunks;
  })();
  const READINGS_PER_PAGE_2 = 12; // shares space with status chart/table
  const READINGS_PER_PAGE_N = 16; // continuation pages
  const READINGS_LAST_PAGE = 10; // leaves room for Comments/Signature
  const readingChunks = (()=>{
    const total = rows.length;
    if (total === 0) return [
      []
    ];
    const chunks = [];
    const firstChunkSize = Math.min(READINGS_PER_PAGE_2, total);
    chunks.push(rows.slice(0, firstChunkSize));
    let i = firstChunkSize;
    while(i < total){
      const remaining = total - i;
      if (remaining <= READINGS_LAST_PAGE) {
        chunks.push(rows.slice(i));
        break;
      }
      chunks.push(rows.slice(i, i + READINGS_PER_PAGE_N));
      i += READINGS_PER_PAGE_N;
    }
    return chunks;
  })();
  // total pages = 1 (chart) + chartChunks.length (table 1 pages) + 1 (status + first reading chunk) + (readingChunks.length - 1)
  const TOTAL_PAGES = 1 + chartChunks.length + 1 + (readingChunks.length - 1);
  // ── Page 1: Summary + Area Chart only ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Patient Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <h2 class="section-title">24-Hour Vitals Trend</h2>
    <p class="chart-caption">Figure 1: Heart Rate &amp; SpO₂ over the last 24 hours</p>
    <div class="chart-wrap">${renderAreaChartSvg(chart)}</div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Table 1 pages: chart readings, paginated cleanly, own page(s) ──
  const chartTablePages = chartChunks.map((chunk, idx)=>{
    const pageNum = 2 + idx;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.label)}</td><td>${esc(r.heart_rate ?? "—")}</td><td>${esc(r.spo2 ?? "—")}</td></tr>`).join("");
    return `<div class="page-box">
      ${renderHeader()}
      <h2 class="section-title" style="margin-top:0">Heart Rate &amp; SpO₂ Readings${idx > 0 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 1: Heart Rate &amp; SpO₂ readings from chart</p>
      <table class="report-table"><thead><tr><th>Time</th><th>Heart Rate (bpm)</th><th>SpO₂ (%)</th></tr></thead><tbody>${rowsHtml}</tbody></table>
      ${renderFooter(pageNum, TOTAL_PAGES, reportTitle)}
    </div>`;
  }).join("");
  // ── Status page: status distribution + first chunk of readings log ──
  const statusPageNum = 2 + chartChunks.length;
  const statusTableRows = [
    {
      status: "Normal",
      count: s.normal_count ?? 0,
      style: "color:#0f766e;font-weight:600"
    },
    {
      status: "Warning",
      count: s.warning_count ?? 0,
      style: "color:#d97706;font-weight:600"
    },
    {
      status: "Critical",
      count: s.critical_count ?? 0,
      style: "color:#dc2626;font-weight:600"
    }
  ].map((r, i)=>{
    const pct = (s.total_readings ?? 0) > 0 ? (r.count / s.total_readings * 100).toFixed(1) + "%" : "0%";
    return `<tr class="${i % 2 === 1 ? "alt" : ""}"><td style="${r.style}">${esc(r.status)}</td><td>${esc(r.count)}</td><td>${pct}</td></tr>`;
  }).join("") + `<tr style="background:#f1f5f9"><td style="font-weight:700">Total</td><td style="font-weight:700">${esc(s.total_readings ?? 0)}</td><td style="font-weight:700">100%</td></tr>`;
  const firstChunk = readingChunks[0] ?? [];
  const isOnlyChunk = readingChunks.length === 1;
  const firstChunkRows = firstChunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.time)}</td><td>${esc(r.heart_rate)}</td><td>${esc(r.spo2)}</td><td><span class="badge ${badgeClass(r.status)}">${esc(r.status)}</span></td></tr>`).join("");
  const commentsOnStatusPage = isOnlyChunk ? `<div style="margin-top:auto;padding-bottom:5rem">
    <h2 class="section-title">Comments</h2>
    <div class="comments-box"></div>
    <div class="sign-row">
      <div class="sign-label">Signature:<span class="sign-line"></span></div>
      <div class="sign-label">Generated: <span style="font-weight:700;color:#9ca3af;margin-left:8px;text-transform:uppercase">${esc(data.metadata?.generated_at)} ${esc(data.metadata?.generated_time)}</span></div>
    </div>
  </div>` : "";
  const statusPage = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title" style="margin-top:0">Status Distribution</h2>
    <p class="chart-caption">Figure 2: Reading status breakdown</p>
    <div class="chart-wrap">${renderStatusBarSvg(s.normal_count ?? 0, s.warning_count ?? 0, s.critical_count ?? 0)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Status distribution breakdown</p>
    <table class="report-table" style="margin-bottom:1rem"><thead><tr><th>Status</th><th>Count</th><th>Percentage</th></tr></thead><tbody>${statusTableRows}</tbody></table>
    <h2 class="section-title">Readings Log</h2>
    <p class="chart-caption">Table 3: Vitals readings (most recent first)</p>
    <table class="report-table" style="margin-bottom:1rem"><thead><tr><th>Time</th><th>Heart Rate (bpm)</th><th>SpO₂ (%)</th><th>Status</th></tr></thead><tbody>${firstChunkRows}</tbody></table>
    ${commentsOnStatusPage}
    ${renderFooter(statusPageNum, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Continuation pages: remaining readings log chunks ──
  const extraPages = readingChunks.slice(1).map((chunk, idx)=>{
    const pageNum = statusPageNum + 1 + idx;
    const isLast = idx === readingChunks.length - 2;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.time)}</td><td>${esc(r.heart_rate)}</td><td>${esc(r.spo2)}</td><td><span class="badge ${badgeClass(r.status)}">${esc(r.status)}</span></td></tr>`).join("");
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
      <h2 class="section-title" style="margin-top:0">Readings Log (continued)</h2>
      <p class="chart-caption">Table 3: Vitals readings (continued)</p>
      <table class="report-table" style="margin-bottom:1rem"><thead><tr><th>Time</th><th>Heart Rate (bpm)</th><th>SpO₂ (%)</th><th>Status</th></tr></thead><tbody>${rowsHtml}</tbody></table>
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
${chartTablePages}
${statusPage}
${extraPages}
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
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_daily_vitals_summary", {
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
  if (!reportData.summary?.total_readings || reportData.summary.total_readings === 0) {
    console.warn(`[${patientId}] No vitals readings in last 24h — skipping`);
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
      fileName: `daily-vitals-${patientId}.pdf`,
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
    title: REPORT_CONFIG.title,
    message: "Your Daily Vitals Summary is ready. Tap to view.",
    reference_url: fileUrl,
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
