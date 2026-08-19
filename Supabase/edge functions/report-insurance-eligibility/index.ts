import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "insurance_eligibility_report",
  function_name: "report-insurance-eligibility",
  generated_by: "system",
  title: "Insurance Eligibility Report"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
function fmtMoney(v) {
  const n = Number(v);
  if (isNaN(n)) return "—";
  return n.toLocaleString("en-US", {
    style: "currency",
    currency: "EGP",
    maximumFractionDigits: 0
  });
}
const BADGE_STYLES = {
  Approved: "background:#ccfbf1;color:#0f766e",
  Pending: "background:#fef3c7;color:#92400e",
  Rejected: "background:#fecaca;color:#7f1d1d"
};
function badge(text) {
  const s = BADGE_STYLES[text] ?? "background:#f1f5f9;color:#475569";
  return `<span style="display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600;${s}">${esc(text)}</span>`;
}
// ── SVG: pie — claims by approval status ──
function renderPieSvg(items, W = 380, H = 160, cx = 130, cy = 75, r = 62) {
  const colors = {
    Approved: "#10b981",
    Pending: "#f59e0b",
    Rejected: "#ef4444"
  };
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
    slices = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${colors[items[0].label] ?? "#94a3b8"}"/>`;
  } else {
    let angle = 0;
    items.forEach((it)=>{
      const sweep = it.value / total * 360;
      slices += `<path d="${arcPath(angle, angle + sweep)}" fill="${colors[it.label] ?? "#94a3b8"}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    });
  }
  const legend = items.map((it, i)=>{
    const pct = total > 0 ? (it.value / total * 100).toFixed(0) : "0";
    const y = 18 + i * 18;
    return `<rect x="${cx + r + 16}" y="${y - 8}" width="8" height="8" fill="${colors[it.label] ?? "#94a3b8"}"/>` + `<text x="${cx + r + 28}" y="${y}" font-size="9" fill="#334155">${esc(it.label)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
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
.chart-wrap{display:flex;justify-content:center;margin-bottom:.75rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:6px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin:.75rem 0}
table.rt{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
table.rt th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;font-size:.75rem;text-align:center}
table.rt td{border:1px solid #334155;padding:4px;font-size:.75rem;text-align:center}
table.rt td.left{text-align:left;padding-left:8px}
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
  const TOTAL_PAGES = 2;
  const summaryRows = Object.entries(s).map(([k, v])=>`<div class="summary-row"><span class="summary-label">${esc(k.replace(/_/g, " "))}</span><span class="summary-value">${esc(k === "is_active" ? v ? "Yes" : "No" : v)}</span></div>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>
    <h2 class="section-title">Coverage Summary</h2>
    <div class="summary-grid">${summaryRows}</div>
    <h2 class="section-title">Claims by Status (Last 12 Months)</h2>
    <p class="chart-caption">Figure 1: Distribution of claim approval outcomes</p>
    <div class="chart-wrap">${renderPieSvg(chartData)}</div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  const rowsHtml = rows.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td style="border:1px solid #334155;padding:4px;text-align:center">${esc(r.date)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center;font-weight:700">${fmtMoney(r.amount)}</td>
      <td style="border:1px solid #334155;padding:4px;text-align:center">${badge(r.status)}</td>
      <td class="left" style="border:1px solid #334155;padding:4px 4px 4px 8px;text-align:left">${esc(r.reason)}</td>
    </tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="section-title" style="margin-top:0">Claims History</h2>
    <p class="chart-caption">Table 1: Last 12 insurance claims</p>
    <table class="rt" style="margin-bottom:1.5rem"><thead><tr><th>Date</th><th>Amount</th><th>Status</th><th>Reason</th></tr></thead><tbody>${rowsHtml}</tbody></table>
    <div style="margin-top:auto;padding-bottom:5rem">
      <h2 class="section-title">Comments</h2>
      <div class="comments-box"></div>
      <div class="sign-row">
        <div class="sign-label">Signature:<span class="sign-line"></span></div>
        <div class="sign-label">Generated: <span style="font-weight:700;color:#9ca3af;margin-left:8px;text-transform:uppercase">${esc(data.metadata?.generated_at)} ${esc(data.metadata?.generated_time)}</span></div>
      </div>
    </div>
    ${renderFooter(2, TOTAL_PAGES, reportTitle)}
  </div>`;
  return `<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><title>${esc(reportTitle)} — MediCloud</title><style>${STYLE}</style></head>
<body>${page1}${page2}</body></html>`;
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
async function processPatient(supabase, patientId) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_insurance_eligibility", {
    p_patient_id: patientId
  });
  if (rpcErr) {
    console.error(`[${patientId}] RPC error:`, rpcErr.message);
    throw new Error(rpcErr.message);
  }
  if (!reportData) {
    console.warn(`[${patientId}] No active insurance coverage — skipping`);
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
      fileName: `insurance-eligibility-${patientId}.pdf`,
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
    console.error(`[${patientId}] Api2Pdf ${api2pdfRes.status}:`, t);
    throw new Error(`Api2Pdf ${api2pdfRes.status}: ${t}`);
  }
  const { FileUrl, pdf } = await api2pdfRes.json();
  const pdfUrl = FileUrl ?? pdf;
  if (!pdfUrl) throw new Error("Api2Pdf returned no file URL");
  const dl = await fetch(pdfUrl);
  if (!dl.ok) throw new Error(`PDF download failed: ${dl.status}`);
  const pdfBinary = await dl.arrayBuffer();
  const filePath = `${REPORT_CONFIG.report_type}/${patientId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error("Storage upload failed: " + storageErr.message);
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
    message: "Your monthly Insurance Eligibility Report is ready.",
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
    const { data: patients, error: pErr } = await supabase.from("patient_insurance_coverage").select("patient_id").eq("is_active", true);
    if (pErr) throw new Error("Failed to fetch insured patients: " + pErr.message);
    const list = patients ?? [];
    console.log(`Dispatching ${list.length} patients with active insurance...`);
    const work = Promise.allSettled(list.map((p)=>processPatient(supabase, p.patient_id))).then((results)=>{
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
