import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "hospital_emergency_log",
  function_name: "report-hospital-emergency-log",
  generated_by: "system",
  title: "Hospital Emergency Log"
};
// ─── helpers ────────────────────────────────────────────────────────────────
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
const BADGE = {
  Critical: "background:#fecaca;color:#7f1d1d;border:1px solid #fca5a5",
  Warning: "background:#fef3c7;color:#92400e",
  Resolved: "background:#ccfbf1;color:#0f766e",
  Active: "background:#fecaca;color:#c2410c"
};
function badge(text) {
  const s = BADGE[text] ?? "background:#f1f5f9;color:#475569";
  return `<span style="display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600;${s}">${esc(text)}</span>`;
}
// ─── SVG charts ─────────────────────────────────────────────────────────────
/** Grouped bar — critical (red) vs warning (amber) by hour */ function renderGroupedBarSvg(hourly) {
  const W = 540, H = 160, padL = 32, padB = 22, padT = 10;
  const chartW = W - padL - 10, chartH = H - padB - padT;
  const maxVal = Math.max(1, ...hourly.flatMap((d)=>[
      d.critical || 0,
      d.warning || 0
    ]));
  const groupW = hourly.length > 0 ? chartW / hourly.length : 0;
  const bW = Math.min(7, groupW / 2 - 1);
  let bars = "";
  hourly.forEach((d, i)=>{
    const x = padL + i * groupW;
    const hC = (d.critical || 0) / maxVal * chartH;
    const hW = (d.warning || 0) / maxVal * chartH;
    bars += `<rect x="${(x + groupW / 2 - bW - 1).toFixed(1)}" y="${(padT + chartH - hC).toFixed(1)}" width="${bW}" height="${hC.toFixed(1)}" fill="#ef4444" rx="1"/>`;
    bars += `<rect x="${(x + groupW / 2 + 1).toFixed(1)}"        y="${(padT + chartH - hW).toFixed(1)}" width="${bW}" height="${hW.toFixed(1)}" fill="#f59e0b" rx="1"/>`;
    if (i % 2 === 0) bars += `<text x="${(x + groupW / 2).toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="7" fill="#334155">${esc(d.label)}</text>`;
  });
  const legend = `<rect x="${W - 120}" y="8"  width="8" height="8" fill="#ef4444"/><text x="${W - 108}" y="16" font-size="9" fill="#334155">Critical</text>` + `<rect x="${W - 120}" y="22" width="8" height="8" fill="#f59e0b"/><text x="${W - 108}" y="30" font-size="9" fill="#334155">Warning</text>`;
  const axis = `<line x1="${padL}" y1="${padT + chartH}" x2="${W - 10}" y2="${padT + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axis}${bars}${legend}</svg>`;
}
/** Pie chart — severity distribution */ function renderPieSvg(items, colors, fallback = "#94a3b8", W = 380, H = 155, cx = 120, cy = 72, r = 60) {
  const total = items.reduce((a, x)=>a + (x.value || 0), 0);
  const polarXY = (deg)=>{
    const rad = (deg - 90) * Math.PI / 180;
    return {
      x: cx + r * Math.cos(rad),
      y: cy + r * Math.sin(rad)
    };
  };
  const arcPath = (start, end)=>{
    const s = polarXY(end), e = polarXY(start);
    const large = end - start <= 180 ? "0" : "1";
    return `M ${cx} ${cy} L ${s.x.toFixed(2)} ${s.y.toFixed(2)} A ${r} ${r} 0 ${large} 0 ${e.x.toFixed(2)} ${e.y.toFixed(2)} Z`;
  };
  let slices = "";
  if (total === 0) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${fallback}"/>`;
  } else if (items.length === 1) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${colors[items[0].label] ?? fallback}"/>`;
  } else {
    let angle = 0;
    items.forEach((it)=>{
      const sweep = it.value / total * 360;
      slices += `<path d="${arcPath(angle, angle + sweep)}" fill="${colors[it.label] ?? fallback}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    });
  }
  const legend = items.map((it, i)=>{
    const pct = total > 0 ? (it.value / total * 100).toFixed(0) : "0";
    const y = 18 + i * 18;
    const col = colors[it.label] ?? fallback;
    return `<rect x="${cx + r + 16}" y="${y - 8}" width="8" height="8" fill="${col}"/>` + `<text x="${cx + r + 28}" y="${y}" font-size="9" fill="#334155">${esc(it.label)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
}
/** Horizontal bar — alert type counts */ function renderHBarSvg(data, color = "#1f4e6e", W = 540, padLeft = 130) {
  const padR = 50, padT = 8, rowH = 22, barH = 13;
  const H = Math.max(60, data.length * rowH + padT * 2);
  const chartW = W - padLeft - padR;
  const maxVal = Math.max(1, ...data.map((d)=>d.count));
  let bars = "";
  data.forEach((d, i)=>{
    const y = padT + i * rowH;
    const w = d.count / maxVal * chartW;
    bars += `<text x="${padLeft - 6}" y="${y + barH - 2}" text-anchor="end" font-size="9" fill="#334155">${esc(d.type)}</text>`;
    bars += `<rect x="${padLeft}" y="${y}" width="${w.toFixed(1)}" height="${barH}" fill="${color}" rx="2"/>`;
    bars += `<text x="${(padLeft + w + 4).toFixed(1)}" y="${y + barH - 2}" font-size="9" fill="${color}" font-weight="600">${d.count}</text>`;
  });
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${bars}</svg>`;
}
// ─── shared CSS ─────────────────────────────────────────────────────────────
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
.kpi-val{font-size:1.75rem;font-weight:700;margin:0}
.kpi-label{font-size:.75rem;color:#64748b;margin:4px 0 0}
.chart-wrap{display:flex;justify-content:center;margin-bottom:.75rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:6px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin:.75rem 0}
table.rt{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
table.rt.narrow{width:55%;margin:0 auto}
table.rt th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.rt td{border:1px solid #334155;padding:4px;font-size:.75rem;text-align:center}
table.rt td.left{text-align:left;padding-left:8px}
table.rt td.red{font-weight:700;color:#ef4444}
table.rt td.amber{font-weight:700;color:#d97706}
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
// ─── HTML builder ────────────────────────────────────────────────────────────
function buildReportHtml(data) {
  const s = data.summary || {};
  const rows = data.rows || [];
  const hourly = data.chart_data || [];
  const sevDist = data.severity_distribution || [];
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  const SEV_COLORS = {
    Critical: "#ef4444",
    Warning: "#f59e0b"
  };
  // derive alert-type counts from rows
  const typeMap = {};
  rows.forEach((r)=>{
    typeMap[r.trigger] = (typeMap[r.trigger] || 0) + 1;
  });
  const typeData = Object.entries(typeMap).map(([type, count])=>({
      type,
      count: count
    })).sort((a, b)=>b.count - a.count);
  // pagination
  const LOG_PER_PAGE = 12;
  const LOG_LAST_PAGE = 7;
  const logChunks = (()=>{
    const total = rows.length;
    if (total <= LOG_LAST_PAGE) return [
      rows
    ];
    const chunks = [];
    let i = 0;
    while(total - i > LOG_LAST_PAGE){
      chunks.push(rows.slice(i, i + LOG_PER_PAGE));
      i += LOG_PER_PAGE;
    }
    chunks.push(rows.slice(i));
    return chunks;
  })();
  const TOTAL_PAGES = 2 + logChunks.length;
  // ── Page 1: summary + KPIs + hourly bar + hourly table ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = [
    {
      label: "Total",
      val: s.total_alerts ?? 0,
      color: "#1f4e6e"
    },
    {
      label: "Critical",
      val: s.critical ?? 0,
      color: "#ef4444"
    },
    {
      label: "Warning",
      val: s.warning ?? 0,
      color: "#f59e0b"
    },
    {
      label: "Resolved",
      val: s.resolved ?? 0,
      color: "#10b981"
    }
  ].map((x)=>`<div class="kpi-card" style="border-color:${x.color}"><p class="kpi-val" style="color:${x.color}">${esc(x.val)}</p><p class="kpi-label">${x.label}</p></div>`).join("");
  const hourlyRows = hourly.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td class="rt" style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem">${esc(r.label)}</td>
      <td class="rt red" style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem;font-weight:700;color:#ef4444">${esc(r.critical || 0)}</td>
      <td class="rt amber" style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem;font-weight:700;color:#d97706">${esc(r.warning || 0)}</td>
      <td class="rt strong" style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem;font-weight:700">${esc((r.critical || 0) + (r.warning || 0))}</td>
    </tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Hospital &amp; Alert Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">Alert Timeline (Hourly)</h2>
    <p class="chart-caption">Figure 1: Critical vs Warning alerts over 24 hours</p>
    <div class="chart-wrap">${renderGroupedBarSvg(hourly)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Hourly alert breakdown</p>
    <table class="rt"><thead><tr><th>Hour</th><th>Critical</th><th>Warning</th><th>Total</th></tr></thead><tbody>${hourlyRows}</tbody></table>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Page 2: severity pie + severity table + type hbar + type table ──
  const sevTotal = sevDist.reduce((a, x)=>a + (x.value || 0), 0);
  const sevRows = sevDist.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td style="border:1px solid #334155;padding:4px;text-align:center">${badge(r.label)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center;font-weight:700">${esc(r.value)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center">${sevTotal > 0 ? (r.value / sevTotal * 100).toFixed(1) + "%" : "—"}</td>
    </tr>`).join("");
  const typeRows = typeData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td style="border:1px solid #334155;padding:4px 4px 4px 8px;text-align:left;font-size:.75rem">${esc(r.type)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem;font-weight:700">${esc(r.count)}</td>
    </tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title" style="margin-top:0">Severity Distribution</h2>
    <p class="chart-caption">Figure 2: Proportion of alerts by severity</p>
    <div class="chart-wrap">${renderPieSvg(sevDist, SEV_COLORS)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Severity counts and percentages</p>
    <div class="chart-wrap">
      <table class="rt narrow"><thead><tr><th>Severity</th><th>Count</th><th>% of Total</th></tr></thead><tbody>${sevRows}</tbody></table>
    </div>
    <h2 class="section-title">Alerts by Type</h2>
    <p class="chart-caption">Figure 3: Alert count per trigger type</p>
    <div class="chart-wrap">${renderHBarSvg(typeData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 3: Alert count per type</p>
    <table class="rt"><thead><tr><th>Alert Type</th><th>Count</th></tr></thead><tbody>${typeRows}</tbody></table>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Log pages ──
  const logPages = logChunks.map((chunk, idx)=>{
    const pageNum = 3 + idx;
    const isLast = idx === logChunks.length - 1;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem">${esc(r.time)}</td>
        <td style="border:1px solid #334155;padding:4px 4px 4px 6px;text-align:left;font-size:.75rem">${esc(r.patient)}</td>
        <td style="border:1px solid #334155;padding:4px 4px 4px 6px;text-align:left;font-size:.75rem">${esc(r.trigger)}</td>
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem">${badge(r.severity)}</td>
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem">${esc(r.hr)}</td>
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem">${esc(r.spo2)}</td>
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem">${badge(r.status)}</td>
        <td style="border:1px solid #334155;padding:4px 4px 4px 6px;text-align:left;font-size:.75rem">${esc(r.acked_by)}</td>
      </tr>`).join("");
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
      <h2 class="section-title" style="margin-top:0">Emergency Log${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 4: All alerts in the last 24 hours</p>
      <table class="rt" style="margin-bottom:1.5rem">
        <thead><tr><th>Time</th><th>Patient</th><th>Trigger</th><th>Severity</th><th>HR</th><th>SpO₂</th><th>Status</th><th>Acked By</th></tr></thead>
        <tbody>${rowsHtml}</tbody>
      </table>
      ${commentsBlock}
      ${renderFooter(pageNum, TOTAL_PAGES, reportTitle)}
    </div>`;
  }).join("");
  return `<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><title>${esc(reportTitle)} — MediCloud</title><style>${STYLE}</style></head>
<body>${page1}${page2}${logPages}</body></html>`;
}
// ─── fetchWithRetry ──────────────────────────────────────────────────────────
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
// ─── process one hospital ────────────────────────────────────────────────────
async function processHospital(supabase, hospitalId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_hospital_emergency_log", {
    p_hospital_id: hospitalId
  });
  if (rpcErr) {
    console.error(`[${hospitalId}] RPC error:`, rpcErr.message);
    throw new Error(rpcErr.message);
  }
  if (!reportData) {
    console.warn(`[${hospitalId}] No data`);
    return;
  }
  if (!reportData.summary?.total_alerts || reportData.summary.total_alerts === 0) {
    console.warn(`[${hospitalId}] No alerts in last 24h — skipping`);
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
  console.log(`[${hospitalId}] HTML built (pure static), calling Api2Pdf...`);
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
      fileName: `hospital-emergency-log-${hospitalId}.pdf`,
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
    console.error(`[${hospitalId}] Api2Pdf ${api2pdfRes.status}:`, t);
    throw new Error(`Api2Pdf ${api2pdfRes.status}: ${t}`);
  }
  const { FileUrl, pdf } = await api2pdfRes.json();
  const pdfUrl = FileUrl ?? pdf;
  if (!pdfUrl) throw new Error("Api2Pdf returned no file URL");
  const dl = await fetch(pdfUrl);
  if (!dl.ok) throw new Error(`PDF download failed: ${dl.status}`);
  const pdfBinary = await dl.arrayBuffer();
  const filePath = `${REPORT_CONFIG.report_type}/${hospitalId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error("Storage upload failed: " + storageErr.message);
  const fileUrl = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/system-reports/${filePath}`;
  const title = `${REPORT_CONFIG.title} — ${new Date().toLocaleDateString("en-GB")}`;
  await supabase.from("system_reports").insert({
    generated_by: "system",
    recipient_role: "hospital",
    recipient_id: hospitalId,
    report_type: REPORT_CONFIG.report_type,
    title,
    file_url: fileUrl,
    is_read: false
  });
  await supabase.from("hospital_notifications").insert({
    hospital_id: hospitalId,
    notification_type: "new_report",
    title: REPORT_CONFIG.title,
    message: "Your Hospital Emergency Log is ready. Tap to view.",
    is_read: false
  });
  console.log(`[${hospitalId}] Done ✓`);
}
// ─── CORS + serve ────────────────────────────────────────────────────────────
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
    const { hospital_id } = await req.json().catch(()=>({}));
    if (hospital_id) {
      await processHospital(supabase, hospital_id);
      return new Response(JSON.stringify({
        ok: true,
        hospital_id
      }), {
        status: 200
      });
    }
    const { data: hospitals, error: hErr } = await supabase.from("hospitals").select("hospital_id");
    if (hErr) throw new Error("Failed to fetch hospitals: " + hErr.message);
    const list = hospitals ?? [];
    console.log(`Dispatching ${list.length} hospitals...`);
    const work = Promise.allSettled(list.map((h)=>processHospital(supabase, h.hospital_id))).then((results)=>{
      const success = results.filter((r)=>r.status === "fulfilled").length;
      const failed = results.filter((r)=>r.status === "rejected").length;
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
