import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
// ── HTML escape helper ──
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── Vitals status colours ──
const STATUS_COLORS = {
  Normal: "#10b981",
  Warning: "#f59e0b",
  Critical: "#ef4444"
};
const DEFAULT_COLOR = "#94a3b8";
function statusColor(s) {
  return STATUS_COLORS[s] ?? DEFAULT_COLOR;
}
// ── SVG CHART HELPERS ──
function renderHRLineSvg(chartData) {
  if (!chartData || chartData.length === 0) {
    return `<svg width="480" height="120" xmlns="http://www.w3.org/2000/svg">
      <text x="240" y="60" text-anchor="middle" font-size="12" fill="#94a3b8">No data for last 24 hours</text>
    </svg>`;
  }
  const W = 480, H = 130, padL = 36, padR = 16, padT = 14, padB = 28;
  const chartW = W - padL - padR;
  const chartH = H - padT - padB;
  const hrs = chartData.map((d)=>d.heart_rate || 0);
  const maxV = Math.max(120, ...hrs);
  const minV = Math.min(50, ...hrs);
  const range = maxV - minV || 1;
  const n = chartData.length;
  const stepX = n > 1 ? chartW / (n - 1) : 0;
  const pts = chartData.map((d, i)=>{
    const x = padL + i * stepX;
    const y = padT + chartH - (d.heart_rate - minV) / range * chartH;
    return `${x.toFixed(1)},${y.toFixed(1)}`;
  });
  const areaPath = `M ${padL.toFixed(1)},${(padT + chartH).toFixed(1)} ` + pts.join(" L ") + ` L ${(padL + (n - 1) * stepX).toFixed(1)},${(padT + chartH).toFixed(1)} Z`;
  let xLabels = "";
  chartData.forEach((d, i)=>{
    if (i % Math.max(1, Math.floor(n / 6)) === 0 || i === n - 1) {
      const x = padL + i * stepX;
      xLabels += `<text x="${x.toFixed(1)}" y="${H - 4}" text-anchor="middle" font-size="8" fill="#64748b">${esc(d.label)}</text>`;
    }
  });
  const yTicks = [
    minV,
    Math.round((minV + maxV) / 2),
    maxV
  ].map((v)=>{
    const y = padT + chartH - (v - minV) / range * chartH;
    return `<text x="${padL - 4}" y="${y.toFixed(1)}" text-anchor="end" font-size="8" fill="#64748b" dominant-baseline="middle">${v}</text>
            <line x1="${padL}" y1="${y.toFixed(1)}" x2="${W - padR}" y2="${y.toFixed(1)}" stroke="#f1f5f9" stroke-width="1"/>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    ${yTicks}
    <path d="${areaPath}" fill="#fecaca" fill-opacity="0.3"/>
    <polyline points="${pts.join(" ")}" fill="none" stroke="#ef4444" stroke-width="2"/>
    ${pts.map((p)=>{
    const [x, y] = p.split(",");
    return `<circle cx="${x}" cy="${y}" r="2.5" fill="#ef4444"/>`;
  }).join("")}
    ${xLabels}
    <line x1="${padL}" y1="${padT}" x2="${padL}" y2="${padT + chartH}" stroke="#e2e8f0"/>
    <line x1="${padL}" y1="${padT + chartH}" x2="${W - padR}" y2="${padT + chartH}" stroke="#e2e8f0"/>
  </svg>`;
}
function renderSpO2LineSvg(chartData) {
  if (!chartData || chartData.length === 0) {
    return `<svg width="480" height="120" xmlns="http://www.w3.org/2000/svg">
      <text x="240" y="60" text-anchor="middle" font-size="12" fill="#94a3b8">No data</text>
    </svg>`;
  }
  const W = 480, H = 130, padL = 36, padR = 16, padT = 14, padB = 28;
  const chartW = W - padL - padR;
  const chartH = H - padT - padB;
  const vals = chartData.map((d)=>d.spo2 || 0);
  const maxV = Math.max(100, ...vals);
  const minV = Math.min(90, ...vals);
  const range = maxV - minV || 1;
  const n = chartData.length;
  const stepX = n > 1 ? chartW / (n - 1) : 0;
  const pts = chartData.map((d, i)=>{
    const x = padL + i * stepX;
    const y = padT + chartH - (d.spo2 - minV) / range * chartH;
    return `${x.toFixed(1)},${y.toFixed(1)}`;
  });
  const areaPath = `M ${padL.toFixed(1)},${(padT + chartH).toFixed(1)} ` + pts.join(" L ") + ` L ${(padL + (n - 1) * stepX).toFixed(1)},${(padT + chartH).toFixed(1)} Z`;
  let xLabels = "";
  chartData.forEach((d, i)=>{
    if (i % Math.max(1, Math.floor(n / 6)) === 0 || i === n - 1) {
      const x = padL + i * stepX;
      xLabels += `<text x="${x.toFixed(1)}" y="${H - 4}" text-anchor="middle" font-size="8" fill="#64748b">${esc(d.label)}</text>`;
    }
  });
  const yTicks = [
    minV,
    Math.round((minV + maxV) / 2),
    maxV
  ].map((v)=>{
    const y = padT + chartH - (v - minV) / range * chartH;
    return `<text x="${padL - 4}" y="${y.toFixed(1)}" text-anchor="end" font-size="8" fill="#64748b" dominant-baseline="middle">${v}%</text>
            <line x1="${padL}" y1="${y.toFixed(1)}" x2="${W - padR}" y2="${y.toFixed(1)}" stroke="#f1f5f9" stroke-width="1"/>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    ${yTicks}
    <path d="${areaPath}" fill="#bbf7d0" fill-opacity="0.3"/>
    <polyline points="${pts.join(" ")}" fill="none" stroke="#10b981" stroke-width="2"/>
    ${pts.map((p)=>{
    const [x, y] = p.split(",");
    return `<circle cx="${x}" cy="${y}" r="2.5" fill="#10b981"/>`;
  }).join("")}
    ${xLabels}
    <line x1="${padL}" y1="${padT}" x2="${padL}" y2="${padT + chartH}" stroke="#e2e8f0"/>
    <line x1="${padL}" y1="${padT + chartH}" x2="${W - padR}" y2="${padT + chartH}" stroke="#e2e8f0"/>
  </svg>`;
}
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
function renderStatusPieSvg(rows) {
  const counts = {};
  rows.forEach((r)=>{
    counts[r.status] = (counts[r.status] || 0) + 1;
  });
  const slices = Object.entries(counts);
  const total = slices.reduce((a, [, v])=>a + v, 0);
  const W = 300, H = 160, cx = 90, cy = 75, r = 60, ri = 30;
  let paths = "";
  if (total === 0) {
    paths = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${DEFAULT_COLOR}"/>`;
  } else if (slices.length === 1) {
    const color = statusColor(slices[0][0]);
    paths = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${color}"/>
             <circle cx="${cx}" cy="${cy}" r="${ri}" fill="white"/>`;
  } else {
    let angle = 0;
    for (const [status, cnt] of slices){
      const sweep = cnt / total * 360;
      paths += `<path d="${pieSlicePath(cx, cy, r, angle, angle + sweep)}" fill="${statusColor(status)}" stroke="white" stroke-width="1.5"/>`;
      angle += sweep;
    }
    paths += `<circle cx="${cx}" cy="${cy}" r="${ri}" fill="white"/>`;
  }
  const legend = slices.map(([status, cnt], i)=>{
    const pct = total > 0 ? (cnt / total * 100).toFixed(0) : "0";
    const y = 20 + i * 20;
    return `<rect x="175" y="${y - 9}" width="10" height="10" fill="${statusColor(status)}" rx="2"/>
            <text x="190" y="${y}" font-size="10" fill="#334155">${esc(status)}: ${cnt} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    ${paths}
    <text x="${cx}" y="${cy + 4}" text-anchor="middle" font-size="11" font-weight="600" fill="#1f4e6e">${total}</text>
    ${legend}
  </svg>`;
}
// ── STYLES ──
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
.summary-grid{display:grid;grid-template-columns:1fr 1fr;gap:0 2rem;font-size:.75rem;margin-bottom:1rem}
.summary-row{display:flex;gap:4px;border-bottom:1px solid #f1f5f9;padding:3px 0}
.summary-label{color:#64748b;font-weight:500;width:9rem}
.summary-value{font-weight:600}
.kpi-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:.75rem;margin-bottom:1rem}
.kpi-card{border-width:2px;border-style:solid;border-radius:.5rem;padding:.6rem;text-align:center}
.kpi-val{font-size:1.5rem;font-weight:700;margin:0}
.kpi-label{font-size:.7rem;color:#64748b;margin:3px 0 0}
.chart-wrap{display:flex;justify-content:center;margin-bottom:.5rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.7rem;margin:.25rem 0 .5rem}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin:.75rem 0}
table.report-table{border-collapse:collapse;border:1px solid #334155;font-size:.72rem;width:100%}
table.report-table th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 6px;font-weight:500;text-align:center}
table.report-table td{border:1px solid #cbd5e1;padding:3px 5px;font-size:.72rem;text-align:center}
table.report-table td.left{text-align:left;padding-left:8px}
table.report-table tr.alt{background:#f8fafc}
.badge{display:inline-block;padding:1px 7px;border-radius:999px;font-size:10px;font-weight:600}
.badge.Normal{background:#ccfbf1;color:#0f766e}
.badge.Warning{background:#fef3c7;color:#92400e}
.badge.Critical{background:#fecaca;color:#7f1d1d}
.badge.Other{background:#f1f5f9;color:#475569}
.status-ok{color:#10b981;font-weight:700}
.status-warn{color:#f59e0b;font-weight:700}
.status-crit{color:#ef4444;font-weight:700}
.alert-box{border:2px solid #fecaca;background:#fff1f1;border-radius:.5rem;padding:.75rem 1rem;margin-bottom:.75rem;font-size:.75rem;color:#7f1d1d}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.7rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px;margin-top:auto}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.8rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:9rem;margin-left:8px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem;min-height:80px}
`;
// ── HTML BUILDER ──
function renderHeader() {
  return `<div class="header-row">
    <div class="header-col"><img src="${LOGO_MTI}" alt="MTI"/></div>
    <div class="header-col mid"><img src="${LOGO_MEDICLOUD}" alt="MediCloud"/></div>
    <div class="header-col"><img src="${LOGO_FACULTY}" alt="Faculty"/></div>
  </div>`;
}
function renderFooter(n, total) {
  return `<div class="page-footer">
    <span>Page ${n} of ${total}</span>
    <span>MediCloud — Daily Patient Health Report</span>
  </div>`;
}
function badgeStatus(s) {
  return [
    "Normal",
    "Warning",
    "Critical"
  ].includes(s) ? s : "Other";
}
function buildHtml(data, patientName, generatedAt, generatedTime) {
  const s = data.summary || {};
  const rows = data.rows || [];
  const chartData = data.chart_data || [];
  const overallStatus = s.overall_status ?? "All Normal";
  const isCritical = overallStatus.toLowerCase().includes("critical");
  const isWarning = overallStatus.toLowerCase().includes("warning");
  const statusClass = isCritical ? "status-crit" : isWarning ? "status-warn" : "status-ok";
  const ROWS_PER_PAGE = 15;
  const ROWS_LAST_PAGE = 9;
  const logChunks = (()=>{
    if (rows.length <= ROWS_LAST_PAGE) return [
      rows
    ];
    const chunks = [];
    let i = 0;
    while(rows.length - i > ROWS_LAST_PAGE){
      chunks.push(rows.slice(i, i + ROWS_PER_PAGE));
      i += ROWS_PER_PAGE;
    }
    chunks.push(rows.slice(i));
    return chunks;
  })();
  const TOTAL_PAGES = 2 + logChunks.length;
  const kpis = [
    {
      label: "Avg Heart Rate",
      val: `${s.avg_heart_rate ?? "—"} bpm`,
      color: "#ef4444"
    },
    {
      label: "Avg SpO₂",
      val: `${s.avg_spo2 ?? "—"}%`,
      color: "#10b981"
    },
    {
      label: "Emergencies",
      val: s.emergencies ?? 0,
      color: "#f59e0b"
    },
    {
      label: "Overall Status",
      val: overallStatus,
      color: isCritical ? "#ef4444" : isWarning ? "#f59e0b" : "#10b981"
    }
  ].map((k)=>`<div class="kpi-card" style="border-color:${k.color}">
    <p class="kpi-val" style="color:${k.color};font-size:${typeof k.val === "string" && k.val.length > 8 ? "0.9rem" : "1.4rem"}">${esc(k.val)}</p>
    <p class="kpi-label">${esc(k.label)}</p>
  </div>`).join("");
  const alertBlock = isCritical || isWarning ? `<div class="alert-box">
    ⚠️ <strong>${esc(overallStatus)}</strong> detected in the last 24 hours. Please review the vitals log below.
  </div>` : "";
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">Daily Patient Health Report</h1>
    <p class="report-sub">${esc(generatedAt)} at ${esc(generatedTime)}</p>
    ${alertBlock}
    <h2 class="section-title">Patient Summary</h2>
    <div class="summary-grid">
      <div class="summary-row"><span class="summary-label">Patient Name</span><span class="summary-value">${esc(s.patient_name ?? patientName)}</span></div>
      <div class="summary-row"><span class="summary-label">Report Date</span><span class="summary-value">${esc(s.date ?? generatedAt)}</span></div>
      <div class="summary-row"><span class="summary-label">Avg Heart Rate</span><span class="summary-value">${esc(s.avg_heart_rate ?? "—")} bpm</span></div>
      <div class="summary-row"><span class="summary-label">Avg SpO₂</span><span class="summary-value">${esc(s.avg_spo2 ?? "—")}%</span></div>
      <div class="summary-row"><span class="summary-label">Emergency Alerts</span><span class="summary-value ${statusClass}">${esc(s.emergencies ?? 0)}</span></div>
      <div class="summary-row"><span class="summary-label">Overall Status</span><span class="summary-value ${statusClass}">${esc(overallStatus)}</span></div>
    </div>
    <div class="kpi-grid">${kpis}</div>
    <hr class="sep"/>
    <h2 class="section-title">Vitals Status Distribution</h2>
    <p class="chart-caption">Figure 1: Reading status breakdown (last 24 hours)</p>
    <div class="chart-wrap">${renderStatusPieSvg(rows)}</div>
    ${renderFooter(1, TOTAL_PAGES)}
  </div>`;
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title">24-Hour Vitals Trend</h2>
    <p class="chart-caption">Figure 2: Heart Rate over the last 24 hours (BPM)</p>
    <div class="chart-wrap">${renderHRLineSvg(chartData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Figure 3: Blood Oxygen Saturation (SpO₂) over the last 24 hours (%)</p>
    <div class="chart-wrap">${renderSpO2LineSvg(chartData)}</div>
    <hr class="sep"/>
    <p style="font-size:.7rem;color:#64748b;text-align:center;margin-top:.5rem">
      Data points represent hourly averages. All times are in Cairo Time (EET/EEST).
    </p>
    ${renderFooter(2, TOTAL_PAGES)}
  </div>`;
  const logPages = logChunks.map((chunk, idx)=>{
    const pageNum = 3 + idx;
    const isLast = idx === logChunks.length - 1;
    const tableRows = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
        <td>${esc(r.time)}</td>
        <td>${esc(r.hr)} bpm</td>
        <td>${esc(r.spo2)}%</td>
        <td><span class="badge ${badgeStatus(r.status)}">${esc(r.status)}</span></td>
      </tr>`).join("");
    const signBlock = isLast ? `<div style="margin-top:auto;padding-bottom:5rem">
  <h2 class="section-title">Comments</h2>
  <div class="comments-box"></div>
  <div class="sign-row">
    <div class="sign-label">Reviewed by:<span class="sign-line"></span></div>
    <div class="sign-label" style="font-weight:700;color:#9ca3af;font-size:.75rem">Generated: ${esc(generatedAt)} ${esc(generatedTime)}</div>
  </div>
</div>` : "";
    return `<div class="page-box">
      ${renderHeader()}
      <h2 class="section-title">Vitals Log${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table ${pageNum - 1}: Last 10 readings (most recent first)</p>
      <table class="report-table" style="margin-bottom:1rem">
        <thead><tr><th>Time</th><th>Heart Rate</th><th>SpO₂</th><th>Status</th></tr></thead>
        <tbody>${tableRows}</tbody>
      </table>
      ${signBlock}
      ${renderFooter(pageNum, TOTAL_PAGES)}
    </div>`;
  }).join("");
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Daily Health Report — ${esc(patientName)} — MediCloud</title>
<style>${STYLE}</style>
</head>
<body>
${page1}
${page2}
${logPages}
</body>
</html>`;
}
// ── HELPERS ──
async function fetchWithRetry(url, init, maxRetries = 4) {
  for(let attempt = 0; attempt <= maxRetries; attempt++){
    const res = await fetch(url, init);
    if (res.status !== 429 && res.status < 500) return res;
    if (attempt === maxRetries) return res;
    const wait = Number(res.headers.get("retry-after") || 0) * 1000 || 1000 * Math.pow(2, attempt) + Math.random() * 500;
    console.warn(`Api2Pdf ${res.status} — retry in ${Math.round(wait)}ms (attempt ${attempt + 1})`);
    await new Promise((r)=>setTimeout(r, wait));
  }
  throw new Error("fetchWithRetry: exhausted retries");
}
async function mapWithConcurrency(items, limit, fn) {
  const results = new Array(items.length);
  let nextIndex = 0;
  async function worker() {
    while(true){
      const i = nextIndex++;
      if (i >= items.length) return;
      try {
        results[i] = {
          status: "fulfilled",
          value: await fn(items[i])
        };
      } catch (err) {
        results[i] = {
          status: "rejected",
          reason: err
        };
      }
    }
  }
  await Promise.all(Array.from({
    length: Math.min(limit, items.length)
  }, ()=>worker()));
  return results;
}
// ── CORE: process one patient ──
async function processPatient(supabase, patientId) {
  // Call the RPC function (NOT a table/view select).
  //    daily_relative_notification_data(p_patient_id uuid) returns a single JSON object:
  //    { summary, chart_data, relatives: [{ name, email }], rows }
  const { data: reportData, error: rpcErr } = await supabase.rpc("daily_relative_notification_data", {
    p_patient_id: patientId
  });
  if (rpcErr) {
    console.error(`[${patientId}] RPC error:`, rpcErr.message);
    throw new Error(rpcErr.message);
  }
  if (!reportData) {
    console.warn(`[${patientId}] No data returned from RPC — skipping`);
    return;
  }
  const summary = reportData.summary ?? {};
  const rows = reportData.rows ?? [];
  const chartData = reportData.chart_data ?? [];
  const relativesRaw = reportData.relatives ?? [];
  // Skip if no actual vitals readings in the last 24h.
  //    Prevents empty PDFs/emails for patients with no recent data.
  const hasData = rows.length > 0 || summary?.avg_heart_rate != null && summary?.avg_spo2 != null;
  if (!hasData) {
    console.warn(`[${patientId}] No vitals data in last 24h — skipping PDF and email`);
    return;
  }
  // RPC returns relatives as { name, email } objects (not flat relative_name/relative_email columns).
  const relatives = relativesRaw.filter((r)=>r?.email).map((r)=>({
      relative_name: r.name ?? "Family Member",
      relative_email: r.email
    }));
  if (!relatives.length) {
    console.warn(`[${patientId}] No relatives with email — skipping`);
    return;
  }
  // Cairo timestamps
  const generatedAt = new Date().toLocaleDateString("en-GB", {
    timeZone: "Africa/Cairo"
  });
  const generatedTime = new Date().toLocaleTimeString("en-US", {
    timeZone: "Africa/Cairo",
    hour: "2-digit",
    minute: "2-digit",
    hour12: true
  });
  const patientName = summary?.patient_name ?? "Patient";
  // Build HTML → PDF via Api2Pdf
  const html = buildHtml({
    summary,
    rows,
    chart_data: chartData
  }, patientName, generatedAt, generatedTime);
  const api2pdfKey = Deno.env.get("API2PDF_KEY1");
  if (!api2pdfKey) throw new Error("API2PDF_KEY1 not set");
  const a2pRes = await fetchWithRetry("https://v2.api2pdf.com/chrome/html", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": api2pdfKey
    },
    body: JSON.stringify({
      html,
      inlinePdf: true,
      fileName: `daily-health-report-${patientId}.pdf`,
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
  if (!a2pRes.ok) {
    const t = await a2pRes.text();
    throw new Error(`Api2Pdf ${a2pRes.status}: ${t}`);
  }
  const a2pJson = await a2pRes.json();
  const pdfUrl = a2pJson.FileUrl ?? a2pJson.pdf;
  if (!pdfUrl) throw new Error("Api2Pdf returned no file URL");
  // Download PDF binary
  const pdfRes = await fetch(pdfUrl);
  if (!pdfRes.ok) throw new Error(`Failed to download PDF: ${pdfRes.status}`);
  const pdfBinary = await pdfRes.arrayBuffer();
  // Upload to Supabase Storage (bucket: system-reports)
  const timestamp = new Date().toISOString().replace(/[:.]/g, "-");
  const filePath = `daily-relative-reports/${patientId}/${timestamp}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error(`Storage upload failed: ${storageErr.message}`);
  // Generate a signed URL (7-day expiry) instead of a raw public URL.
  //    This works even if the bucket is not fully public.
  const { data: signedData, error: signErr } = await supabase.storage.from("system-reports").createSignedUrl(filePath, 60 * 60 * 24 * 7); // 7 days in seconds
  if (signErr || !signedData?.signedUrl) {
    throw new Error(`Failed to create signed URL: ${signErr?.message ?? "no URL returned"}`);
  }
  const signedUrl = signedData.signedUrl;
  console.log(`[${patientId}] PDF uploaded → signed URL generated`);
  // Send email to each relative via Resend
  const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY");
  if (!RESEND_API_KEY) throw new Error("RESEND_API_KEY not set");
  const s = summary || {};
  const overallStatus = s.overall_status ?? "All Normal";
  const isCritical = overallStatus.toLowerCase().includes("critical");
  const isWarning = overallStatus.toLowerCase().includes("warning");
  const headerColor = isCritical ? "#ef4444" : isWarning ? "#f59e0b" : "#10b981";
  for (const rel of relatives){
    const relName = rel.relative_name || "Family Member";
    const emailHtml = `
<div style="font-family:'Helvetica Neue',Helvetica,Arial,sans-serif;color:#333;max-width:560px;margin:auto;border:1px solid #e2e8f0;border-radius:16px;overflow:hidden">

  <div style="background:${headerColor};padding:28px 20px;text-align:center;color:white">
    <h1 style="margin:0;font-size:22px;letter-spacing:.5px">Daily Health Report</h1>
    <p style="margin:8px 0 0;font-size:14px;opacity:.9">Monitoring Period: Last 24 Hours</p>
  </div>

  <div style="padding:24px 28px 8px">
    <p style="font-size:17px;margin:0">Hello <strong>${esc(relName)}</strong>,</p>
    <p style="color:#666;line-height:1.6;margin-top:8px">
      Here is today's health summary for <strong>${esc(patientName)}</strong>.
    </p>
  </div>

  <div style="padding:0 28px 20px;display:flex;gap:12px;flex-wrap:wrap">
    <div style="flex:1;min-width:110px;background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:14px;text-align:center">
      <p style="margin:0;font-size:11px;color:#94a3b8;text-transform:uppercase;font-weight:600">Avg Heart Rate</p>
      <p style="margin:6px 0 0;font-size:22px;font-weight:700;color:#ef4444">${esc(s.avg_heart_rate ?? "—")} <small style="font-size:11px">bpm</small></p>
    </div>
    <div style="flex:1;min-width:110px;background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:14px;text-align:center">
      <p style="margin:0;font-size:11px;color:#94a3b8;text-transform:uppercase;font-weight:600">Avg SpO₂</p>
      <p style="margin:6px 0 0;font-size:22px;font-weight:700;color:#10b981">${esc(s.avg_spo2 ?? "—")}<small style="font-size:11px">%</small></p>
    </div>
    <div style="flex:1;min-width:110px;background:${isCritical ? "#fff1f1" : isWarning ? "#fffbeb" : "#f0fdf4"};border:2px solid ${headerColor};border-radius:10px;padding:14px;text-align:center">
      <p style="margin:0;font-size:11px;color:#94a3b8;text-transform:uppercase;font-weight:600">Status</p>
      <p style="margin:6px 0 0;font-size:13px;font-weight:700;color:${headerColor}">${esc(overallStatus)}</p>
    </div>
  </div>

  ${s.emergencies > 0 ? `<div style="margin:0 28px 16px;background:#fff1f1;border:1px solid #fecaca;border-radius:10px;padding:12px 16px;font-size:13px;color:#7f1d1d">
    ⚠️ <strong>${s.emergencies} emergency alert(s)</strong> were detected in the last 24 hours.
  </div>` : ""}

  <div style="margin:0 28px 24px;background:#eff6ff;border:1px solid #bfdbfe;border-radius:10px;padding:18px 20px;text-align:center">
    <p style="margin:0 0 12px;font-size:14px;font-weight:600;color:#1e40af">📄 Full PDF Report Available</p>
    <p style="margin:0 0 16px;font-size:13px;color:#3b6b8b;line-height:1.5">
      A detailed report including vitals charts and 24-hour trend analysis has been generated for your review.
    </p>
    <a href="${signedUrl}" target="_blank"
       style="display:inline-block;background:#1f4e6e;color:white;padding:10px 28px;border-radius:8px;text-decoration:none;font-size:14px;font-weight:600;letter-spacing:.3px">
      View Full Report →
    </a>
  </div>

  <div style="background:#f8fafc;padding:16px 28px;border-top:1px solid #e2e8f0;text-align:center">
    <p style="margin:0;font-size:12px;color:#94a3b8">
      Generated on ${esc(generatedAt)} at ${esc(generatedTime)} (Cairo Time)<br/>
      MediCloud Patient Monitoring System
    </p>
  </div>
</div>`;
    const emailRes = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `Bearer ${RESEND_API_KEY}`
      },
      body: JSON.stringify({
        from: "MediCloud <onboarding@resend.dev>",
        to: [
          "aya96605@gmail.com"
        ],
        subject: `[For: ${rel.relative_email}] Daily Health Update: ${patientName} — ${generatedAt}`,
        html: emailHtml
      })
    });
    if (!emailRes.ok) {
      const errText = await emailRes.text();
      console.error(`[${patientId}] Email to aya96605@gmail.com (for ${rel.relative_email}) failed:`, errText);
    } else {
      console.log(`[${patientId}] Email sent → aya96605@gmail.com (for ${rel.relative_email})`);
    }
  }
  console.log(`[${patientId}] Done ✓`);
}
// ── ENTRY POINT ──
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
    const body = await req.json().catch(()=>({}));
    const { patient_id } = body;
    if (patient_id) {
      await processPatient(supabase, patient_id);
      return new Response(JSON.stringify({
        ok: true,
        patient_id
      }), {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        }
      });
    }
    // Build the dispatch list from patient_relatives — distinct patients that have
    // at least one relative opted in to daily updates. (The RPC itself only accepts
    // a single p_patient_id, so there's no "select all" table/view to query here.)
    const { data: relativeRows, error: pErr } = await supabase.from("patient_relatives").select("patient_id").eq("receive_daily_updates", true).not("patient_id", "is", null);
    if (pErr) throw new Error("Failed to fetch patients from patient_relatives: " + pErr.message);
    // Deduplicate patient IDs (one row per relative)
    const list = [
      ...new Map((relativeRows ?? []).map((r)=>[
          r.patient_id,
          {
            id: r.patient_id
          }
        ])).values()
    ];
    console.log(`Dispatching ${list.length} patients (max 2 concurrent)...`);
    const work = mapWithConcurrency(list, 2, (p)=>processPatient(supabase, p.id)).then((results)=>{
      const failed = list.filter((_, i)=>results[i].status === "rejected");
      console.log(`Done — success: ${results.filter((r)=>r.status === "fulfilled").length}, failed: ${failed.length}`);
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
      status: 200,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json"
      }
    });
  } catch (e) {
    console.error("Unhandled error:", e);
    return new Response(JSON.stringify({
      error: e.message
    }), {
      status: 500,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json"
      }
    });
  }
});
