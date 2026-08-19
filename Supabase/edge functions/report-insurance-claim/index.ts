import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "insurance_claim_status_report",
  function_name: "report-insurance-claim",
  generated_by: "system",
  title: "Insurance Claim Status Report"
};
const STATUS_COLORS = {
  Approved: "#10b981",
  Pending: "#f59e0b",
  Rejected: "#ef4444"
};
const DEFAULT_COLOR = "#94a3b8";
// ── Escape any dynamic text before inserting into HTML (we're no longer using React, so nothing auto-escapes for us) ──
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
function fmtMoney(v) {
  const n = parseFloat(String(v));
  return Number.isFinite(n) ? n.toFixed(2) : "0.00";
}
// ── SVG helpers ──
function polarToCartesian(cx, cy, r, angleDeg) {
  const rad = (angleDeg - 90) * Math.PI / 180;
  return {
    x: cx + r * Math.cos(rad),
    y: cy + r * Math.sin(rad)
  };
}
function pieSlicePath(cx, cy, r, startAngle, endAngle) {
  const start = polarToCartesian(cx, cy, r, endAngle);
  const end = polarToCartesian(cx, cy, r, startAngle);
  const largeArcFlag = endAngle - startAngle <= 180 ? "0" : "1";
  return `M ${cx} ${cy} L ${start.x.toFixed(2)} ${start.y.toFixed(2)} A ${r} ${r} 0 ${largeArcFlag} 0 ${end.x.toFixed(2)} ${end.y.toFixed(2)} Z`;
}
// Renders the status-distribution pie chart (or a single full circle when there's only one category,
// which sidesteps the degenerate-100%-slice edge case entirely instead of trying to special-case it).
function renderPieChartSvg(chartData) {
  const W = 380, H = 220, cx = 130, cy = 105, r = 70;
  const total = chartData.reduce((a, x)=>a + (x.value || 0), 0);
  let slicesSvg = "";
  if (total > 0 && chartData.length === 1) {
    const color = STATUS_COLORS[chartData[0].label] || DEFAULT_COLOR;
    slicesSvg = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${color}"/>`;
  } else if (total > 0) {
    let angle = 0;
    for (const slice of chartData){
      const sweep = slice.value / total * 360;
      const color = STATUS_COLORS[slice.label] || DEFAULT_COLOR;
      slicesSvg += `<path d="${pieSlicePath(cx, cy, r, angle, angle + sweep)}" fill="${color}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    }
  } else {
    slicesSvg = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${DEFAULT_COLOR}"/><text x="${cx}" y="${cy}" text-anchor="middle" font-size="11" fill="white">No data</text>`;
  }
  const legendItems = chartData.map((s, i)=>{
    const color = STATUS_COLORS[s.label] || DEFAULT_COLOR;
    const pct = total > 0 ? (s.value / total * 100).toFixed(0) : "0";
    const y = 30 + i * 18;
    return `<rect x="260" y="${y - 9}" width="10" height="10" fill="${color}"/>` + `<text x="276" y="${y}" font-size="10" fill="#334155">${esc(s.label)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slicesSvg}${legendItems}</svg>`;
}
// Vertical bar chart (cost by status)
function renderCostByStatusSvg(costData) {
  const W = 480, H = 160, padLeft = 40, padBottom = 24, padTop = 10;
  const chartW = W - padLeft - 20, chartH = H - padBottom - padTop;
  const maxVal = Math.max(1, ...costData.map((d)=>d.total));
  const barW = costData.length > 0 ? Math.min(60, chartW / costData.length - 16) : 0;
  const gap = costData.length > 0 ? chartW / costData.length : 0;
  let bars = "";
  costData.forEach((d, i)=>{
    const h = d.total / maxVal * chartH;
    const x = padLeft + i * gap + (gap - barW) / 2;
    const y = padTop + (chartH - h);
    const color = STATUS_COLORS[d.status] || DEFAULT_COLOR;
    bars += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${barW.toFixed(1)}" height="${h.toFixed(1)}" fill="${color}" rx="2"/>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${(y - 4).toFixed(1)}" text-anchor="middle" font-size="9" fill="#1f4e6e" font-weight="600">${fmtMoney(d.total)}</text>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="9" fill="#334155">${esc(d.status)}</text>`;
  });
  const axisLine = `<line x1="${padLeft}" y1="${padTop + chartH}" x2="${W - 20}" y2="${padTop + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axisLine}${bars}</svg>`;
}
// Horizontal bar chart (cost by procedure), sorted descending by the caller
function renderCostByProcedureSvg(procData) {
  const W = 540, H = Math.max(60, procData.length * 24 + 16), padLeft = 130, padRight = 60;
  const chartW = W - padLeft - padRight;
  const maxVal = Math.max(1, ...procData.map((d)=>d.cost));
  const barH = 14;
  let bars = "";
  procData.forEach((d, i)=>{
    const y = 8 + i * 24;
    const w = d.cost / maxVal * chartW;
    bars += `<text x="${padLeft - 6}" y="${y + barH - 3}" text-anchor="end" font-size="9" fill="#334155">${esc(d.proc)}</text>`;
    bars += `<rect x="${padLeft}" y="${y}" width="${w.toFixed(1)}" height="${barH}" fill="#1f4e6e" rx="2"/>`;
    bars += `<text x="${(padLeft + w + 4).toFixed(1)}" y="${y + barH - 3}" font-size="9" fill="#1f4e6e" font-weight="600">${fmtMoney(d.cost)}</text>`;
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
.kpi-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:.75rem;margin-bottom:1.25rem}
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
table.report-table td.strong{font-weight:700}
table.report-table td.blue{font-weight:700;color:#1f4e6e}
table.report-table tr.alt{background:#f0f9ff}
.badge{display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600}
.badge.Approved{background:#ccfbf1;color:#0f766e}
.badge.Pending{background:#fef3c7;color:#92400e}
.badge.Rejected{background:#fecaca;color:#7f1d1d}
.badge.Other{background:#f1f5f9;color:#475569}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.875rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:10rem;margin-left:8px}
`;
function badgeClass(status) {
  return [
    "Approved",
    "Pending",
    "Rejected"
  ].includes(status) ? status : "Other";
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
  const LOG_ROWS_PER_PAGE = 12;
  const LOG_ROWS_LAST_PAGE = 7;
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
  // ── Page 1 ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = [
    {
      label: "Total",
      val: s.total_claims ?? 0,
      color: "#1f4e6e"
    },
    {
      label: "Approved",
      val: s.approved ?? 0,
      color: "#10b981"
    },
    {
      label: "Pending",
      val: s.pending ?? 0,
      color: "#f59e0b"
    },
    {
      label: "Rejected",
      val: s.rejected ?? 0,
      color: "#ef4444"
    }
  ].map((x)=>`<div class="kpi-card" style="border-color:${x.color}"><p class="kpi-val" style="color:${x.color}">${esc(x.val)}</p><p class="kpi-label">${x.label}</p></div>`).join("");
  const statusTotal = chartData.reduce((a, x)=>a + (x.value || 0), 0);
  const statusTableRows = chartData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td><span class="badge ${badgeClass(r.label)}">${esc(r.label)}</span></td><td class="strong">${esc(r.value)}</td><td>${statusTotal > 0 ? (r.value / statusTotal * 100).toFixed(1) + "%" : "—"}</td></tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Patient &amp; Insurance Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">Claim Status Distribution</h2>
    <p class="chart-caption">Figure 1: Claims by approval status</p>
    <div class="chart-wrap">${renderPieChartSvg(chartData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Claim counts and percentages by status</p>
    <div class="chart-wrap"><table class="report-table narrow"><thead><tr><th>Status</th><th>Count</th><th>% of Total</th></tr></thead><tbody>${statusTableRows}</tbody></table></div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Page 2 ──
  const costByStatus = {};
  rows.forEach((r)=>{
    if (!costByStatus[r.status]) costByStatus[r.status] = {
      status: r.status,
      total: 0,
      count: 0
    };
    costByStatus[r.status].total += parseFloat(r.cost) || 0;
    costByStatus[r.status].count += 1;
  });
  const costData = Object.values(costByStatus);
  const procMap = {};
  rows.forEach((r)=>{
    procMap[r.procedure] = (procMap[r.procedure] || 0) + (parseFloat(r.cost) || 0);
  });
  const procData = Object.entries(procMap).map(([proc, cost])=>({
      proc,
      cost: parseFloat(cost.toFixed(2))
    })).sort((a, b)=>b.cost - a.cost);
  const costTableRows = costData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td><span class="badge ${badgeClass(r.status)}">${esc(r.status)}</span></td><td class="strong">${esc(r.count)}</td><td class="blue">${fmtMoney(r.total)}</td></tr>`).join("");
  const procTableRows = procData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td class="left">${esc(r.proc)}</td><td class="blue">${fmtMoney(r.cost)}</td></tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title">Cost by Claim Status</h2>
    <p class="chart-caption">Figure 2: Total estimated cost per approval status</p>
    <div class="chart-wrap">${renderCostByStatusSvg(costData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Total cost and claim count per status</p>
    <table class="report-table" style="margin-bottom:1.5rem"><thead><tr><th>Status</th><th>Claims</th><th>Total Cost (EGP)</th></tr></thead><tbody>${costTableRows}</tbody></table>
    <h2 class="section-title">Cost by Procedure</h2>
    <p class="chart-caption">Figure 3: Estimated cost per procedure type</p>
    <div class="chart-wrap">${renderCostByProcedureSvg(procData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 3: Total cost per procedure</p>
    <table class="report-table"><thead><tr><th>Procedure</th><th>Total Cost (EGP)</th></tr></thead><tbody>${procTableRows}</tbody></table>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Claims log pages ──
  const logPages = logChunks.map((chunk, idx)=>{
    const pageNum = 3 + idx;
    const isLast = idx === logChunks.length - 1;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.time)}</td><td>${esc(r.claim_no)}</td><td class="left">${esc(r.procedure)}</td><td class="blue">${fmtMoney(r.cost)}</td><td><span class="badge ${badgeClass(r.status)}">${esc(r.status)}</span></td><td class="left">${esc(r.reason_code)}</td></tr>`).join("");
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
      <h2 class="section-title">Claims Log${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 4: All insurance claims</p>
      <table class="report-table" style="margin-bottom:2rem"><thead><tr><th>Submitted</th><th>Claim No</th><th>Procedure</th><th>Cost (EGP)</th><th>Status</th><th>Reason</th></tr></thead><tbody>${rowsHtml}</tbody></table>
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
// ── Small helper: fetch with retry/backoff for transient errors (429, 5xx) ──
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
// ── Run async tasks with a concurrency cap instead of firing them all at once ──
async function mapWithConcurrency(items, limit, fn) {
  const results = new Array(items.length);
  let nextIndex = 0;
  async function worker() {
    while(true){
      const i = nextIndex++;
      if (i >= items.length) return;
      try {
        const value = await fn(items[i]);
        results[i] = {
          status: "fulfilled",
          value
        };
      } catch (err) {
        results[i] = {
          status: "rejected",
          reason: err
        };
      }
    }
  }
  const workers = Array.from({
    length: Math.min(limit, items.length)
  }, ()=>worker());
  await Promise.all(workers);
  return results;
}
// ── Process a single patient ──
async function processPatient(supabase, patientId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_insurance_claim_status", {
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
  if (!reportData.summary?.total_claims || reportData.summary.total_claims === 0) {
    console.warn(`[${patientId}] No claims found — skipping`);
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
  console.log(`[${patientId}] HTML built (pure static, no client JS), calling Api2Pdf...`);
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
      fileName: `insurance-claim-${patientId}.pdf`,
      options: {
        printBackground: true,
        marginTop: "0in",
        marginBottom: "0in",
        marginLeft: "0in",
        marginRight: "0in",
        // No CDN scripts / no client JS to wait on anymore — just a short delay to let the 3 logo
        // images finish loading. Much shorter than before since there's no React/Babel/Recharts to render.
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
  if (!pdfUrl) {
    console.error(`[${patientId}] Api2Pdf returned no file URL:`, JSON.stringify(api2pdfJson));
    throw new Error("Api2Pdf returned no file URL");
  }
  const pdfDownload = await fetch(pdfUrl);
  if (!pdfDownload.ok) throw new Error(`Failed to download PDF from Api2Pdf: ${pdfDownload.status}`);
  const pdfBinary = await pdfDownload.arrayBuffer();
  const filePath = `${REPORT_CONFIG.report_type}/${patientId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) {
    console.error(`[${patientId}] Storage upload failed:`, storageErr.message);
    throw new Error(`Storage upload failed: ${storageErr.message}`);
  }
  const fileUrl = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/system-reports/${filePath}`;
  const title = `${REPORT_CONFIG.title} — ${new Date().toLocaleDateString("en-GB")}`;
  const patientName = reportData.summary.patient_name ?? "Unknown Patient";
  const hospitalId = reportData.summary.hospital_id ?? null;
  await supabase.from("system_reports").insert([
    {
      generated_by: "system",
      recipient_role: "patient",
      recipient_id: patientId,
      report_type: REPORT_CONFIG.report_type,
      title,
      file_url: fileUrl,
      is_read: false
    },
    ...hospitalId ? [
      {
        generated_by: "system",
        recipient_role: "hospital",
        recipient_id: hospitalId,
        report_type: REPORT_CONFIG.report_type,
        title,
        file_url: fileUrl,
        is_read: false
      }
    ] : []
  ]);
  await supabase.from("patient_notifications").insert({
    patient_id: patientId,
    notification_type: "new_report",
    title: REPORT_CONFIG.title,
    message: "Your Insurance Claim Status Report is ready. Tap to view.",
    is_read: false
  });
  if (hospitalId) {
    await supabase.from("hospital_notifications").insert({
      hospital_id: hospitalId,
      notification_type: "new_report",
      title: REPORT_CONFIG.title,
      message: `Insurance Claim Status Report for ${patientName} is ready.`,
      is_read: false
    });
  }
  console.log(`[${patientId}] Done ✓ — notified patient${hospitalId ? ", hospital" : ""}`);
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
    console.log(`Dispatching ${list.length} patients (max 2 concurrent)...`);
    const API2PDF_CONCURRENCY = 2;
    const work = mapWithConcurrency(list, API2PDF_CONCURRENCY, (p)=>processPatient(supabase, p.id)).then((results)=>{
      const failed = list.map((p, i)=>({
          id: p.id,
          result: results[i]
        })).filter((x)=>x.result.status === "rejected");
      console.log(`Batch complete — success: ${results.filter((r)=>r.status === "fulfilled").length}, failed: ${failed.length}`);
      if (failed.length) {
        console.error("Failed patient IDs:", failed.map((f)=>f.id).join(", "));
      }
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
      status: 500,
      headers: {
        "Content-Type": "application/json"
      }
    });
  }
});
