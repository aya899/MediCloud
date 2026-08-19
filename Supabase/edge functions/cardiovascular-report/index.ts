import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
import nodemailer from "npm:nodemailer@6.9.13";
import { Buffer } from "node:buffer";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
function buildHtml(data) {
  const meta = data.metadata || {};
  const p1 = data.page_1 || {};
  const p2 = data.page_2 || {};
  const p3 = data.page_3 || {};
  const stats = p1.summary_stats || {};
  const funnel = p1.risk_funnel || [];
  const riskChanges = p1.risk_level_changes || [];
  const conditions = p2.conditions || [];
  const emergencyByType = p2.emergency_by_type || [];
  const riskTrend = p2.risk_score_trend || [];
  const monthlyEmergency = p2.monthly_emergency || [];
  const screening = p3.screening_compliance || [];
  const costAnalysis = p3.cost_analysis || {};
  const monthlyCosts = costAnalysis.monthly || [];
  const recommendations = p3.recommendations || [];
  const polarLabels = emergencyByType.map((e)=>e.type || 'Unknown');
  const polarData = emergencyByType.map((e)=>e.count || 0);
  const polarColors = [
    'rgba(198,40,40,0.7)',
    'rgba(25,118,210,0.65)',
    'rgba(239,108,0,0.65)',
    'rgba(21,68,98,0.6)',
    'rgba(148,163,184,0.5)'
  ];
  const trendLabels = riskTrend.map((t)=>t.quarter);
  const trendData = riskTrend.map((t)=>t.score);
  const costMonths = monthlyCosts.map((c)=>c.month);
  const costEmergency = monthlyCosts.map((c)=>Math.round((c.emergency || 0) / 1000));
  const costRoutine = monthlyCosts.map((c)=>Math.round((c.routine || 0) / 1000));
  const costPrevention = monthlyCosts.map((c)=>Math.round((c.prevention || 0) / 1000));
  const totalEmergencyCost = monthlyCosts.reduce((s, c)=>s + (c.emergency || 0), 0);
  const totalRoutineCost = monthlyCosts.reduce((s, c)=>s + (c.routine || 0), 0);
  const totalPreventionCost = monthlyCosts.reduce((s, c)=>s + (c.prevention || 0), 0);
  const grandTotal = totalEmergencyCost + totalRoutineCost + totalPreventionCost;
  const totalMonthlyEmergencies = monthlyEmergency.reduce((s, m)=>s + (m.total_emergencies || 0), 0);
  const totalAdmissions = monthlyEmergency.reduce((s, m)=>s + (m.admissions || 0), 0);
  const totalFatalities = monthlyEmergency.reduce((s, m)=>s + (m.fatalities || 0), 0);
  const avgResponseAll = monthlyEmergency.length > 0 ? (monthlyEmergency.reduce((s, m)=>s + (m.avg_response_time || 0), 0) / monthlyEmergency.length).toFixed(1) : '0';
  const overallSurvival = totalMonthlyEmergencies > 0 ? ((totalMonthlyEmergencies - totalFatalities) / totalMonthlyEmergencies * 100).toFixed(1) : '100';
  const netColor = (n)=>n > 0 ? '#e53935' : n < 0 ? '#43a047' : '#64748b';
  const levelColor = {
    'Low': '#43a047',
    'Moderate': '#F9A825',
    'High': '#EF6C00',
    'Critical': '#C62828'
  };
  const ring = (pct, color)=>{
    const circumference = 2 * Math.PI * 28;
    const dash = pct / 100 * circumference;
    return `<svg width="72" height="72" viewBox="0 0 72 72">
      <circle cx="36" cy="36" r="28" fill="none" stroke="#e2e8f0" stroke-width="6"/>
      <circle cx="36" cy="36" r="28" fill="none" stroke="${color}" stroke-width="6"
        stroke-dasharray="${dash.toFixed(0)}" stroke-dashoffset="0" stroke-linecap="round" transform="rotate(-90 36 36)"/>
      <text x="36" y="40" text-anchor="middle" font-family="Google Sans" font-size="15" font-weight="900" fill="#154462">${pct}%</text>
    </svg>`;
  };
  // ── Polar/radial bar chart for emergency-by-type (SVG) ──
  function renderPolarBarSvg() {
    const W = 380, H = 240, cx = 190, cy = 130, rMax = 95;
    const maxVal = Math.max(1, ...polarData);
    const n = polarLabels.length || 1;
    const angleStep = 2 * Math.PI / n;
    let bars = "";
    polarLabels.forEach((label, i)=>{
      const val = polarData[i] || 0;
      const r = val / maxVal * rMax;
      const a0 = i * angleStep - Math.PI / 2;
      const a1 = (i + 1) * angleStep - Math.PI / 2 - 0.06;
      const x0 = cx + r * Math.cos(a0), y0 = cy + r * Math.sin(a0);
      const x1 = cx + r * Math.cos(a1), y1 = cy + r * Math.sin(a1);
      const large = a1 - a0 > Math.PI ? 1 : 0;
      bars += `<path d="M ${cx} ${cy} L ${x0.toFixed(1)} ${y0.toFixed(1)} A ${r.toFixed(1)} ${r.toFixed(1)} 0 ${large} 1 ${x1.toFixed(1)} ${y1.toFixed(1)} Z" fill="${polarColors[i % polarColors.length]}" stroke="white" stroke-width="1.5"/>`;
      const labelAngle = (a0 + a1) / 2;
      const lx = cx + (rMax + 22) * Math.cos(labelAngle), ly = cy + (rMax + 22) * Math.sin(labelAngle);
      bars += `<text x="${lx.toFixed(1)}" y="${ly.toFixed(1)}" text-anchor="middle" font-size="9" fill="#334155">${esc(label)} (${val})</text>`;
    });
    for(let g = 1; g <= 3; g++){
      bars += `<circle cx="${cx}" cy="${cy}" r="${(rMax / 3 * g).toFixed(1)}" fill="none" stroke="#e2e8f0" stroke-width="1"/>`;
    }
    return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${bars}</svg>`;
  }
  // ── Risk score trend line chart (SVG) ──
  function renderTrendLineSvg() {
    const W = 480, H = 180, padL = 40, padR = 20, padT = 16, padB = 28;
    const chartW = W - padL - padR, chartH = H - padT - padB;
    const maxV = Math.max(10, ...trendData), minV = Math.min(0, ...trendData);
    const range = maxV - minV || 1;
    const stepX = trendLabels.length > 1 ? chartW / (trendLabels.length - 1) : 0;
    const pts = trendData.map((v, i)=>{
      const x = padL + i * stepX;
      const y = padT + chartH - (v - minV) / range * chartH;
      return `${x.toFixed(1)},${y.toFixed(1)}`;
    });
    const path = pts.length > 0 ? `M ${pts.join(" L ")}` : "";
    const dots = trendData.map((v, i)=>{
      const x = padL + i * stepX;
      const y = padT + chartH - (v - minV) / range * chartH;
      return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="3.5" fill="#1f4e6e"/>
                <text x="${x.toFixed(1)}" y="${(y - 8).toFixed(1)}" text-anchor="middle" font-size="9" fill="#1f4e6e" font-weight="700">${v}</text>
                <text x="${x.toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="9" fill="#64748b">${esc(trendLabels[i])}</text>`;
    }).join("");
    return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
        <line x1="${padL}" y1="${padT + chartH}" x2="${W - padR}" y2="${padT + chartH}" stroke="#e2e8f0"/>
        <path d="${path}" fill="none" stroke="#3b82f6" stroke-width="2.5"/>
        ${dots}
      </svg>`;
  }
  // ── Stacked cost-by-month bar chart (SVG, values in thousands EGP) ──
  function renderCostStackedSvg() {
    const W = 500, H = 200, padL = 40, padR = 20, padT = 16, padB = 32;
    const chartW = W - padL - padR, chartH = H - padT - padB;
    const totals = costMonths.map((_, i)=>costEmergency[i] + costRoutine[i] + costPrevention[i]);
    const maxVal = Math.max(1, ...totals);
    const barW = costMonths.length > 0 ? Math.min(40, chartW / costMonths.length - 12) : 0;
    const gap = costMonths.length > 0 ? chartW / costMonths.length : 0;
    let bars = "";
    costMonths.forEach((m, i)=>{
      const x = padL + i * gap + (gap - barW) / 2;
      let yCursor = padT + chartH;
      const segs = [
        {
          val: costEmergency[i],
          color: '#ef4444'
        },
        {
          val: costRoutine[i],
          color: '#3b82f6'
        },
        {
          val: costPrevention[i],
          color: '#10b981'
        }
      ];
      segs.forEach((seg)=>{
        const h = seg.val / maxVal * chartH;
        yCursor -= h;
        bars += `<rect x="${x.toFixed(1)}" y="${yCursor.toFixed(1)}" width="${barW.toFixed(1)}" height="${h.toFixed(1)}" fill="${seg.color}"/>`;
      });
      bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="9" fill="#334155">${esc(m)}</text>`;
    });
    const legend = `
        <rect x="${W - 150}" y="6"  width="9" height="9" fill="#ef4444"/><text x="${W - 137}" y="14" font-size="8" fill="#334155">Emergency</text>
        <rect x="${W - 150}" y="18" width="9" height="9" fill="#3b82f6"/><text x="${W - 137}" y="26" font-size="8" fill="#334155">Routine</text>
        <rect x="${W - 150}" y="30" width="9" height="9" fill="#10b981"/><text x="${W - 137}" y="38" font-size="8" fill="#334155">Prevention</text>
      `;
    return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
        <line x1="${padL}" y1="${padT + chartH}" x2="${W - padR}" y2="${padT + chartH}" stroke="#e2e8f0"/>
        ${bars}
        ${legend}
      </svg>`;
  }
  const today = new Date();
  const dateStr = today.toLocaleString('en-GB', {
    timeZone: 'Africa/Cairo',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: false
  }).replace(',', ' -');
  const HEADER_TEMPLATE = `
        <div class="header-wrapper" style="border-bottom: 3px solid #154462; padding-bottom: 15px; margin-bottom: 25px;">
            <div class="header" style="border-bottom: none; padding-bottom: 0; display: flex; justify-content: space-between; align-items: center;">
                <div style="width: 25%; display: flex; justify-content: flex-start;">
                    <img style="height: 70px; object-fit: contain;" src="${LOGO_MTI}" alt="MTI Logo">
                </div>
                <div style="width: 50%; display: flex; flex-direction: column; align-items: center; justify-content: center;">
                    <img style="height: 70px; object-fit: contain;" src="${LOGO_MEDICLOUD}" alt="MediCloud Logo">
                    <span style="color: #1f4e6e; font-size: 24px; font-weight: bold; margin-top: 8px; text-align: center;">Cardiovascular Risk Monitoring Report</span>
                    <p style="font-size: 12px; color: #64748b; margin: 0; margin-top: 5px;">Report Generated: ${dateStr}</p>
                </div>
                <div style="width: 25%; display: flex; justify-content: flex-end;">
                    <img style="height: 70px; object-fit: contain;" src="${LOGO_FACULTY}" alt="Faculty Logo">
                </div>
            </div>
        </div>
  `;
  const FOOTER = (n)=>`
      <div style="position:absolute;bottom:1rem;left:2.5rem;right:2.5rem;display:flex;justify-content:space-between;font-size:.75rem;color:#3b6b8b;font-weight:600;border-top:1px solid #e2e8f0;padding-top:4px">
        <span>Page ${n} of 3</span><span>MediCloud — Cardiovascular Risk Report</span>
      </div>`;
  const STYLE = `
      *{box-sizing:border-box}
      body{font-family:'Segoe UI',Tahoma,Geneva,Verdana,sans-serif;background:#f3f4f6;padding-top:20px;margin:0}
      .page-box{width:210mm;min-height:297mm;background:white;margin:0 auto 2rem;position:relative;overflow:hidden;display:flex;flex-direction:column;padding:1.5rem 2.5rem 3rem}
      @media print{body{background:none;padding:0}.page-box{margin:0;page-break-after:always}}
      h2.section-title{font-size:.9rem;font-weight:700;color:#1f4e6e;border-bottom:2px solid #e2e8f0;padding-bottom:4px;margin:14px 0 10px}
      .chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:8px}
      .chart-wrap{display:flex;justify-content:center;margin-bottom:1rem}
      .kpi-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:.75rem;margin-bottom:1rem}
      .kpi-card{border-width:2px;border-style:solid;border-radius:.5rem;padding:.75rem;text-align:center}
      .kpi-val{font-size:1.6rem;font-weight:700;margin:0}
      .kpi-label{font-size:.72rem;color:#64748b;margin:4px 0 0}
      table.report-table{border-collapse:collapse;border:1px solid #334155;font-size:.75rem;width:100%;margin-bottom:1.25rem}
      table.report-table th{border:1px solid #334155;background:#1f4e6e;color:white;padding:5px 8px;text-align:center;font-weight:600}
      table.report-table td{border:1px solid #cbd5e1;padding:4px 6px;text-align:center}
      table.report-table td.left{text-align:left;padding-left:8px}
      table.report-table tr.alt{background:#f8fafc}
      .badge{display:inline-block;padding:1px 8px;border-radius:999px;font-size:10px;font-weight:600}
      .rec-box{border:2px solid #dbeafe;background:#eff6ff;border-radius:.6rem;padding:.6rem .9rem;margin-bottom:.5rem;font-size:.78rem;color:#1e3a5f}
    `;
  // ── PAGE 1: KPI Summary + Risk Funnel + Risk Changes ──
  const kpis = [
    {
      label: "Total Patients Monitored",
      val: stats.total_patients ?? 0,
      color: "#1f4e6e"
    },
    {
      label: "High/Critical Risk",
      val: stats.high_risk_count ?? 0,
      color: "#ef4444"
    },
    {
      label: "Avg Risk Score",
      val: stats.avg_risk_score ?? "—",
      color: "#f59e0b"
    },
    {
      label: "Improved This Quarter",
      val: stats.improved_count ?? 0,
      color: "#10b981"
    }
  ].map((k)=>`<div class="kpi-card" style="border-color:${k.color}"><p class="kpi-val" style="color:${k.color}">${esc(k.val)}</p><p class="kpi-label">${esc(k.label)}</p></div>`).join("");
  const funnelRows = funnel.map((f, i)=>`
      <tr class="${i % 2 === 1 ? "alt" : ""}">
        <td class="left">${esc(f.stage ?? f.label ?? "—")}</td>
        <td>${esc(f.count ?? 0)}</td>
        <td>${esc(f.percentage ?? "—")}</td>
      </tr>`).join("");
  const riskChangeRows = riskChanges.map((r, i)=>{
    const n = parseFloat(r.net_change ?? r.change ?? 0);
    return `<tr class="${i % 2 === 1 ? "alt" : ""}">
        <td class="left">${esc(r.patient_name ?? r.patient_id ?? "—")}</td>
        <td><span class="badge" style="background:${levelColor[r.previous_level] || '#94a3b8'}22;color:${levelColor[r.previous_level] || '#64748b'}">${esc(r.previous_level ?? "—")}</span></td>
        <td><span class="badge" style="background:${levelColor[r.current_level] || '#94a3b8'}22;color:${levelColor[r.current_level] || '#64748b'}">${esc(r.current_level ?? "—")}</span></td>
        <td style="color:${netColor(n)};font-weight:700">${n > 0 ? "+" : ""}${esc(n)}</td>
      </tr>`;
  }).join("");
  const page1 = `<div class="page-box">
      ${HEADER_TEMPLATE}
      <h2 class="section-title">Quarterly Summary</h2>
      <div class="kpi-grid">${kpis}</div>

      <h2 class="section-title">Insurance Risk Funnel</h2>
      <p class="chart-caption">Table 1: Patient distribution across cardiovascular risk stages</p>
      <table class="report-table"><thead><tr><th>Stage</th><th>Patients</th><th>% of Total</th></tr></thead><tbody>${funnelRows}</tbody></table>

      <h2 class="section-title">Risk Level Transitions</h2>
      <p class="chart-caption">Table 2: Patients whose risk classification changed this quarter</p>
      <table class="report-table"><thead><tr><th>Patient</th><th>Previous Level</th><th>Current Level</th><th>Net Change</th></tr></thead><tbody>${riskChangeRows || `<tr><td colspan="4" style="color:#94a3b8;font-style:italic">No risk level changes recorded.</td></tr>`}</tbody></table>

      ${FOOTER(1)}
    </div>`;
  // ── PAGE 2: Conditions + Emergency by Type + Risk Trend + Monthly Emergency ──
  const conditionRows = conditions.map((c, i)=>`
      <tr class="${i % 2 === 1 ? "alt" : ""}">
        <td class="left">${esc(c.condition ?? c.name ?? "—")}</td>
        <td>${esc(c.patient_count ?? c.count ?? 0)}</td>
        <td>${esc(c.avg_age ?? "—")}</td>
      </tr>`).join("");
  const monthlyEmergencyRows = monthlyEmergency.map((m, i)=>`
      <tr class="${i % 2 === 1 ? "alt" : ""}">
        <td>${esc(m.month ?? "—")}</td>
        <td>${esc(m.total_emergencies ?? 0)}</td>
        <td>${esc(m.admissions ?? 0)}</td>
        <td>${esc(m.fatalities ?? 0)}</td>
        <td>${esc(m.avg_response_time ?? "—")} min</td>
      </tr>`).join("");
  const page2 = `<div class="page-box">
      ${HEADER_TEMPLATE}
      <h2 class="section-title">Condition Overview</h2>
      <p class="chart-caption">Table 3: Cardiovascular conditions tracked this quarter</p>
      <table class="report-table"><thead><tr><th>Condition</th><th>Patients</th><th>Avg. Age</th></tr></thead><tbody>${conditionRows || `<tr><td colspan="3" style="color:#94a3b8;font-style:italic">No condition data available.</td></tr>`}</tbody></table>

      <h2 class="section-title">Emergency Incidents by Type</h2>
      <p class="chart-caption">Figure 1: Distribution of cardiovascular emergencies by category</p>
      <div class="chart-wrap">${renderPolarBarSvg()}</div>

      <h2 class="section-title">Risk Score Trend</h2>
      <p class="chart-caption">Figure 2: Average population risk score by quarter</p>
      <div class="chart-wrap">${renderTrendLineSvg()}</div>

      <h2 class="section-title">Monthly Emergency Summary</h2>
      <p class="chart-caption">Table 4: Total emergencies, admissions, fatalities &amp; avg. response time</p>
      <table class="report-table"><thead><tr><th>Month</th><th>Emergencies</th><th>Admissions</th><th>Fatalities</th><th>Avg Response</th></tr></thead><tbody>${monthlyEmergencyRows || `<tr><td colspan="5" style="color:#94a3b8;font-style:italic">No emergency data this quarter.</td></tr>`}</tbody></table>

      <div class="kpi-grid" style="margin-top:.5rem">
        <div class="kpi-card" style="border-color:#1f4e6e"><p class="kpi-val" style="color:#1f4e6e">${totalMonthlyEmergencies}</p><p class="kpi-label">Total Emergencies</p></div>
        <div class="kpi-card" style="border-color:#ef4444"><p class="kpi-val" style="color:#ef4444">${totalFatalities}</p><p class="kpi-label">Total Fatalities</p></div>
        <div class="kpi-card" style="border-color:#10b981"><p class="kpi-val" style="color:#10b981">${overallSurvival}%</p><p class="kpi-label">Survival Rate</p></div>
        <div class="kpi-card" style="border-color:#f59e0b"><p class="kpi-val" style="color:#f59e0b">${avgResponseAll}m</p><p class="kpi-label">Avg Response Time</p></div>
      </div>

      ${FOOTER(2)}
    </div>`;
  // ── PAGE 3: Screening Compliance + Cost Analysis + Recommendations ──
  const screeningRows = screening.map((s, i)=>`
      <tr class="${i % 2 === 1 ? "alt" : ""}">
        <td class="left">${esc(s.screening_type ?? s.type ?? "—")}</td>
        <td>${esc(s.completed ?? 0)}</td>
        <td>${esc(s.due ?? 0)}</td>
        <td>${esc(s.compliance_rate ?? "—")}</td>
      </tr>`).join("");
  const recBoxes = recommendations.length > 0 ? recommendations.map((r)=>`<div class="rec-box">• ${esc(typeof r === 'string' ? r : r.text ?? r.recommendation ?? '')}</div>`).join("") : `<p style="color:#94a3b8;font-style:italic;font-size:.78rem">No specific recommendations for this quarter.</p>`;
  const page3 = `<div class="page-box">
      ${HEADER_TEMPLATE}
      <h2 class="section-title">Preventive Screening Compliance</h2>
      <p class="chart-caption">Table 5: Completion status of recommended cardiovascular screenings</p>
      <table class="report-table"><thead><tr><th>Screening Type</th><th>Completed</th><th>Due</th><th>Compliance Rate</th></tr></thead><tbody>${screeningRows || `<tr><td colspan="4" style="color:#94a3b8;font-style:italic">No screening data available.</td></tr>`}</tbody></table>

      <h2 class="section-title">Cost Analysis by Category</h2>
      <p class="chart-caption">Figure 3: Monthly cost breakdown — Emergency vs Routine vs Prevention (thousands EGP)</p>
      <div class="chart-wrap">${renderCostStackedSvg()}</div>

      <div class="kpi-grid">
        <div class="kpi-card" style="border-color:#ef4444"><p class="kpi-val" style="color:#ef4444">${totalEmergencyCost.toLocaleString()}</p><p class="kpi-label">Emergency Cost (EGP)</p></div>
        <div class="kpi-card" style="border-color:#3b82f6"><p class="kpi-val" style="color:#3b82f6">${totalRoutineCost.toLocaleString()}</p><p class="kpi-label">Routine Cost (EGP)</p></div>
        <div class="kpi-card" style="border-color:#10b981"><p class="kpi-val" style="color:#10b981">${totalPreventionCost.toLocaleString()}</p><p class="kpi-label">Prevention Cost (EGP)</p></div>
        <div class="kpi-card" style="border-color:#1f4e6e"><p class="kpi-val" style="color:#1f4e6e">${grandTotal.toLocaleString()}</p><p class="kpi-label">Total Cost (EGP)</p></div>
      </div>

      <h2 class="section-title">Recommendations</h2>
      ${recBoxes}

      <div style="margin-top:auto;padding-bottom:1rem">
        <h2 class="section-title">Comments</h2>
        <div style="border:2px solid #dbeafe;border-radius:.75rem;padding:1rem;background:#eff6ff;min-height:70px"></div>
        <div style="display:flex;justify-content:space-between;align-items:flex-end;margin-top:1rem;padding:0 8px">
          <div style="font-weight:700;color:#1f4e6e;font-size:.8rem">Reviewed by:<span style="display:inline-block;border-bottom:2px dashed #9ca3af;width:9rem;margin-left:8px"></span></div>
        </div>
      </div>

      ${FOOTER(3)}
    </div>`;
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Cardiovascular Risk Monitoring Report - MediCloud</title>
<style>${STYLE}</style>
</head>
<body>
${page1}
${page2}
${page3}
</body>
</html>`;
}
serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: corsHeaders
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    // RPC call confirmed correct against DB signature: get_cardiovascular_report_data() RETURNS jsonb
    const { data: reportData, error: dbError } = await supabase.rpc('get_cardiovascular_report_data');
    if (dbError) throw dbError;
    const html = buildHtml(reportData);
    const url = new URL(req.url);
    if (url.searchParams.get('format') === 'html') {
      return new Response(html, {
        headers: {
          ...corsHeaders,
          'Content-Type': 'text/html'
        }
      });
    }
    const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '7b6e6d02-92d8-4cf5-9b0f-395ebd8304c9';
    const pdfResponse = await fetch('https://v2.api2pdf.com/chrome/pdf/html', {
      method: 'POST',
      headers: {
        'Authorization': API2PDF_KEY,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        html,
        inline: true,
        fileName: `Cardiovascular_Risk_Report_${reportData.metadata?.quarter ?? 'Q'}.pdf`,
        options: {
          printBackground: true,
          format: 'A4',
          margin: {
            top: '0mm',
            right: '0mm',
            bottom: '0mm',
            left: '0mm'
          },
          delay: 3000,
          puppeteerWaitForMethod: 'networkidle0'
        }
      })
    });
    if (!pdfResponse.ok) throw new Error(`PDF generation failed: ${await pdfResponse.text()}`);
    const pdfResult = await pdfResponse.json();
    const pdfBinary = await fetch(pdfResult.FileUrl).then((res)=>res.arrayBuffer());
    // Save to Storage ONLY (no system_reports insert)
    const fileName = `cardiovascular_reports/${reportData.metadata?.year ?? 'unknown'}/${reportData.metadata?.quarter ?? 'unknown'}/report_${Date.now()}.pdf`;
    const { error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
      contentType: 'application/pdf',
      upsert: true
    });
    if (uploadError) throw new Error(`Storage Upload Failed: ${uploadError.message}`);
    let baseUrl = Deno.env.get('SUPABASE_URL') ?? '';
    if (baseUrl.includes('kong') || baseUrl.includes('internal')) baseUrl = 'http://localhost:54321';
    const publicPdfUrl = `${baseUrl}/storage/v1/object/public/system-reports/${fileName}`;
    // Email: GAHI as primary recipient, personal copy via real delivery
    const SMTP_HOST = Deno.env.get('SMTP_HOST') || 'smtp.gmail.com';
    const SMTP_PORT = parseInt(Deno.env.get('SMTP_PORT') || '465');
    const SMTP_USER = Deno.env.get('SMTP_USER') || '';
    const SMTP_PASS = Deno.env.get('SMTP_PASS') || '';
    const EMAIL_FROM = Deno.env.get('SMTP_FROM') || `"MediCloud Reports" <${SMTP_USER}>`;
    const GAHI_EMAIL = 'info@hio.gov.eg';
    const MY_EMAIL = 'aya96605@gmail.com';
    if (SMTP_USER && SMTP_PASS) {
      const transporter = nodemailer.createTransport({
        host: SMTP_HOST,
        port: SMTP_PORT,
        secure: SMTP_PORT === 465,
        auth: {
          user: SMTP_USER,
          pass: SMTP_PASS
        }
      });
      const pdfBuffer = Buffer.from(pdfBinary);
      await transporter.sendMail({
        from: EMAIL_FROM,
        to: MY_EMAIL,
        subject: `[To: ${GAHI_EMAIL}] Cardiovascular Risk Report - ${reportData.metadata?.quarter ?? ''} ${reportData.metadata?.year ?? ''}`,
        html: `
                    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                        <h2 style="color: #154462;">MediCloud — Cardiovascular Risk Report</h2>
                        <p>Dear General Authority for Health Insurance (GAHI),</p>
                        <p>
                            Please find attached the <strong>Cardiovascular Risk Monitoring Report</strong>
                            for <strong>${reportData.metadata?.quarter ?? ''} ${reportData.metadata?.year ?? ''}</strong>.
                        </p>
                        <p>This report includes:</p>
                        <ul>
                            <li>Insurance Risk Funnel &amp; Risk Level Transitions</li>
                            <li>Condition Overview &amp; Emergency Incidents Summary</li>
                            <li>Preventive Care Compliance &amp; Cost Analysis</li>
                        </ul>
                        <p>You can also access the report online:
                            <a href="${publicPdfUrl}">View Report PDF</a>
                        </p>
                        <hr style="border: 1px solid #e2e8f0; margin: 20px 0;"/>
                        <p style="color: #64748b; font-size: 12px;">This is an automated report generated by MediCloud.</p>
                    </div>
                `,
        attachments: [
          {
            filename: `Cardiovascular_Risk_Report_${reportData.metadata?.quarter ?? 'Q'}_${reportData.metadata?.year ?? ''}.pdf`,
            content: pdfBuffer,
            contentType: 'application/pdf'
          }
        ]
      });
    }
    return new Response(JSON.stringify({
      success: true,
      pdf_url: publicPdfUrl,
      email_sent: !!(SMTP_USER && SMTP_PASS)
    }), {
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json"
      }
    });
  } catch (err) {
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500,
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      }
    });
  }
});
