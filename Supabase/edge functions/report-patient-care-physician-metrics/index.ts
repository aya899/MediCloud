import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "patient_care_physician_metrics",
  function_name: "report-patient-care-physician-metrics",
  generated_by: "system",
  title: "Patient Care & Physician Metrics"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG: horizontal grouped bar — patients vs care plans per doctor ──
function renderDoctorBarSvg(data) {
  const W = 540, padLeft = 130, padRight = 50, padTop = 8;
  const barH = 7, rowH = 20;
  const H = Math.max(60, data.length * rowH * 2 + padTop * 2);
  const maxVal = Math.max(1, ...data.flatMap((d)=>[
      d.patients || 0,
      d.care_plans || 0
    ]));
  const chartW = W - padLeft - padRight;
  let bars = "";
  data.forEach((d, i)=>{
    const yBase = padTop + i * rowH * 2;
    const wP = (d.patients || 0) / maxVal * chartW;
    const wC = (d.care_plans || 0) / maxVal * chartW;
    bars += `<text x="${padLeft - 6}" y="${yBase + barH + 2}" text-anchor="end" font-size="8" fill="#334155">${esc(d.label)}</text>`;
    bars += `<rect x="${padLeft}" y="${yBase}"          width="${wP.toFixed(1)}" height="${barH}" fill="#1f4e6e" rx="1"/>`;
    bars += `<text x="${(padLeft + wP + 3).toFixed(1)}" y="${yBase + barH - 1}" font-size="8" fill="#1f4e6e" font-weight="600">${d.patients}</text>`;
    bars += `<rect x="${padLeft}" y="${yBase + barH + 3}" width="${wC.toFixed(1)}" height="${barH}" fill="#8b5cf6" rx="1"/>`;
    bars += `<text x="${(padLeft + wC + 3).toFixed(1)}" y="${yBase + barH * 2 + 2}" font-size="8" fill="#8b5cf6" font-weight="600">${d.care_plans}</text>`;
  });
  const legend = `<rect x="${W - 140}" y="8"  width="8" height="8" fill="#1f4e6e"/><text x="${W - 128}" y="16" font-size="9" fill="#334155">Patients</text>` + `<rect x="${W - 140}" y="22" width="8" height="8" fill="#8b5cf6"/><text x="${W - 128}" y="30" font-size="9" fill="#334155">Care Plans</text>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${bars}${legend}</svg>`;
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
.kpi-grid{display:grid;grid-template-columns:repeat(5,1fr);gap:.6rem;margin-bottom:1.25rem}
.kpi-card{border-width:2px;border-style:solid;border-radius:.5rem;padding:.6rem;text-align:center}
.kpi-val{font-size:1.3rem;font-weight:700;margin:0}
.kpi-label{font-size:.65rem;color:#64748b;margin:4px 0 0}
.chart-wrap{display:flex;justify-content:center;margin-bottom:.75rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:6px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin:.75rem 0}
table.rt{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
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
function buildReportHtml(data) {
  const s = data.summary || {};
  const chartData = data.chart_data || [];
  const rows = data.rows || [];
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  const ROWS_PER_PAGE = 12;
  const ROWS_LAST_PAGE = 8;
  const chunks = (()=>{
    const total = rows.length;
    if (total <= ROWS_LAST_PAGE) return [
      rows
    ];
    const out = [];
    let i = 0;
    while(total - i > ROWS_LAST_PAGE){
      out.push(rows.slice(i, i + ROWS_PER_PAGE));
      i += ROWS_PER_PAGE;
    }
    out.push(rows.slice(i));
    return out;
  })();
  const TOTAL_PAGES = 1 + chunks.length;
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(v)}</span></div>`).join("");
  const kpis = `
    <div class="kpi-card" style="border-color:#1f4e6e"><p class="kpi-val" style="color:#1f4e6e">${esc(s.total_doctors ?? 0)}</p><p class="kpi-label">Doctors</p></div>
    <div class="kpi-card" style="border-color:#0d9488"><p class="kpi-val" style="color:#0d9488">${esc(s.total_patients ?? 0)}</p><p class="kpi-label">Patients</p></div>
    <div class="kpi-card" style="border-color:#8b5cf6"><p class="kpi-val" style="color:#8b5cf6">${esc(s.care_plans ?? 0)}</p><p class="kpi-label">Care Plans</p></div>
    <div class="kpi-card" style="border-color:#ef4444"><p class="kpi-val" style="color:#ef4444">${esc(s.emergencies ?? 0)}</p><p class="kpi-label">Emergencies</p></div>
    <div class="kpi-card" style="border-color:#f59e0b"><p class="kpi-val" style="color:#f59e0b">${esc(s.lab_results ?? 0)}</p><p class="kpi-label">Lab Results</p></div>`;
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(s.month)} &nbsp;|&nbsp; ${esc(data.metadata?.generated_at)} ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Monthly Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <div class="kpi-grid">${kpis}</div>
    <h2 class="section-title">Patients &amp; Care Plans per Doctor</h2>
    <p class="chart-caption">Figure 1: Patient load and care plan volume by physician</p>
    <div class="chart-wrap">${renderDoctorBarSvg(chartData)}</div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  const logPages = chunks.map((chunk, idx)=>{
    const pageNum = 2 + idx;
    const isLast = idx === chunks.length - 1;
    const rowsHtml = chunk.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
        <td class="left" style="border:1px solid #334155;padding:4px 4px 4px 8px;text-align:left">${esc(r.doctor)}</td>
        <td class="left" style="border:1px solid #334155;padding:4px 4px 4px 8px;text-align:left">${esc(r.specialty)}</td>
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-weight:700">${esc(r.patients)}</td>
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-weight:700">${esc(r.care_plans)}</td>
        <td style="border:1px solid #334155;padding:4px;text-align:center;font-weight:700;color:#ef4444">${esc(r.er_dispatches)}</td>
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
      <h2 class="section-title" style="margin-top:0">Physician Performance Detail${pageNum > 2 ? " (continued)" : ""}</h2>
      <p class="chart-caption">Table 1: Per-doctor metrics, sorted by patient count</p>
      <table class="rt" style="margin-bottom:1.5rem">
        <thead><tr><th>Doctor</th><th>Specialty</th><th>Patients</th><th>Care Plans</th><th>ER Dispatches</th></tr></thead>
        <tbody>${rowsHtml}</tbody>
      </table>
      ${commentsBlock}
      ${renderFooter(pageNum, TOTAL_PAGES, reportTitle)}
    </div>`;
  }).join("");
  return `<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><title>${esc(reportTitle)} — MediCloud</title><style>${STYLE}</style></head>
<body>${page1}${logPages}</body></html>`;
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
async function processHospital(supabase, hospitalId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_patient_care_physician_metrics", {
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
  if (!reportData.summary?.total_doctors || reportData.summary.total_doctors === 0) {
    console.warn(`[${hospitalId}] No doctors at this hospital — skipping`);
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
      fileName: `patient-care-physician-metrics-${hospitalId}.pdf`,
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
    message: "Your monthly Patient Care & Physician Metrics report is ready.",
    is_read: false
  });
  console.log(`[${hospitalId}] Done ✓`);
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
