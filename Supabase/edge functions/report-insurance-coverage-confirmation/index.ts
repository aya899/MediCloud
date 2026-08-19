import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
const REPORT_CONFIG = {
  report_type: "insurance_coverage_confirmation",
  function_name: "report-insurance-coverage-confirmation",
  generated_by: "system",
  title: "Insurance Coverage Confirmation"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
function badge(active, labels = [
  "Active",
  "Inactive"
]) {
  const text = active ? labels[0] : labels[1];
  const style = active ? "background:#ccfbf1;color:#0f766e" : "background:#fecaca;color:#7f1d1d";
  return `<span style="display:inline-block;padding:2px 10px;border-radius:999px;font-size:11px;font-weight:600;${style}">${esc(text)}</span>`;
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
p.report-sub{text-align:center;font-size:.75rem;color:#3b6b8b;margin:0 0 1.25rem}
h2.section-title{font-size:.875rem;font-weight:700;color:#1f4e6e;border-bottom:1px solid #e2e8f0;padding-bottom:4px;margin:8px 0 8px}
.status-banner{display:flex;justify-content:center;gap:1.5rem;margin-bottom:1.5rem}
table.rt{border-collapse:collapse;border:1px solid #334155;width:80%;margin:0 auto 1.5rem;font-size:.85rem}
table.rt td{border:1px solid #334155;padding:8px 12px}
table.rt td.field{background:#f0f9ff;font-weight:600;color:#1f4e6e;width:40%}
table.rt tr:nth-child(odd) td.field{background:#eef6fb}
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
  const rows = data.rows || [];
  const reportTitle = data.metadata?.report_title || REPORT_CONFIG.title;
  const TOTAL_PAGES = 1;
  const fieldRows = rows.map((r)=>`<tr><td class="field">${esc(r.field)}</td><td>${esc(r.value)}</td></tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(reportTitle)}</h1>
    <p class="report-sub">${esc(data.metadata?.generated_at)} | ${esc(data.metadata?.generated_time)}</p>

    <div class="status-banner">
      ${badge(s.is_active)}
      ${badge(s.is_verified, [
    "Verified",
    "Unverified"
  ])}
    </div>

    <h2 class="section-title">Coverage Details</h2>
    <table class="rt">${fieldRows}</table>

    <div style="margin-top:auto;padding-bottom:5rem">
      <h2 class="section-title">Comments</h2>
      <div class="comments-box"></div>
      <div class="sign-row">
        <div class="sign-label">Signature:<span class="sign-line"></span></div>
        <div class="sign-label">Generated: <span style="font-weight:700;color:#9ca3af;margin-left:8px;text-transform:uppercase">${esc(data.metadata?.generated_at)} ${esc(data.metadata?.generated_time)}</span></div>
      </div>
    </div>
    ${renderFooter(1, TOTAL_PAGES, reportTitle)}
  </div>`;
  return `<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><title>${esc(reportTitle)} — MediCloud</title><style>${STYLE}</style></head>
<body>${page1}</body></html>`;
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
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_insurance_coverage_confirmation", {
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
      fileName: `insurance-coverage-confirmation-${patientId}.pdf`,
      options: {
        printBackground: true,
        marginTop: "0in",
        marginBottom: "0in",
        marginLeft: "0in",
        marginRight: "0in",
        delay: 1200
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
  // recipient #1: patient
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
    message: "Your monthly Insurance Coverage Confirmation is ready.",
    is_read: false
  });
  // recipient #2: hospital (if patient is assigned to one)
  const { data: patientMeta } = await supabase.from("patients").select("assigned_hospital_id").eq("id", patientId).single();
  const hospitalId = patientMeta?.assigned_hospital_id ?? null;
  if (hospitalId) {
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
      message: `Insurance Coverage Confirmation for patient ${reportData.summary?.patient_name ?? patientId} is ready.`,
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
