import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
import nodemailer from "npm:nodemailer@6.9.13";
const REPORT_CONFIG = {
  report_type: "doctor_activity_audit_log",
  function_name: "report-doctor-activity-audit-log",
  generated_by: "system",
  title: "Doctor Activity Audit Log"
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
// ── SVG bar chart for weekly chart_data (care_plans vs emergencies) ──
function renderWeeklyTrendSvg(chartData) {
  if (!chartData || chartData.length === 0) {
    return `<svg width="480" height="160"><text x="240" y="80" text-anchor="middle" font-size="12" fill="#94a3b8">No weekly data</text></svg>`;
  }
  const W = 500, H = 180, padL = 36, padR = 20, padT = 14, padB = 30;
  const chartW = W - padL - padR, chartH = H - padT - padB;
  const maxVal = Math.max(1, ...chartData.map((d)=>Math.max(d.care_plans || 0, d.emergencies || 0)));
  const gap = chartW / chartData.length;
  const barW = Math.min(18, gap / 3);
  let bars = "";
  chartData.forEach((d, i)=>{
    const xBase = padL + i * gap + gap / 2;
    const hCp = (d.care_plans || 0) / maxVal * chartH;
    const hEm = (d.emergencies || 0) / maxVal * chartH;
    bars += `<rect x="${(xBase - barW - 2).toFixed(1)}" y="${(padT + chartH - hCp).toFixed(1)}" width="${barW}" height="${hCp.toFixed(1)}" fill="#3b82f6" rx="2"/>`;
    bars += `<rect x="${(xBase + 2).toFixed(1)}" y="${(padT + chartH - hEm).toFixed(1)}" width="${barW}" height="${hEm.toFixed(1)}" fill="#ef4444" rx="2"/>`;
    bars += `<text x="${xBase.toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="8" fill="#64748b">${esc(d.label)}</text>`;
  });
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    <line x1="${padL}" y1="${padT + chartH}" x2="${W - padR}" y2="${padT + chartH}" stroke="#e2e8f0"/>
    ${bars}
    <rect x="${W - 160}" y="6" width="9" height="9" fill="#3b82f6"/><text x="${W - 147}" y="14" font-size="8" fill="#334155">Care Plans</text>
    <rect x="${W - 70}" y="6" width="9" height="9" fill="#ef4444"/><text x="${W - 57}" y="14" font-size="8" fill="#334155">Emergencies</text>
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
.kpi-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:.75rem;margin-bottom:1.25rem}
.kpi-card{border-width:2px;border-style:solid;border-radius:.5rem;padding:.75rem;text-align:center}
.kpi-val{font-size:1.75rem;font-weight:700;margin:0}
.kpi-label{font-size:.75rem;color:#64748b;margin:4px 0 0}
.chart-wrap{display:flex;justify-content:center;margin-bottom:1rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:8px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin-bottom:1rem}
table.report-table{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%}
table.report-table th{border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-weight:500;text-align:center}
table.report-table td{border:1px solid #334155;padding:4px 4px;text-align:center}
table.report-table td.left{text-align:left;padding-left:8px}
table.report-table tr.alt{background:#f0f9ff}
.badge{display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600}
.badge.Privacy{background:#dbeafe;color:#1e40af}
.badge.Clinical{background:#dcfce7;color:#15803d}
.badge.Diagnostic{background:#fef9c3;color:#854d0e}
.badge.Emergency{background:#fecaca;color:#7f1d1d}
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
function renderFooter(n, total) {
  return `<div class="page-footer"><span>Page ${n} of ${total}</span><span>MediCloud — Doctor Activity Audit Log</span></div>`;
}
function badgeClass(cat) {
  return [
    "Privacy",
    "Clinical",
    "Diagnostic",
    "Emergency"
  ].includes(cat) ? cat : "Privacy";
}
function buildReportHtml(data, generatedAt, generatedTime) {
  const s = data.summary || {};
  const chartData = data.chart_data || [];
  const rows = data.rows || [];
  const TOTAL_PAGES = 1;
  const kpis = [
    {
      label: "EHR Accesses",
      val: s.ehr_accesses ?? 0,
      color: "#1e40af"
    },
    {
      label: "Care Plans Issued",
      val: s.care_plans_issued ?? 0,
      color: "#15803d"
    },
    {
      label: "ER Dispatches",
      val: s.er_dispatches ?? 0,
      color: "#dc2626"
    }
  ].map((k)=>`<div class="kpi-card" style="border-color:${k.color}"><p class="kpi-val" style="color:${k.color}">${esc(k.val)}</p><p class="kpi-label">${esc(k.label)}</p></div>`).join("");
  const rowsHtml = rows.map((r, i)=>`<tr class="${i % 2 === 1 ? "alt" : ""}">
      <td class="left">${esc(r.action)}</td>
      <td><span class="badge ${badgeClass(r.category)}">${esc(r.category)}</span></td>
      <td class="strong">${esc(r.count)}</td>
    </tr>`).join("");
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>${esc(REPORT_CONFIG.title)} - MediCloud</title>
<style>${STYLE}</style>
</head>
<body>
<div class="page-box">
  ${renderHeader()}
  <h1 class="report-title">${esc(REPORT_CONFIG.title)}</h1>
  <p class="report-sub">${esc(s.doctor_name)} — ${esc(s.specialization)} | ${esc(s.month)} | Generated ${esc(generatedAt)} ${esc(generatedTime)}</p>

  <h2 class="section-title">Monthly Activity Summary</h2>
  <div class="kpi-grid">${kpis}</div>

  <h2 class="section-title">Weekly Activity Trend</h2>
  <p class="chart-caption">Figure 1: Care plans issued vs. emergency dispatches, by week</p>
  <div class="chart-wrap">${renderWeeklyTrendSvg(chartData)}</div>
  <hr class="sep"/>

  <h2 class="section-title">Action Breakdown</h2>
  <p class="chart-caption">Table 1: Logged actions by category for this reporting period</p>
  <table class="report-table"><thead><tr><th>Action Type</th><th>Category</th><th>Count</th></tr></thead><tbody>${rowsHtml || `<tr><td colspan="3" style="color:#94a3b8;font-style:italic">No actions recorded this month.</td></tr>`}</tbody></table>

  <div style="margin-top:auto;padding-bottom:1rem">
    <h2 class="section-title">Comments</h2>
    <div class="comments-box"></div>
    <div class="sign-row">
      <div class="sign-label">Reviewed by:<span class="sign-line"></span></div>
    </div>
  </div>

  ${renderFooter(1, TOTAL_PAGES)}
</div>
</body>
</html>`;
}
// ── Retry/backoff for Api2Pdf transient errors ──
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
// ── Concurrency-capped batch runner ──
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
// ── Process a single doctor: generate PDF, save to storage, notify in-app ──
async function processDoctor(supabase, doctorId, generatedAt, generatedTime) {
  const { data: reportData, error: rpcErr } = await supabase.rpc("get_doctor_activity_audit", {
    p_doctor_id: doctorId
  });
  if (rpcErr) {
    console.error(`[${doctorId}] RPC error:`, rpcErr.message);
    throw new Error(`RPC error: ${rpcErr.message}`);
  }
  if (!reportData || !reportData.summary) {
    console.warn(`[${doctorId}] No report data returned — skipping`);
    return null;
  }
  const s = reportData.summary;
  const totalActions = (s.ehr_accesses ?? 0) + (s.care_plans_issued ?? 0) + (s.er_dispatches ?? 0);
  if (totalActions === 0) {
    console.log(`[${doctorId}] No activity this month — skipping`);
    return null;
  }
  const html = buildReportHtml(reportData, generatedAt, generatedTime);
  const api2pdfKey = Deno.env.get("API2PDF_KEY1") || Deno.env.get("API2PDF_KEY");
  if (!api2pdfKey) throw new Error("API2PDF_KEY1 / API2PDF_KEY env var is not set");
  const api2pdfRes = await fetchWithRetry("https://v2.api2pdf.com/chrome/html", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": api2pdfKey
    },
    body: JSON.stringify({
      html,
      inlinePdf: true,
      fileName: `doctor-activity-audit-${doctorId}.pdf`,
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
  // ── Storage only ──
  const filePath = `${REPORT_CONFIG.report_type}/${doctorId}/${Date.now()}.pdf`;
  const { error: storageErr } = await supabase.storage.from("system-reports").upload(filePath, pdfBinary, {
    contentType: "application/pdf",
    upsert: true
  });
  if (storageErr) throw new Error(`Storage upload failed: ${storageErr.message}`);
  const fileUrl = `${Deno.env.get("SUPABASE_URL")}/storage/v1/object/public/system-reports/${filePath}`;
  const title = `${REPORT_CONFIG.title} — ${s.month ?? generatedAt}`;
  // ── 1. system_reports row (recipient_role: doctor) ──
  await supabase.from("system_reports").insert([
    {
      generated_by: "system",
      recipient_role: "doctor",
      recipient_id: doctorId,
      report_type: REPORT_CONFIG.report_type,
      title,
      file_url: fileUrl,
      is_read: false
    }
  ]);
  // ── 2. In-app notification → the doctor ──
  await supabase.from("doctor_notifications").insert({
    doctor_id: doctorId,
    notification_type: "new_report",
    title: REPORT_CONFIG.title,
    message: `Your ${s.month ?? "monthly"} Activity Audit Log is ready. Tap to view.`,
    is_read: false
  });
  console.log(`[${doctorId}] Done ✓ — PDF stored, doctor notified in-app`);
  return {
    doctorId,
    doctorName: s.doctor_name ?? "Unknown Doctor",
    specialization: s.specialization ?? "General",
    ehrAccesses: s.ehr_accesses ?? 0,
    carePlansIssued: s.care_plans_issued ?? 0,
    erDispatches: s.er_dispatches ?? 0,
    fileUrl
  };
}
// ── Build + send ONE consolidated rollup email to the Doctors' Syndicate ──
async function sendSyndicateRollupEmail(rollups, generatedAt, generatedTime, period) {
  const SMTP_HOST = Deno.env.get("SMTP_HOST") || "smtp.gmail.com";
  const SMTP_PORT = parseInt(Deno.env.get("SMTP_PORT") || "465");
  const SMTP_USER = Deno.env.get("SMTP_USER") || "";
  const SMTP_PASS = Deno.env.get("SMTP_PASS") || "";
  const EMAIL_FROM = Deno.env.get("SMTP_FROM") || `"MediCloud Reports" <${SMTP_USER}>`;
  const SYNDICATE_EMAIL = "info@ems.org.eg";
  const MY_EMAIL = "aya96605@gmail.com";
  if (!SMTP_USER || !SMTP_PASS) {
    console.warn("SMTP not configured — skipping syndicate rollup email");
    return false;
  }
  const totalDoctors = rollups.length;
  const totalEhr = rollups.reduce((a, r)=>a + r.ehrAccesses, 0);
  const totalCarePlan = rollups.reduce((a, r)=>a + r.carePlansIssued, 0);
  const totalEr = rollups.reduce((a, r)=>a + r.erDispatches, 0);
  const rowsHtml = rollups.map((r)=>`
    <tr>
      <td style="padding:6px 10px;border-bottom:1px solid #f1f5f9">${esc(r.doctorName)}</td>
      <td style="padding:6px 10px;border-bottom:1px solid #f1f5f9">${esc(r.specialization)}</td>
      <td style="padding:6px 10px;border-bottom:1px solid #f1f5f9;text-align:center">${r.ehrAccesses}</td>
      <td style="padding:6px 10px;border-bottom:1px solid #f1f5f9;text-align:center">${r.carePlansIssued}</td>
      <td style="padding:6px 10px;border-bottom:1px solid #f1f5f9;text-align:center">${r.erDispatches}</td>
      <td style="padding:6px 10px;border-bottom:1px solid #f1f5f9"><a href="${r.fileUrl}" style="color:#1f4e6e">View PDF</a></td>
    </tr>`).join("");
  const emailHtml = `
<div style="font-family:'Helvetica Neue',Helvetica,Arial,sans-serif;color:#333;max-width:680px;margin:auto;border:1px solid #e2e8f0;border-radius:16px;overflow:hidden">
  <div style="background:#1f4e6e;padding:28px 20px;text-align:center;color:white">
    <h1 style="margin:0;font-size:22px">Doctor Activity Audit Log</h1>
    <p style="margin:8px 0 0;font-size:14px;opacity:.9">Monthly Compliance Rollup — ${esc(period)}</p>
  </div>
  <div style="padding:24px 28px 8px">
    <p style="font-size:17px;margin:0">Dear <strong>Doctors' Syndicate</strong>,</p>
    <p style="color:#666;line-height:1.6;margin-top:8px">
      Attached is the consolidated <strong>Doctor Activity Audit Log</strong> for <strong>${esc(period)}</strong>,
      covering ${totalDoctors} physician(s) with recorded activity this period.
    </p>
  </div>
  <div style="padding:0 28px 20px;display:flex;gap:12px;flex-wrap:wrap">
    <div style="flex:1;min-width:100px;background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:14px;text-align:center">
      <p style="margin:0;font-size:11px;color:#94a3b8;text-transform:uppercase;font-weight:600">Doctors</p>
      <p style="margin:6px 0 0;font-size:20px;font-weight:700;color:#1f4e6e">${totalDoctors}</p>
    </div>
    <div style="flex:1;min-width:100px;background:#eff6ff;border:1px solid #bfdbfe;border-radius:10px;padding:14px;text-align:center">
      <p style="margin:0;font-size:11px;color:#94a3b8;text-transform:uppercase;font-weight:600">EHR Accesses</p>
      <p style="margin:6px 0 0;font-size:20px;font-weight:700;color:#1e40af">${totalEhr}</p>
    </div>
    <div style="flex:1;min-width:100px;background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;padding:14px;text-align:center">
      <p style="margin:0;font-size:11px;color:#94a3b8;text-transform:uppercase;font-weight:600">Care Plans</p>
      <p style="margin:6px 0 0;font-size:20px;font-weight:700;color:#15803d">${totalCarePlan}</p>
    </div>
    <div style="flex:1;min-width:100px;background:#fff1f1;border:1px solid #fecaca;border-radius:10px;padding:14px;text-align:center">
      <p style="margin:0;font-size:11px;color:#94a3b8;text-transform:uppercase;font-weight:600">ER Dispatches</p>
      <p style="margin:6px 0 0;font-size:20px;font-weight:700;color:#dc2626">${totalEr}</p>
    </div>
  </div>
  <div style="padding:0 28px 24px">
    <table style="width:100%;border-collapse:collapse;font-size:13px">
      <thead>
        <tr style="background:#1f4e6e;color:white">
          <th style="padding:8px 10px;text-align:left">Doctor</th>
          <th style="padding:8px 10px;text-align:left">Specialization</th>
          <th style="padding:8px 10px">EHR</th>
          <th style="padding:8px 10px">Care Plans</th>
          <th style="padding:8px 10px">ER</th>
          <th style="padding:8px 10px">Report</th>
        </tr>
      </thead>
      <tbody>${rowsHtml}</tbody>
    </table>
  </div>
  <div style="background:#f8fafc;padding:16px 28px;border-top:1px solid #e2e8f0;text-align:center">
    <p style="margin:0;font-size:12px;color:#94a3b8">
      Generated on ${esc(generatedAt)} at ${esc(generatedTime)} (Cairo Time)<br/>
      MediCloud Patient Monitoring System
    </p>
  </div>
</div>`;
  const transporter = nodemailer.createTransport({
    host: SMTP_HOST,
    port: SMTP_PORT,
    secure: SMTP_PORT === 465,
    auth: {
      user: SMTP_USER,
      pass: SMTP_PASS
    }
  });
  await transporter.sendMail({
    from: EMAIL_FROM,
    to: MY_EMAIL,
    subject: `[To: ${SYNDICATE_EMAIL}] Doctor Activity Audit Log — Monthly Rollup (${period})`,
    html: emailHtml
  });
  console.log(`Syndicate rollup email sent → ${MY_EMAIL} (for ${SYNDICATE_EMAIL}), ${rollups.length} doctors included`);
  return true;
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
    const generatedAt = new Date().toLocaleDateString("en-GB", {
      timeZone: "Africa/Cairo"
    });
    const generatedTime = new Date().toLocaleTimeString("en-US", {
      timeZone: "Africa/Cairo",
      hour: "2-digit",
      minute: "2-digit",
      hour12: true
    });
    const period = new Date().toLocaleDateString("en-US", {
      timeZone: "Africa/Cairo",
      month: "long",
      year: "numeric"
    });
    // ── Single-doctor mode: in-app notification only, no syndicate email (manual trigger) ──
    if (doctor_id) {
      const result = await processDoctor(supabase, doctor_id, generatedAt, generatedTime);
      return new Response(JSON.stringify({
        ok: true,
        doctor_id,
        processed: !!result
      }), {
        status: 200
      });
    }
    // ── Batch mode: all active doctors ──
    const { data: doctors, error: dErr } = await supabase.from("doctors").select("doctor_id").eq("status", "active");
    if (dErr) throw new Error("Failed to fetch doctors: " + dErr.message);
    const list = doctors ?? [];
    console.log(`Dispatching ${list.length} doctors (max 2 concurrent)...`);
    const DOCTOR_CONCURRENCY = 2;
    const work = mapWithConcurrency(list, DOCTOR_CONCURRENCY, (d)=>processDoctor(supabase, d.doctor_id, generatedAt, generatedTime)).then(async (results)=>{
      const rollups = results.filter((r)=>r.status === "fulfilled" && r.value !== null).map((r)=>r.value);
      const failed = list.map((d, i)=>({
          id: d.doctor_id,
          result: results[i]
        })).filter((x)=>x.result.status === "rejected");
      console.log(`Batch complete — success: ${rollups.length}, skipped/empty: ${results.length - rollups.length - failed.length}, failed: ${failed.length}`);
      if (failed.length) console.error("Failed doctor IDs:", failed.map((f)=>f.id).join(", "));
      // ── Send ONE consolidated email to the Syndicate after the whole batch finishes ──
      if (rollups.length > 0) {
        await sendSyndicateRollupEmail(rollups, generatedAt, generatedTime, period);
      } else {
        console.log("No doctors had activity this period — skipping syndicate email");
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
        ...corsHeaders,
        "Content-Type": "application/json"
      }
    });
  }
});
