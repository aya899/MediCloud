import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "lab_result_notification",
  function_name: "report-lab-result",
  generated_by: "system",
  title: "Lab Result Notification"
};
const CAT_COLORS = {
  Cardiac: "#ef4444",
  Blood: "#f59e0b",
  General: "#10b981"
};
const DEFAULT_COLOR = "#94a3b8";
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG: category pie chart ──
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
function renderCategoryPieSvg(chartData) {
  const W = 380, H = 200, cx = 120, cy = 95, r = 68;
  const total = chartData.reduce((a, x)=>a + (x.value || 0), 0);
  let slices = "";
  if (total > 0 && chartData.length === 1) {
    const color = CAT_COLORS[chartData[0].label] || DEFAULT_COLOR;
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${color}"/>`;
  } else if (total > 0) {
    let angle = 0;
    for (const s of chartData){
      const sweep = s.value / total * 360;
      const color = CAT_COLORS[s.label] || DEFAULT_COLOR;
      slices += `<path d="${pieSlicePath(cx, cy, r, angle, angle + sweep)}" fill="${color}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    }
  } else {
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${DEFAULT_COLOR}"/>`;
  }
  const legend = chartData.map((s, i)=>{
    const color = CAT_COLORS[s.label] || DEFAULT_COLOR;
    const pct = total > 0 ? (s.value / total * 100).toFixed(0) : "0";
    const y = 28 + i * 20;
    return `<rect x="255" y="${y - 9}" width="10" height="10" fill="${color}"/>` + `<text x="270" y="${y}" font-size="10" fill="#334155">${esc(s.label)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
}
// ── SVG: horizontal bar chart (per patient or per test) ──
function renderHorizontalBarSvg(data, color = "#1f4e6e") {
  const W = 540, padLeft = 140, padRight = 50, padTop = 8;
  const barH = 14, rowH = 24;
  const H = Math.max(60, data.length * rowH + padTop * 2);
  const maxVal = Math.max(1, ...data.map((d)=>d.count));
  const chartW = W - padLeft - padRight;
  let bars = "";
  data.forEach((d, i)=>{
    const y = padTop + i * rowH;
    const w = d.count / maxVal * chartW;
    bars += `<text x="${padLeft - 6}" y="${y + barH - 2}" text-anchor="end" font-size="9" fill="#334155">${esc(d.label)}</text>`;
    bars += `<rect x="${padLeft}" y="${y}" width="${w.toFixed(1)}" height="${barH}" fill="${color}" rx="2"/>`;
    bars += `<text x="${(padLeft + w + 4).toFixed(1)}" y="${y + barH - 2}" font-size="9" fill="${color}" font-weight="600">${d.count}</text>`;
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
.badge.Cardiac{background:#fecaca;color:#7f1d1d}
.badge.Blood{background:#fef3c7;color:#92400e}
.badge.General{background:#ccfbf1;color:#0f766e}
.badge.Other{background:#f1f5f9;color:#475569}
.page-footer{position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px}
.comments-box{border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;margin-bottom:1.5rem}
.sign-row{display:flex;justify-content:space-between;align-items:flex-end;padding:0 8px}
.sign-label{font-weight:700;color:#1f4e6e;font-size:.875rem}
.sign-line{display:inline-block;border-bottom:2px dashed #9ca3af;width:10rem;margin-left:8px}
`;
function catBadgeClass(cat) {
  return [
    "Cardiac",
    "Blood",
    "General"
  ].includes(cat) ? cat : "Other";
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
  const LOG_ROWS_PER_PAGE = 13;
  const LOG_ROWS_LAST_PAGE = 8;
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
  // ── Page 1: Summary + KPIs + Category Pie + Category Table ──
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = [
    {
      label: "Total",
      val: s.total_results ?? 0,
      color: "#1f4e6e"
    },
    {
      label: "Cardiac",
      val: s.cardiac ?? 0,
      color: "#ef4444"
    },
    {
      label: "Blood",
      val: s.blood ?? 0,
      color: "#f59e0b"
    },
    {
      label: "General",
      val: s.general ?? 0,
      color: "#10b981"
    }
  ].map((x)=>`<div class="kpi-card" style="border-color:${x.color}"><p class="kpi-val" style="color:${x.color}">${esc(x.val)}</p><p class="kpi-label">${x.label}</p></div>`).join("");
  const catTotal = chartData.reduce((a, x)=>a + (x.value || 0), 0);
  const catTableRows = chartData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td><span class="badge ${catBadgeClass(r.label)}">${esc(r.label)}</span></td><td class="strong">${esc(r.value)}</td><td>${catTotal > 0 ? (r.value / catTotal * 100).toFixed(1) + "%" : "—"}</td></tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Lab Results Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">Results by Category</h2>
    <p class="chart-caption">Figure 1: Lab result distribution by test category</p>
    <div class="chart-wrap">${renderCategoryPieSvg(chartData)}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 1: Results per category</p>
    <div class="chart-wrap"><table class="report-table narrow"><thead><tr><th>Category</th><th>Count</th><th>% of Total</th></tr></thead><tbody>${catTableRows}</tbody></table></div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Page 2: Per-patient bar + table + Per-test bar + table ──
  const patMap = {};
  rows.forEach((r)=>{
    patMap[r.patient] = (patMap[r.patient] || 0) + 1;
  });
  const patData = Object.entries(patMap).map(([label, count])=>({
      label,
      count: count
    })).sort((a, b)=>b.count - a.count);
  const testMap = {};
  rows.forEach((r)=>{
    testMap[r.test] = (testMap[r.test] || 0) + 1;
  });
  const testData = Object.entries(testMap).map(([label, count])=>({
      label,
      count: count
    })).sort((a, b)=>b.count - a.count);
  const patTableRows = patData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td class="left">${esc(r.label)}</td><td class="strong">${esc(r.count)}</td></tr>`).join("");
  const testTableRows = testData.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td class="left">${esc(r.label)}</td><td class="strong">${esc(r.count)}</td></tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title">Results per Patient</h2>
    <p class="chart-caption">Figure 2: Number of lab results per patient</p>
    <div class="chart-wrap">${renderHorizontalBarSvg(patData, "#1f4e6e")}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 2: Result count per patient</p>
    <table class="report-table" style="margin-bottom:1.5rem"><thead><tr><th>Patient</th><th>Results</th></tr></thead><tbody>${patTableRows}</tbody></table>
    <h2 class="section-title">Results by Test Type</h2>
    <p class="chart-caption">Figure 3: Number of results per test name</p>
    <div class="chart-wrap">${renderHorizontalBarSvg(testData, "#3b6b8b")}</div>
    <hr class="sep"/>
    <p class="chart-caption">Table 3: Result count per test type</p>
    <table class="report-table"><thead><tr><th>Test Name</th><th>Count</th></tr></thead><tbody>${testTableRows}</tbody></table>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  // ── Log pages ──
  const logPages = logChunks.map((chunk, idx)=>{
    const pageNum = 3 + idx;
    const isLast = idx === logChunks.length - 1;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}"><td>${esc(r.time)}</td><td class="left">${esc(r.patient)}</td><td class="left">${esc(r.test)}</td><td><span class="badge ${catBadgeClass(r.category)}">${esc(r.category)}</span></td><td>${esc(r.unit)}</td><td class="left">${esc(r.hospital)}</td></tr>`).join("");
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
      <h2 class="section-title">Lab Result Detail${pageNum > 3 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 4: All lab results for this doctor</p>
      <table class="report-table" style="margin-bottom:2rem"><thead><tr><th>Date</th><th>Patient</th><th>Test</th><th>Category</th><th>Unit</th><th>Hospital</th></tr></thead><tbody>${rowsHtml}</tbody></table>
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
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_lab_result_daily", {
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
  if (!reportData.summary?.total_results || reportData.summary.total_results === 0) {
    console.warn(`[${doctorId}] No lab results in last 24h — skipping`);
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
      fileName: `lab-result-${doctorId}.pdf`,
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
  await supabase.from("system_reports").insert({
    generated_by: REPORT_CONFIG.generated_by,
    recipient_role: "doctor",
    recipient_id: doctorId,
    report_type: REPORT_CONFIG.report_type,
    title,
    file_url: fileUrl,
    is_read: false
  });
  await supabase.from("doctor_notifications").insert({
    doctor_id: doctorId,
    notification_type: "new_report",
    title: REPORT_CONFIG.title,
    message: `${reportData.summary.total_results} new lab result(s) uploaded yesterday.`,
    reference_url: fileUrl,
    is_read: false
  });
  const patientIds = [
    ...new Set((reportData.rows ?? []).map((r)=>r.patient_id).filter(Boolean))
  ];
  for (const pid of patientIds){
    await supabase.from("patient_notifications").insert({
      patient_id: pid,
      notification_type: "new_report",
      message: "A new lab result has been uploaded for you. Your doctor has been notified.",
      is_read: false
    });
  }
  console.log(`[${doctorId}] Done ✓ — ${patientIds.length} patient(s) notified`);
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
