import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
//  Helpers
function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}
const BADGE_STYLES = {
  High: "background:#fecaca;color:#7f1d1d",
  Medium: "background:#fef3c7;color:#92400e",
  Low: "background:#ccfbf1;color:#0f766e",
  Normal: "background:#ccfbf1;color:#0f766e",
  Elevated: "background:#fef3c7;color:#92400e",
  Critical: "background:#fecaca;color:#7f1d1d;border:1px solid #fca5a5",
  Active: "background:#dbeafe;color:#1e40af",
  Controlled: "background:#ccfbf1;color:#0f766e",
  Resolved: "background:#f1f5f9;color:#64748b",
  Permanent: "background:#f1f5f9;color:#64748b",
  Borderline: "background:#fef3c7;color:#92400e",
  Primary: "background:#fecaca;color:#7f1d1d",
  Secondary: "background:#fef3c7;color:#92400e",
  Medical: "background:#dbeafe;color:#1e40af"
};
function badge(text) {
  const style = BADGE_STYLES[text] ?? "background:#f1f5f9;color:#475569";
  return `<span style="display:inline-block;padding:2px 8px;border-radius:999px;font-size:10px;font-weight:600;${style}">${esc(text)}</span>`;
}
//  SVG chart helpers
// Donut / Pie
function polarXY(cx, cy, r, deg) {
  const rad = (deg - 90) * Math.PI / 180;
  return {
    x: cx + r * Math.cos(rad),
    y: cy + r * Math.sin(rad)
  };
}
function slicePath(cx, cy, r, start, end) {
  const s = polarXY(cx, cy, r, end);
  const e = polarXY(cx, cy, r, start);
  const large = end - start <= 180 ? "0" : "1";
  return `M ${cx} ${cy} L ${s.x.toFixed(2)} ${s.y.toFixed(2)} A ${r} ${r} 0 ${large} 0 ${e.x.toFixed(2)} ${e.y.toFixed(2)} Z`;
}
function donutSlicePath(cx, cy, ro, ri, start, end) {
  const so = polarXY(cx, cy, ro, end);
  const eo = polarXY(cx, cy, ro, start);
  const si = polarXY(cx, cy, ri, start);
  const ei = polarXY(cx, cy, ri, end);
  const large = end - start <= 180 ? "0" : "1";
  return `M ${so.x.toFixed(2)} ${so.y.toFixed(2)} A ${ro} ${ro} 0 ${large} 0 ${eo.x.toFixed(2)} ${eo.y.toFixed(2)} L ${si.x.toFixed(2)} ${si.y.toFixed(2)} A ${ri} ${ri} 0 ${large} 1 ${ei.x.toFixed(2)} ${ei.y.toFixed(2)} Z`;
}
function renderDonutSvg(items, colors, W = 260, H = 200, cx = 110, cy = 95, ro = 70, ri = 38) {
  const total = items.reduce((a, x)=>a + (x.value || 0), 0);
  let slices = "";
  if (total === 0) {
    slices = `<circle cx="${cx}" cy="${cy}" r="${ro}" fill="#94a3b8"/>`;
  } else if (items.length === 1) {
    slices = `<path d="${donutSlicePath(cx, cy, ro, ri, 0, 359.99)}" fill="${colors[0]}"/>`;
  } else {
    let angle = 0;
    items.forEach((it, i)=>{
      const sweep = it.value / total * 360;
      slices += `<path d="${donutSlicePath(cx, cy, ro, ri, angle, angle + sweep)}" fill="${colors[i % colors.length]}" stroke="white" stroke-width="1"/>`;
      angle += sweep;
    });
  }
  const legend = items.map((it, i)=>{
    const pct = total > 0 ? (it.value / total * 100).toFixed(0) : "0";
    const y = 18 + i * 18;
    return `<rect x="${cx + ro + 12}" y="${y - 8}" width="8" height="8" fill="${colors[i % colors.length]}"/>` + `<text x="${cx + ro + 24}" y="${y}" font-size="9" fill="#334155">${esc(it.name)} (${pct}%)</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${slices}${legend}</svg>`;
}
// Line chart
function renderLineChartSvg(points, color = "#dc2626", W = 640, H = 220, yMin = 50, yMax = 160, label = "BPM") {
  const padL = 42, padR = 16, padT = 14, padB = 28;
  const chartW = W - padL - padR, chartH = H - padT - padB;
  const xScale = (i)=>padL + i / Math.max(1, points.length - 1) * chartW;
  const yScale = (v)=>padT + chartH - (v - yMin) / Math.max(1, yMax - yMin) * chartH;
  const pts = points.map((p, i)=>`${xScale(i).toFixed(1)},${yScale(p.v).toFixed(1)}`).join(" ");
  const xLabels = points.map((p, i)=>{
    if (i % Math.ceil(points.length / 7) !== 0) return "";
    return `<text x="${xScale(i).toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="8" fill="#334155">${esc(p.d)}</text>`;
  }).join("");
  const yTicks = [
    yMin,
    Math.round((yMin + yMax) / 2),
    yMax
  ].map((v)=>`<text x="${padL - 4}" y="${(yScale(v) + 3).toFixed(1)}" text-anchor="end" font-size="8" fill="#334155">${v}</text>` + `<line x1="${padL}" y1="${yScale(v).toFixed(1)}" x2="${padL + chartW}" y2="${yScale(v).toFixed(1)}" stroke="#e2e8f0" stroke-dasharray="3 3"/>`).join("");
  const dots = points.map((p, i)=>`<circle cx="${xScale(i).toFixed(1)}" cy="${yScale(p.v).toFixed(1)}" r="3" fill="${color}"/>`).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    ${yTicks}
    <text x="${padL - 30}" y="${padT + chartH / 2}" text-anchor="middle" font-size="9" fill="#64748b" transform="rotate(-90,${padL - 30},${padT + chartH / 2})">${label}</text>
    <polyline points="${pts}" fill="none" stroke="${color}" stroke-width="2.5"/>
    ${dots}${xLabels}
  </svg>`;
}
// Area chart
function renderAreaChartSvg(points, color = "#0d9488", fillColor = "rgba(20,184,166,.18)", W = 420, H = 200, yMin = 85, yMax = 100) {
  const padL = 38, padR = 10, padT = 12, padB = 26;
  const chartW = W - padL - padR, chartH = H - padT - padB;
  const xScale = (i)=>padL + i / Math.max(1, points.length - 1) * chartW;
  const yScale = (v)=>padT + chartH - (v - yMin) / Math.max(1, yMax - yMin) * chartH;
  const pts = points.map((p, i)=>`${xScale(i).toFixed(1)},${yScale(p.v).toFixed(1)}`).join(" ");
  const lastX = xScale(points.length - 1);
  const baseY = padT + chartH;
  const xLabels = points.map((p, i)=>{
    if (i % Math.ceil(points.length / 5) !== 0) return "";
    return `<text x="${xScale(i).toFixed(1)}" y="${H - 6}" text-anchor="middle" font-size="8" fill="#334155">${esc(p.d)}</text>`;
  }).join("");
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">
    <line x1="${padL}" y1="${baseY}" x2="${padL + chartW}" y2="${baseY}" stroke="#e2e8f0"/>
    <polygon points="${pts} ${lastX.toFixed(1)},${baseY} ${padL},${baseY}" fill="${fillColor}"/>
    <polyline points="${pts}" fill="none" stroke="${color}" stroke-width="2.5"/>
    ${xLabels}
  </svg>`;
}
// Horizontal bar (severity)
function renderHBarChartSvg(items, colors, W = 340, H = 200) {
  const padL = 72, padR = 42, padT = 8, padB = 10;
  const chartW = W - padL - padR, chartH = H - padT - padB;
  const maxVal = Math.max(1, ...items.map((x)=>x.count));
  const barH = Math.min(22, chartH / Math.max(1, items.length) - 6);
  const rowH = chartH / Math.max(1, items.length);
  let bars = "";
  items.forEach((it, i)=>{
    const y = padT + i * rowH + (rowH - barH) / 2;
    const w = it.count / maxVal * chartW;
    bars += `<text x="${padL - 6}" y="${(y + barH / 2 + 3).toFixed(1)}" text-anchor="end" font-size="9" fill="#334155">${esc(it.name)}</text>`;
    bars += `<rect x="${padL}" y="${y.toFixed(1)}" width="${w.toFixed(1)}" height="${barH}" fill="${colors[i % colors.length]}" rx="3"/>`;
    bars += `<text x="${(padL + w + 4).toFixed(1)}" y="${(y + barH / 2 + 3).toFixed(1)}" font-size="9" fill="${colors[i % colors.length]}" font-weight="600">${it.count}</text>`;
  });
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${bars}</svg>`;
}
// Vertical bar (response time)
function renderVBarChartSvg(items, color = "#dc2626", W = 600, H = 210) {
  const padL = 44, padR = 12, padT = 14, padB = 28;
  const chartW = W - padL - padR, chartH = H - padT - padB;
  const maxVal = Math.max(1, ...items.map((x)=>x.time));
  const barW = Math.min(42, chartW / Math.max(1, items.length) - 10);
  const gap = chartW / Math.max(1, items.length);
  let bars = "";
  items.forEach((it, i)=>{
    const x = padL + i * gap + (gap - barW) / 2;
    const h = it.time / maxVal * chartH;
    const y = padT + (chartH - h);
    bars += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${barW}" height="${h.toFixed(1)}" fill="${color}" rx="3"/>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${(y - 4).toFixed(1)}" text-anchor="middle" font-size="9" fill="${color}" font-weight="600">${it.time}</text>`;
    bars += `<text x="${(x + barW / 2).toFixed(1)}" y="${H - 8}" text-anchor="middle" font-size="8" fill="#334155">${esc(it.label)}</text>`;
  });
  const axis = `<line x1="${padL}" y1="${padT + chartH}" x2="${padL + chartW}" y2="${padT + chartH}" stroke="#e2e8f0"/>`;
  const yLabel = `<text x="${padL - 32}" y="${padT + chartH / 2}" text-anchor="middle" font-size="9" fill="#64748b" transform="rotate(-90,${padL - 32},${padT + chartH / 2})">Minutes</text>`;
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg">${axis}${yLabel}${bars}</svg>`;
}
//  HTML table / layout helpers
function th(text) {
  return `<th style="border:1px solid #334155;background:#1f4e6e;color:white;padding:4px 8px;font-size:.75rem;font-weight:500;text-align:center">${esc(text)}</th>`;
}
function td(content, extra = "") {
  return `<td style="border:1px solid #334155;padding:4px;font-size:.75rem;text-align:center;${extra}">${content}</td>`;
}
function tdLeft(content, extra = "") {
  return `<td style="border:1px solid #334155;padding:4px 4px 4px 8px;font-size:.75rem;text-align:left;${extra}">${content}</td>`;
}
function tableOpen(headers) {
  return `<table style="border-collapse:collapse;border:1px solid #334155;width:100%;font-size:.75rem;margin-bottom:1.5rem;text-align:center">
    <thead><tr>${headers.map(th).join("")}</tr></thead><tbody>`;
}
const tableClose = `</tbody></table>`;
function kv2TableRows(obj) {
  return Object.entries(obj).map(([k, v], i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${tdLeft(`<span style="color:#64748b;font-weight:500;text-transform:capitalize">${esc(k)}</span>`)}
      ${td(`<span style="font-weight:600">${k === "status" ? badge(String(v)) : esc(v)}</span>`)}
    </tr>`).join("");
}
function kv2TableGrid(obj) {
  return Object.entries(obj).map(([k, v])=>`<div style="display:flex;gap:4px;border-bottom:1px solid #f1f5f9;padding:2px 0;font-size:.75rem">
      <span style="color:#64748b;font-weight:500;text-transform:capitalize;width:8rem">${esc(k)}</span>
      <span style="font-weight:600">${esc(v)}</span>
    </div>`).join("");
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
h2.page-title{text-align:center;font-size:1.05rem;font-weight:700;color:#1f4e6e;margin:.5rem 0 1rem}
p.report-sub{text-align:center;font-size:.75rem;color:#3b6b8b;margin:0 0 .75rem}
h3.section-title{font-size:.875rem;font-weight:700;color:#1f4e6e;border-bottom:1px solid #e2e8f0;padding-bottom:4px;margin:10px 0 8px}
.chart-wrap{display:flex;justify-content:center;margin-bottom:.75rem}
.chart-caption{text-align:center;font-style:italic;color:#3b6b8b;font-size:.75rem;margin-bottom:6px}
hr.sep{border:none;border-top:1px solid #e2e8f0;margin:.75rem 0}
.two-col{display:grid;grid-template-columns:1fr 1fr;gap:1.25rem}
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
function renderFooter(n, title) {
  return `<div class="page-footer"><span>Page ${n} of 5</span><span>MediCloud — ${esc(title)}</span></div>`;
}
//  Main HTML builder  (5 pages)
function buildReportHtml(data) {
  const meta = data.metadata || {};
  const title = meta.report_title || "Patient Full Report";
  // ── Page 1: Demographics + Risk donut + Doctor + Insurance ──
  const riskColors = [
    "#ef4444",
    "#f59e0b",
    "#3b82f6",
    "#10b981"
  ];
  const riskDonutSvg = renderDonutSvg(data.risk_donut ?? [], riskColors, 240, 185, 90, 88, 68, 36);
  const riskRows = (data.risk_factors ?? []).map((r, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${tdLeft(`<span style="font-weight:500">${esc(r.factor)}</span>`)}
      ${td(esc(r.category))}
      ${td(badge(r.severity))}
      ${td(esc(r.since))}
      ${td(badge(r.status))}
    </tr>`).join("");
  const page1 = `<div class="page-box">
    ${renderHeader()}
    <h1 class="report-title">${esc(title)}</h1>
    <p class="report-sub">Comprehensive Medical Summary — ${esc(meta.generated_at)} &nbsp;|&nbsp; ${esc(meta.generated_time)}</p>

    <div style="display:flex;gap:1.25rem;margin-bottom:1rem">
      <div style="flex:1">
        <h3 class="section-title" style="margin-top:0">Patient Demographics</h3>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:0 1rem">
          ${kv2TableGrid(data.patient ?? {})}
        </div>
      </div>
      <div style="width:240px;display:flex;flex-direction:column;align-items:center">
        <p class="chart-caption" style="margin-top:0">Risk Distribution</p>
        ${riskDonutSvg}
      </div>
    </div>

    <h3 class="section-title">Risk Factors</h3>
    ${tableOpen([
    "Risk Factor",
    "Category",
    "Severity",
    "Since",
    "Status"
  ])}${riskRows}${tableClose}

    <div class="two-col">
      <div>
        <h3 class="section-title">Attending Physician</h3>
        ${tableOpen([
    "Field",
    "Details"
  ])}${kv2TableRows(data.doctor ?? {})}${tableClose}
      </div>
      <div>
        <h3 class="section-title">Insurance Information</h3>
        ${tableOpen([
    "Field",
    "Details"
  ])}${kv2TableRows(data.insurance ?? {})}${tableClose}
      </div>
    </div>
    ${renderFooter(1, title)}
  </div>`;
  // ── Page 2: Wearable + Vital Signs ──
  const hrMin = Math.max(40, Math.min(...(data.hr_trend ?? [
    {
      v: 60
    }
  ]).map((x)=>x.v)) - 10);
  const hrMax = Math.min(200, Math.max(...(data.hr_trend ?? [
    {
      v: 100
    }
  ]).map((x)=>x.v)) + 10);
  const spo2Min = Math.max(80, Math.min(...(data.spo2_trend ?? [
    {
      v: 95
    }
  ]).map((x)=>x.v)) - 3);
  const spo2Max = 100;
  const deviceColors = [
    "#10b981",
    "#f59e0b",
    "#64748b"
  ];
  const deviceDonutSvg = renderDonutSvg(data.device_donut ?? [], deviceColors, 220, 185, 90, 80, 64, 32);
  const vitalsRows = (data.vitals ?? []).map((v, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${tdLeft(`<span style="font-weight:500">${esc(v.sign)}</span>`)}
      ${td(`<span style="font-weight:700">${esc(v.value)}</span>`)}
      ${td(esc(v.range))}
      ${td(badge(v.status))}
      ${td(esc(v.at), "font-size:10px")}
    </tr>`).join("");
  const page2 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="page-title">Wearable and Vital Signs</h2>
    <p class="chart-caption">Figure 1: Heart Rate Trend (BPM) — Last 14 Readings</p>
    <div class="chart-wrap">${renderLineChartSvg(data.hr_trend ?? [], "#dc2626", 600, 200, hrMin, hrMax, "BPM")}</div>

    <div style="display:flex;gap:1.25rem;margin-bottom:.75rem">
      <div style="flex:1">
        <p class="chart-caption">Figure 2: Blood Oxygen (SpO₂ %) — Last 7 Readings</p>
        <div class="chart-wrap">${renderAreaChartSvg(data.spo2_trend ?? [], "#0d9488", "rgba(20,184,166,.18)", 400, 180, spo2Min, spo2Max)}</div>
      </div>
      <div style="width:220px;display:flex;flex-direction:column;align-items:center">
        <p class="chart-caption">Device Sync Status</p>
        ${deviceDonutSvg}
      </div>
    </div>

    <p class="chart-caption">Table 1: Latest Vital Signs</p>
    ${tableOpen([
    "Vital Sign",
    "Value",
    "Normal Range",
    "Status",
    "Recorded At"
  ])}${vitalsRows}${tableClose}
    ${renderFooter(2, title)}
  </div>`;
  // ── Page 3: AI Sessions + Emergency Response Time ──
  const triggerColors = [
    "#2563eb",
    "#ef4444",
    "#0d9488"
  ];
  const sevColors = [
    "#991b1b",
    "#dc2626",
    "#d97706",
    "#16a34a"
  ];
  const triggerDonut = renderDonutSvg(data.trigger_donut ?? [], triggerColors, 240, 185, 90, 88, 68, 34);
  const sevBar = renderHBarChartSvg(data.severity_bar ?? [], sevColors, 320, 185);
  const sessionRows = (data.ai_sessions ?? []).map((s, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${td(esc(s.id))}
      ${td(esc(s.date))}
      ${td(esc(s.trigger))}
      ${tdLeft(esc(s.complaint))}
      ${td(`<span style="font-weight:700">${esc(s.confidence)}</span>`)}
      ${tdLeft(esc(s.outcome))}
    </tr>`).join("");
  const page3 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="page-title">AI Sessions and Emergency Response</h2>

    <div style="display:flex;gap:1.25rem;margin-bottom:.75rem">
      <div style="flex:1;display:flex;flex-direction:column;align-items:center">
        <p class="chart-caption" style="margin-top:0">Session Trigger Type</p>
        ${triggerDonut}
      </div>
      <div style="flex:1;display:flex;flex-direction:column;align-items:center">
        <p class="chart-caption" style="margin-top:0">Diagnosis Severity</p>
        ${sevBar}
      </div>
    </div>

    <p class="chart-caption">Table 2: Recent AI Sessions</p>
    ${tableOpen([
    "#",
    "Date",
    "Trigger",
    "Complaint",
    "Confidence",
    "Outcome"
  ])}${sessionRows}${tableClose}

    <p class="chart-caption">Figure 3: Emergency Response Time (Minutes)</p>
    <div class="chart-wrap">${renderVBarChartSvg(data.response_bar ?? [], "#dc2626", 560, 190)}</div>
    ${renderFooter(3, title)}
  </div>`;
  // ── Page 4: Alerts + Hospital Visits + Labs ──
  const alertRows = (data.alerts ?? []).map((a, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${td(esc(a.dt), "font-size:10px")}
      ${td(esc(a.type))}
      ${td(badge(a.sev))}
      ${td(esc(a.trigger))}
      ${td(esc(a.response))}
      ${td(`<span style="font-weight:700">${esc(a.time)}</span>`)}
    </tr>`).join("");
  const visitRows = (data.visits ?? []).map((v, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${td(esc(v.date))}
      ${tdLeft(esc(v.hospital))}
      ${td(esc(v.dept))}
      ${td(esc(v.reason))}
      ${td(esc(v.dur))}
      ${td(esc(v.out))}
    </tr>`).join("");
  const labRows = (data.labs ?? []).map((l, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${tdLeft(`<span style="font-weight:500">${esc(l.test)}</span>`)}
      ${td(`<span style="font-weight:700">${esc(l.result)}</span>`)}
      ${td(esc(l.ref))}
      ${td(esc(l.unit))}
      ${td(badge(l.flag))}
    </tr>`).join("");
  const page4 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="page-title">Alerts, Hospital Visits and Lab Results</h2>

    <p class="chart-caption">Table 3: Emergency Alert History</p>
    ${tableOpen([
    "Date/Time",
    "Type",
    "Severity",
    "Trigger",
    "Response",
    "Time"
  ])}${alertRows}${tableClose}

    <p class="chart-caption">Table 4: Hospital Visits</p>
    ${tableOpen([
    "Date",
    "Hospital",
    "Department",
    "Reason",
    "Duration",
    "Outcome"
  ])}${visitRows}${tableClose}

    <p class="chart-caption">Table 5: Laboratory Results</p>
    ${tableOpen([
    "Test",
    "Result",
    "Reference",
    "Unit",
    "Flag"
  ])}${labRows}${tableClose}
    ${renderFooter(4, title)}
  </div>`;
  // ── Page 5: Care Plan + Emergency Contacts + Comments + Signature ──
  const careRows = (data.care_plan ?? []).map((c, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${tdLeft(`<span style="font-weight:500">${esc(c.goal)}</span>`)}
      ${tdLeft(esc(c.intervention))}
      ${td(esc(c.freq))}
      ${td(esc(c.target))}
      ${td(`<span style="font-weight:700">${esc(c.progress)}</span>`)}
    </tr>`).join("");
  const contactRows = (data.emergency_contacts ?? []).map((e, i)=>`<tr${i % 2 === 1 ? ' style="background:#f0f9ff"' : ""}>
      ${tdLeft(`<span style="font-weight:700">${esc(e.name)}</span>`)}
      ${td(esc(e.rel))}
      ${td(esc(e.phone))}
      ${td(badge(e.priority))}
    </tr>`).join("");
  const page5 = `<div class="page-box">
    ${renderHeader()}
    <h2 class="page-title">Care Plan, Contacts and Recommendations</h2>

    <p class="chart-caption">Table 6: Care Plan</p>
    ${tableOpen([
    "Goal",
    "Intervention",
    "Frequency",
    "Target",
    "Progress"
  ])}${careRows}${tableClose}

    <p class="chart-caption">Table 7: Emergency Contacts</p>
    ${tableOpen([
    "Name",
    "Relationship",
    "Phone",
    "Priority"
  ])}${contactRows}${tableClose}

    <div style="margin-top:auto;padding-bottom:5rem">
      <h3 class="section-title">Comments</h3>
      <div class="comments-box"></div>
      <div class="sign-row">
        <div class="sign-label">Physician Signature:<span class="sign-line"></span></div>
        <div class="sign-label">Generated: <span style="font-weight:700;color:#9ca3af;margin-left:8px;text-transform:uppercase">${esc(meta.generated_at)} ${esc(meta.generated_time)}</span></div>
      </div>
    </div>
    ${renderFooter(5, title)}
  </div>`;
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>${esc(title)} — MediCloud</title>
<style>${STYLE}</style>
</head>
<body>
${page1}
${page2}
${page3}
${page4}
${page5}
</body>
</html>`;
}
//  fetchWithRetry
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
//  CORS + error helpers
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type"
};
function errResp(status, message) {
  return new Response(JSON.stringify({
    error: message
  }), {
    status,
    headers: {
      "Content-Type": "application/json"
    }
  });
}
//  Main handler  (unchanged business logic)
serve(async (req)=>{
  if (req.method === "OPTIONS") return new Response("ok", {
    headers: corsHeaders
  });
  try {
    const contentType = req.headers.get("content-type") ?? "";
    if (!contentType.includes("application/json")) return errResp(400, "Request must be application/json");
    const { requestId, action, rejectionReason = null } = await req.json();
    if (!requestId || !action) return errResp(400, "requestId and action are required");
    if (![
      "processing",
      "sent",
      "rejected"
    ].includes(action)) return errResp(400, "action must be: processing | sent | rejected");
    if (action === "rejected" && !rejectionReason) return errResp(400, "rejectionReason is required when rejecting");
    // Auth
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) return errResp(401, "Missing Authorization header");
    const supabase = createClient(Deno.env.get("SUPABASE_URL"), Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));
    const { data: { user }, error: authError } = await supabase.auth.getUser(authHeader.replace("Bearer ", ""));
    if (authError || !user) return errResp(401, "Unauthorized");
    if (user.user_metadata?.role !== "Hospital") return errResp(403, "Only hospitals can respond to requests");
    // Hospital
    const { data: hospital } = await supabase.from("hospitals").select("hospital_id, name, address, city, phone").eq("auth_id", user.id).single();
    if (!hospital) return errResp(404, "Hospital profile not found");
    const { hospital_id: hospitalId, name: hospitalName } = hospital;
    // Request
    const { data: request } = await supabase.from("medical_report_requests").select("request_id, status, hospital_id, doctor_id, patient_id, requester_type").eq("request_id", requestId).single();
    if (!request || request.hospital_id !== hospitalId) return errResp(404, "Request not found or unauthorized");
    if ([
      "sent",
      "rejected"
    ].includes(request.status)) return errResp(409, `Request already ${request.status}`);
    if (request.status === "processing" && ![
      "sent",
      "rejected"
    ].includes(action)) return errResp(409, "Processing request can only move to sent or rejected");
    // ── PDF generation (only when action === "sent") ──
    let pdfUrl = null;
    let reportContent = null;
    if (action === "sent") {
      const { data: reportData, error: rpcError } = await supabase.rpc("get_patient_full_report", {
        p_patient_id: request.patient_id
      });
      if (rpcError) throw new Error("RPC get_patient_full_report failed: " + rpcError.message);
      const patientName = reportData?.patient?.name ?? "Unknown Patient";
      // Inject metadata
      reportData.metadata = {
        report_title: "Patient Full Report",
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
      console.log(`[${requestId}] HTML built (pure static), calling Api2Pdf...`);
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
          fileName: `patient-report-${request.patient_id}.pdf`,
          options: {
            printBackground: true,
            marginTop: "0in",
            marginBottom: "0in",
            marginLeft: "0in",
            marginRight: "0in",
            delay: 2000
          }
        })
      });
      if (!api2pdfRes.ok) {
        const errText = await api2pdfRes.text();
        console.error(`[${requestId}] Api2Pdf error ${api2pdfRes.status}:`, errText);
        throw new Error(`Api2Pdf ${api2pdfRes.status}: ${errText}`);
      }
      const api2pdfJson = await api2pdfRes.json();
      const pdfDownloadUrl = api2pdfJson.FileUrl ?? api2pdfJson.pdf;
      if (!pdfDownloadUrl) throw new Error("Api2Pdf returned no file URL");
      const pdfDownload = await fetch(pdfDownloadUrl);
      if (!pdfDownload.ok) throw new Error(`Failed to download PDF: ${pdfDownload.status}`);
      const pdfBinary = await pdfDownload.arrayBuffer();
      const filePath = `${request.requester_type}-reports/${hospitalId}/${requestId}/report.pdf`;
      const { error: uploadError } = await supabase.storage.from("medical-reports").upload(filePath, pdfBinary, {
        contentType: "application/pdf",
        upsert: true
      });
      if (uploadError) throw new Error("PDF upload failed: " + uploadError.message);
      pdfUrl = filePath;
      reportContent = `Medical Report — ${patientName} | ${hospitalName} | ${new Date().toLocaleDateString("en-GB")}`;
    }
    // ── Update request status ──
    const { data: updated, error: updateError } = await supabase.from("medical_report_requests").update({
      status: action,
      rejection_reason: action === "rejected" ? rejectionReason : null,
      report_pdf_url: pdfUrl,
      report_content: reportContent,
      completion_date: new Date().toISOString()
    }).eq("request_id", requestId).select("request_id, status, completion_date").single();
    if (updateError) throw updateError;
    // ── Notifications ──
    const notifMap = {
      processing: {
        title: "Report In Progress",
        message: `${hospitalName} is processing your medical report.`
      },
      sent: {
        title: "Medical Report Ready",
        message: `${hospitalName} has generated your medical report. You can now view or download it.`
      },
      rejected: {
        title: "Report Request Rejected",
        message: `${hospitalName} rejected your request. Reason: ${rejectionReason}`
      }
    };
    if (request.requester_type === "patient") {
      await supabase.from("patient_notifications").insert({
        patient_id: request.patient_id,
        notification_type: `report_${action}`,
        title: notifMap[action].title,
        message: notifMap[action].message,
        is_read: false
      });
    } else {
      await supabase.from("doctor_notifications").insert({
        doctor_id: request.doctor_id,
        notification_type: "medical_report_response",
        title: notifMap[action].title,
        message: notifMap[action].message,
        reference_id: Number(requestId),
        is_read: false
      });
    }
    return new Response(JSON.stringify({
      success: true,
      requestId: updated.request_id,
      requesterType: request.requester_type,
      status: updated.status,
      respondedAt: updated.completion_date,
      ...action === "sent" && {
        reportPdfPath: pdfUrl
      }
    }), {
      status: 200,
      headers: {
        "Content-Type": "application/json"
      }
    });
  } catch (e) {
    console.error("Unhandled error:", e);
    return new Response(JSON.stringify({
      error: "Internal server error",
      details: e.message
    }), {
      status: 500,
      headers: {
        "Content-Type": "application/json"
      }
    });
  }
});
