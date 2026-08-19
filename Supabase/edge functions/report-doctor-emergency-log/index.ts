import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "doctor_emergency_case_log",
  function_name: "report-doctor-emergency-log",
  generated_by: "system",
  title: "Doctor Emergency Case Log"
};
// ─── helpers ─────────────────────────────────────────────────────────────────
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
const SEV_COLORS = {
  Critical: "#ef4444",
  High: "#f97316",
  Medium: "#f59e0b",
  Low: "#10b981"
};
const BADGE_STYLES = {
  Critical: "background:#fecaca;color:#7f1d1d;border:1px solid #fca5a5",
  High: "background:#ffedd5;color:#c2410c",
  Medium: "background:#fef3c7;color:#92400e",
  Low: "background:#ccfbf1;color:#0f766e"
};
function badge(text) {
  const s = BADGE_STYLES[text] ?? "background:#f1f5f9;color:#475569";
  return `<span style="display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600;${s}">${esc(text)}</span>`;
}
// ─── SVG charts ──────────────────────────────────────────────────────────────
/** Pie — case severity distribution */ function renderPieSvg(items, W = 380, H = 165, cx = 125, cy = 78, r = 65) {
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
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="#94a3b8"/>`;
  } else if (items.length === 1) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${SEV_COLORS[items[0].label] ?? "#94a3b8"}"/>`;
  } else {
    let angle = 0;
    items.forEach((it)=>{
      const sweep = it.value / total * 360;
      slices += `<path d="${arcPath(angle, angle + sweep)}" fill="${SEV_COLORS[it.label] ?? "#94a3b8"}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    });
  }
  const legend = items.map((it, i)=>{
    const pct = total > 0 ? (it.value / total * 100).toFixed(0) : "0";
    const y = 18 + i * 18;
    return `<rect x="${cx + r + 16}" y="${y - 8}" width="8" height="8" fill="${SEV_COLORS[it.label] ?? "#94a3b8"}"/>` + `<text x="${cx + r + 28}" y="${y}" font-size="9" fill="#334155">${esc(it.label)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
}
/** Horizontal bar — trigger source */ function renderHBarSvg(data, color = "#1f4e6e", W = 540, padLeft = 130) {
  const padR = 50, padT = 8, rowH = 22, barH = 13;
  const H = Math.max(60, data.length * rowH + padT * 2);
  const chartW = W - padLeft - padR;
  const maxVal = Math.max(1, ...data.map((d)=>d.value));
  let bars = "";
  data.forEach((d, i)=>{
    const y = padT + i * rowH;
    const w = d.value / maxVal * chartW;
    bars += `<text x="${padLeft - 6}" y="${y + barH - 2}" text-anchor="end" font-size="9" fill="#334155">${esc(d.label)}</text>`;
    bars += `<rect x="${padLeft}" y="${y}" width="${w.toFixed(1)}" height="${barH}" fill="${color}" rx="2"/>`;
    bars += `<text x="${(padLeft + w + 4).toFixed(1)}" y="${y + barH - 2}" font-size="9" fill="${color}" font-weight="600">${d.value}</text>`;
  });
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${bars}</svg>`;
}
/** Vertical bar — current status */ function renderVBarSvg(data, color = "#3b6b8b", W = 540, H = 155) {
  const padL = 36, padR = 12, padT = 12, padB = 28;
  const chartW = W - padL - padR, chartH = H - padT - padB;
  const maxVal = Math.max(1, ...data.map((d)=>d.value));
  const barW = Math.min(60, chartW / Math.max(1, data.length) - 12);
  const gap = chartW / Math.max(1, data.length);
  let bars = "";
  data.forEach((d, i)=>{
    const x = padL + i * gap + (gap - barW) / 2;
    const h = d.value / maxVal * chartH;
    const y = padT + (chartH - h);
    bars += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${barW}" height="${h.toFixed(1)}" fill="${color}" rx="3"/>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${(y - 4).toFixed(1)}" text-anchor="middle" font-size="10" fill="${color}" font-weight="600">${d.value}</text>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="9" fill="#334155">${esc(d.label)}</text>`;
  });
  const axis = `<line x1="${padL}" y1="${padT + chartH}" x2="${padL + chartW}" y2="${padT + chartH}" stroke="#e2e8f0"/>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axis}${bars}</svg>`;
}
// ─── shared CSS ───────────────────────────────────────────────────────────────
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
table.rt.narrow{width:60%;margin:0 auto}
table.rt th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.rt td{border:1px solid #334155;padding:4px;font-size:.75rem;text-align:center}
table.rt td.left{text-align:left;padding-left:8px}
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
// ─── HTML builder ─────────────────────────────────────────────────────────────
function buildReportHtml(data) {
  const s = data.summary || {};
  const rows = data.rows || [];
  const chartData = data.chart_data || []; // severity distribution
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  // derived: trigger source counts
  const trigMap = {};
  rows.forEach((r)=>{
    trigMap[r.trigger] = (trigMap[r.trigger] || 0) + 1;
  });
  const trigData = Object.entries(trigMap).map(([label, value])=>({
      label,
      value: value
    })).sort((a, b)=>b.value - a.value);
  // derived: current status counts
  const statusMap = {};
  rows.forEach((r)=>{
    statusMap[r.status] = (statusMap[r.status] || 0) + 1;
  });
  const statusData = Object.entries(statusMap).map(([label, value])=>({
      label,
      value: value
    })).sort((a, b)=>b.value - a.value);
  // pagination
  const LOG_PER_PAGE = 11;
  const LOG_LAST_PAGE = 6;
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
  // ── Page 1: summary + KPIs + severity pie + severity table ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = [
    {
      label: "Total",
      val: s.total_cases ?? 0,
      color: "#1f4e6e"
    },
    {
      label: "Critical",
      val: s.critical ?? 0,
      color: "#ef4444"
    },
    {
      label: "High",
      val: s.high ?? 0,
      color: "#f97316"
    },
    {
      label: "Medium",
      val: s.medium ?? 0,
      color: "#f59e0b"
    }
  ].map((x)=>`<div class="kpi-card" style="border-color:${x.color}"><p class="kpi-val" style="color:${x.color}">${esc(x.val)}</p><p class="kpi-label">${x.label}</p></div>`).join("");
  const sevTotal = chartData.reduce((a, x)=>a + (x.value || 0), 0);
  const sevRows = chartData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td style="border:1px solid #334155;padding:4px;text-align:center">${badge(r.label)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center;font-weight:700">${esc(r.value)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center">${sevTotal > 0 ? (r.value / sevTotal * 100).toFixed(1) + "%" : "—"}</td>
    </tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Doctor Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">Cases by Severity</h2>
    <p class="chart-caption">Figure 1: Emergency case distribution by severity</p>
    <div class="chart-wrap">${renderPieSvg(chartData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Case counts by severity level</p>
    <div class="chart-wrap">
      <table class="rt narrow"><thead><tr><th>Severity</th><th>Cases</th><th>% of Total</th></tr></thead><tbody>${sevRows}</tbody></table>
    </div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Page 2: trigger source hbar + table + status vbar + table ──
  const trigRows = trigData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td style="border:1px solid #334155;padding:4px 4px 4px 8px;text-align:left;font-size:.75rem">${esc(r.label)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem;font-weight:700">${esc(r.value)}</td>
    </tr>`).join("");
  const statusRows = statusData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td style="border:1px solid #334155;padding:4px 4px 4px 8px;text-align:left;font-size:.75rem">${esc(r.label)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem;font-weight:700">${esc(r.value)}</td>
    </tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title" style="margin-top:0">Cases by Trigger Source</h2>
    <p class="chart-caption">Figure 2: Emergency cases grouped by trigger</p>
    <div class="chart-wrap">${renderHBarSvg(trigData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Case count per trigger source</p>
    <table class="rt" style="margin-bottom:1.25rem"><thead><tr><th>Trigger Source</th><th>Cases</th></tr></thead><tbody>${trigRows}</tbody></table>
    <h2 class="section-title">Cases by Current Status</h2>
    <p class="chart-caption">Figure 3: Emergency case progression status</p>
    <div class="chart-wrap">${renderVBarSvg(statusData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 3: Case count per current status</p>
    <table class="rt"><thead><tr><th>Status</th><th>Cases</th></tr></thead><tbody>${statusRows}</tbody></table>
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
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-size:.75rem">${esc(r.status)}</td>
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
      <h2 class="section-title" style="margin-top:0">Emergency Case Log${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 4: All emergency cases assigned to this doctor</p>
      <table class="rt" style="margin-bottom:1.5rem">
        <thead><tr><th>Time</th><th>Patient</th><th>Trigger</th><th>Severity</th><th>HR</th><th>SpO₂</th><th>Status</th></tr></thead>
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
// ─── fetchWithRetry ───────────────────────────────────────────────────────────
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
// ─── process one doctor ───────────────────────────────────────────────────────
async function processDoctor(supabase, doctorId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_doctor_emergency_case_log", {
    p_doctor_id: doctorId
  });
  if (rpcErr) {
    console.error(`[${doctorId}] RPC error:`, rpcErr.message);
    throw new Error(rpcErr.message);
  }
  if (!reportData) {
    console.warn(`[${doctorId}] No data`);
    return;
  }
  if (!reportData.summary?.total_cases || reportData.summary.total_cases === 0) {
    console.warn(`[${doctorId}] No emergency cases — skipping`);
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
      fileName: `doctor-emergency-log-${doctorId}.pdf`,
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
    console.error(`[${doctorId}] Api2Pdf ${api2pdfRes.status}:`, t);
    throw new Error(`Api2Pdf ${api2pdfRes.status}: ${t}`);
  }
  const { FileUrl, pdf } = await api2pdfRes.json();
  const pdfUrl = FileUrl ?? pdf;
  if (!pdfUrl) throw new Error("Api2Pdf returned no file URL");
  const dl = await fetch(pdfUrl);
  if (!dl.ok) throw new Error(`PDF download failed: ${dl.status}`);
  const pdfBinary = await dl.arrayBuffer();
  const filePath = `${REPORT_CONFIG.report_type}/${doctorId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error("Storage upload failed: " + storageErr.message);
  const fileUrl = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/system-reports/${filePath}`;
  const title = `${REPORT_CONFIG.title} — ${new Date().toLocaleDateString("en-GB")}`;
  const doctorName = reportData.summary.doctor_name ?? "Unknown Doctor";
  // fetch hospital_id for the doctor
  const { data: docMeta } = await supabase.from("doctors").select("hospital_id").eq("doctor_id", doctorId).single();
  const hospitalId = docMeta?.hospital_id ?? null;
  // system_reports — doctor row + optional hospital row
  await supabase.from("system_reports").insert([
    {
      generated_by: "system",
      recipient_role: "doctor",
      recipient_id: doctorId,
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
  await supabase.from("doctor_notifications").insert({
    doctor_id: doctorId,
    notification_type: "new_report",
    title: REPORT_CONFIG.title,
    message: "Your Emergency Case Log is ready. Tap to view.",
    reference_url: fileUrl,
    is_read: false
  });
  console.log(`[${doctorId}] Done ✓ — notified doctor`);
}
// ─── CORS + serve ─────────────────────────────────────────────────────────────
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
    const { data: doctors, error: dErr } = await supabase.from("doctors").select("doctor_id");
    if (dErr) throw new Error("Failed to fetch doctors: " + dErr.message);
    const list = doctors ?? [];
    console.log(`Dispatching ${list.length} doctors...`);
    const work = Promise.allSettled(list.map((d)=>processDoctor(supabase, d.doctor_id))).then((results)=>{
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
