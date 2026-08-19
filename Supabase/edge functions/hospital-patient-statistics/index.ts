import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
import nodemailer from "npm:nodemailer@6.9.13";
import { Buffer } from "node:buffer";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
function buildHtml(data) {
  const meta = data.metadata || {};
  const kpis = data.kpis || {};
  const risk = data.risk_transition || {
    labels: [],
    datasets: []
  };
  const disease = data.disease_demographics || {
    labels: [],
    counts: [],
    table: []
  };
  const perf = data.performance || {
    labels: [],
    current_q: [],
    prev_q: []
  };
  const dateStr = new Date().toLocaleString('en-GB', {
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
                    <span style="color: #1f4e6e; font-size: 24px; font-weight: bold; margin-top: 8px; text-align: center;">Hospital Patient Statistics</span>
                    <p style="font-size: 12px; color: #64748b; margin: 0; margin-top: 5px;">Report Generated: ${dateStr}</p>
                </div>
                <div style="width: 25%; display: flex; justify-content: flex-end;">
                    <img style="height: 70px; object-fit: contain;" src="${LOGO_FACULTY}" alt="Faculty Logo">
                </div>
            </div>
        </div>
    `;
  return `<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Hospital Patient Statistics | MediCloud</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels@2.2.0"></script>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #e2e8f0; color: #1e293b; padding: 40px 0; }

        .page {
            width: 210mm; min-height: 297mm; padding: 15mm 20mm;
            margin: 0 auto 30px; background: #fff; position: relative;
            box-shadow: 0 10px 40px rgba(0,0,0,0.15);
            border: 1px solid #d1d5db;
        }

        .header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 20px; border-bottom: 2px solid #154462; padding-bottom: 15px;
        }

        .page-title { text-align: center; margin: 20px 0 25px; }
        .page-title h1 { font-size: 18px; font-weight: 800; color: #154462; letter-spacing: -0.5px; }
        .page-title p { font-size: 12px; color: #64748b; font-weight: 600; margin-top: 5px; }

        .section-header {
            font-size: 14px; font-weight: 800; color: #154462;
            margin: 20px 0 12px;
        }

        table {
            width: 100%; border-collapse: collapse; font-size: 12px;
            margin-bottom: 20px; border-radius: 8px; overflow: hidden;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }
        th {
            background: #154462; color: #fff; padding: 10px 12px;
            text-align: center; font-weight: 700; border: 1px solid #0f3248;
        }
        td {
            padding: 9px 12px; border: 1px solid #e2e8f0;
            text-align: center; font-weight: 600; color: #334155;
            background: #f8fafc;
        }
        tr:nth-child(even) td { background: #eff6ff; }
        .highlight-row td { background: #dbeafe !important; font-weight: 800; color: #1e40af; }

        .chart-box {
            border: 1.5px solid #f1f5f9; border-radius: 16px;
            padding: 18px; text-align: center; margin-bottom: 22px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.03);
        }
        .chart-box h3 { font-size: 14px; font-weight: 800; color: #154462; margin-bottom: 5px; }
        .chart-box p { font-size: 12px; color: #64748b; margin-bottom: 14px; }

        .kpi-grid {
            display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 22px;
        }
        .kpi-card {
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 14px; text-align: center;
        }
        .kpi-card .value { font-size: 22px; font-weight: 900; color: #154462; }
        .kpi-card .label { font-size: 10px; font-weight: 700; color: #64748b; text-transform: uppercase; margin-top: 4px; letter-spacing: 0.5px; }

        .footer {
            position: absolute; bottom: 8mm; left: 10mm; right: 10mm;
            display: flex; justify-content: space-between; align-items: center;
            font-size: 14px; color: #3b6b8b; font-weight: bold;
            border-top: 1px solid #e2e8f0; padding-top: 8px;
        }

        @media print {
            body { background: #fff; padding: 0; }
            .page { margin: 0; box-shadow: none; border: none; page-break-after: always; }
        }
    </style>
</head>
<body>

<!-- ======== PAGE 1: RISK PROGRESSION ======== -->
<div class="page">
    ${HEADER_TEMPLATE}

    <div class="kpi-grid">
        <div class="kpi-card">
            <div class="value" style="color: #10b981;">${kpis.total_patients || 0}</div>
            <div class="label">Total Patients</div>
        </div>
        <div class="kpi-card">
            <div class="value" style="color: #ef4444;">${kpis.critical_ratio || '0%'}</div>
            <div class="label">Critical Risk Ratio</div>
        </div>
        <div class="kpi-card">
            <div class="value" style="color: #f59e0b;">${kpis.emergency_incidents || 0}</div>
            <div class="label">Emergency Incidents</div>
        </div>
        <div class="kpi-card">
            <div class="value" style="color: #3b82f6;">${kpis.preventive_screening || '0%'}</div>
            <div class="label">Preventive Screening</div>
        </div>
    </div>

    <div class="chart-box">
        <h3>Patient Risk Level Progression - Monthly Grouped Analysis</h3>
        <p>Tracking patient risk migration across the quarter to assess insurance liability.</p>
        <div style="height: 310px;">
            <canvas id="riskGroupedBar"></canvas>
        </div>
    </div>

    <div class="section-header">Monthly Risk Transition Summary</div>
    <table>
        <thead>
            <tr>
                <th>Month</th>
                <th>Low Risk</th>
                <th>Medium Risk</th>
                <th>High Risk</th>
                <th>Critical Risk</th>
            </tr>
        </thead>
        <tbody>
            ${risk.labels.map((lbl, i)=>{
    const low = risk.datasets.find((d)=>d.label === 'Low Risk')?.data[i] || 0;
    const med = risk.datasets.find((d)=>d.label === 'Medium Risk')?.data[i] || 0;
    const high = risk.datasets.find((d)=>d.label === 'High Risk')?.data[i] || 0;
    const crit = risk.datasets.find((d)=>d.label === 'Critical Risk')?.data[i] || 0;
    return `
                <tr>
                    <td>${lbl}</td>
                    <td>${low}</td>
                    <td>${med}</td>
                    <td>${high}</td>
                    <td>${crit}</td>
                </tr>
                `;
  }).join('')}
        </tbody>
    </table>

    <div class="footer">
        <span>Page 1 of 3</span>
        <span>MediCloud - Hospital Patient Statistics</span>
    </div>
</div>

<!-- ======== PAGE 2: DISEASE DISTRIBUTION ======== -->
<div class="page">
    <div class="page-title" style="margin-top: 10px;">
        <h1>Heart Disease Distribution Analytics</h1>
        <p>Patient Frequency &amp; Demographic Breakdown by Diagnosis Category</p>
    </div>

    <div class="chart-box" style="margin-top: 20px; margin-bottom: 22px; height: 380px; display: flex; flex-direction: column; justify-content: center;">
        <h3>Disease Frequency Distribution</h3>
        <p>Percentage of total patient population per diagnosis</p>
        <div style="flex: 1; min-height: 0;">
            <canvas id="diseaseDoughnut"></canvas>
        </div>
    </div>

    <div class="section-header">Disease Cohort Analysis</div>
    <table>
        <thead>
            <tr>
                <th>Diagnosis Category</th>
                <th>Avg. Patient Age</th>
                <th>Patient Count</th>
                <th>Severity Index (1-10)</th>
            </tr>
        </thead>
        <tbody>
            ${(disease.table || []).map((row)=>`
                <tr>
                    <td style="text-align: left; font-weight: 800;">${row.category}</td>
                    <td>${row.avg_age}</td>
                    <td>${row.count}</td>
                    <td>${row.severity}</td>
                </tr>
            `).join('')}
        </tbody>
    </table>

    <div class="footer">
        <span>Page 2 of 3</span>
        <span>MediCloud - Hospital Patient Statistics</span>
    </div>
</div>

<!-- ======== PAGE 3: EMERGENCY & PERFORMANCE ======== -->
<div class="page">
    <div class="page-title" style="margin-top: 10px;">
        <h1>Emergency Incidents &amp; Preventive Care</h1>
        <p>Hospital Performance &amp; Risk Mitigation Metrics - Q1 vs Q4 Comparison</p>
    </div>

    <div class="chart-box" style="margin-top: 15px;">
        <h3>Emergency Response &amp; Preventive Efficiency Score</h3>
        <p>Comparing current quarter against previous quarter performance across 5 KPIs.</p>
        <div style="height: 320px;">
            <canvas id="performanceHBar"></canvas>
        </div>
    </div>

    <div style="margin-top: 32px;">
        <h2 style="color: #1f4e6e; font-weight: bold; font-size: 20px; margin-bottom: 16px;">Comments:</h2>
        <div style="border: 1px solid #e5e7eb; padding: 24px; min-height: 100px; background-color: #ffffff; margin-bottom: 24px;">
            <p style="color: #6b7280; font-style: italic; font-size: 14px; margin: 0;">No additional comments for this coverage period.</p>
        </div>
    </div>

    <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-top: 32px; padding: 0 16px; padding-bottom: 20px;">
        <div style="font-weight: bold; color: #1f4e6e; font-size: 14px;">
            Physician Signature: <span style="font-weight: normal; letter-spacing: 0.2em; border-bottom: 2px dashed #9ca3af; display: inline-block; width: 192px; margin-left: 8px;"></span>
        </div>
    </div>

    <div class="footer">
        <span>Page 3 of 3</span>
        <span>MediCloud - Hospital Patient Statistics</span>
    </div>
</div>

<script>
    Chart.register(ChartDataLabels);
    Chart.defaults.font.family = "'Google Sans', 'Roboto', 'Arial', sans-serif";
    Chart.defaults.animation = false;

    const colors = ['#10b981', '#facc15', '#f97316', '#ef4444'];

    new Chart(document.getElementById('riskGroupedBar'), {
        type: 'bar',
        data: {
            labels: ${JSON.stringify(risk.labels)},
            datasets: ${JSON.stringify(risk.datasets)}.map((d, i) => {
                d.backgroundColor = colors[i % colors.length];
                d.borderRadius = 4;
                return d;
            })
        },
        options: {
            maintainAspectRatio: false,
            scales: {
                x: { grid: { display: false }, ticks: { font: { weight: '700', size: 10 } } },
                y: { title: { display: true, text: 'Number of Patients', font: { weight: '700', size: 11 } }, grid: { color: '#f1f5f9' }, ticks: { font: { size: 10 } } }
            },
            plugins: {
                legend: { position: 'bottom', labels: { usePointStyle: true, font: { weight: '600', size: 10 }, padding: 18 } },
                datalabels: { color: '#154462', font: { weight: '800', size: 10 }, anchor: 'end', align: 'top', formatter: v => v > 0 ? v : '' }
            }
        }
    });

    new Chart(document.getElementById('diseaseDoughnut'), {
        type: 'doughnut',
        data: {
            labels: ${JSON.stringify(disease.labels)},
            datasets: [{
                data: ${JSON.stringify(disease.counts)},
                backgroundColor: ['rgba(16,185,129,0.9)', 'rgba(250,204,21,0.9)', 'rgba(249,115,22,0.9)', 'rgba(239,68,68,0.9)'],
                borderColor: '#fff',
                borderWidth: 4,
                hoverOffset: 8
            }]
        },
        options: {
            maintainAspectRatio: false,
            cutout: '55%',
            plugins: {
                legend: { position: 'bottom', labels: { usePointStyle: true, font: { weight: '600', size: 10 }, padding: 18 } },
                datalabels: {
                    color: '#fff',
                    font: { weight: '900', size: 9 },
                    formatter: (val, ctx) => {
                        let sum = ctx.chart.data.datasets[0].data.reduce((a, b) => a + b, 0);
                        return ((val / sum) * 100).toFixed(0) + '%';
                    }
                }
            }
        }
    });

    new Chart(document.getElementById('performanceHBar'), {
        type: 'bar',
        data: {
            labels: ${JSON.stringify(perf.labels)},
            datasets: [
                { label: 'Current Quarter', data: ${JSON.stringify(perf.current_q)}, backgroundColor: '#154462', borderRadius: 4 },
                { label: 'Previous Quarter', data: ${JSON.stringify(perf.prev_q)}, backgroundColor: '#94a3b8', borderRadius: 4 }
            ]
        },
        options: {
            indexAxis: 'y',
            maintainAspectRatio: false,
            scales: {
                x: { max: 100, grid: { color: '#f1f5f9' }, title: { display: true, text: 'Performance Score (%)', font: { weight: '700', size: 11 } }, ticks: { font: { size: 10 } } },
                y: { grid: { display: false }, ticks: { font: { weight: '700', size: 10 } } }
            },
            plugins: {
                legend: { position: 'bottom', labels: { usePointStyle: true, font: { weight: '600', size: 10 }, padding: 18 } },
                datalabels: { anchor: 'end', align: 'end', color: '#154462', font: { weight: '800', size: 10 }, formatter: v => v + '%' }
            }
        }
    });
</script>
</body>
</html>`;
}
serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: corsHeaders
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const hospitalId = url.searchParams.get('hospital_id') || null;
    const { data: reportData, error: dbError } = await supabase.rpc('get_hospital_patient_statistics', {
      p_hospital_id: hospitalId
    });
    if (dbError) throw dbError;
    const html = buildHtml(reportData);
    if (url.searchParams.get('format') === 'html') {
      return new Response(html, {
        headers: {
          ...corsHeaders,
          'Content-Type': 'text/html'
        }
      });
    }
    // PDF Generation
    const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '30e65d0d-71c8-483c-8a7c-d09bbd0eed1a';
    const pdfResponse = await fetch('https://v2.api2pdf.com/chrome/pdf/html', {
      method: 'POST',
      headers: {
        'Authorization': API2PDF_KEY,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        html,
        inline: true,
        fileName: 'Hospital_Patient_Statistics.pdf',
        options: {
          printBackground: true,
          format: 'A4',
          margin: {
            top: '0mm',
            right: '0mm',
            bottom: '0mm',
            left: '0mm'
          },
          delay: 2000,
          puppeteerWaitForMethod: 'networkidle0'
        }
      })
    });
    if (!pdfResponse.ok) throw new Error('PDF generation failed: ' + await pdfResponse.text());
    const pdfResult = await pdfResponse.json();
    const pdfBinary = await fetch(pdfResult.FileUrl).then((res)=>res.arrayBuffer());
    // Upload to Storage ONLY (no system_reports insert)
    const dateStr = new Date().toISOString().split('T')[0];
    const fileName = `hospital_statistics/${hospitalId || 'all'}/report_${dateStr}_${Date.now()}.pdf`;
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
        subject: `[To: ${GAHI_EMAIL}] Hospital Patient Statistics - ${dateStr}`,
        html: `
                    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                        <h2 style="color: #154462;">MediCloud — Hospital Patient Statistics</h2>
                        <p>Dear General Authority for Health Insurance (GAHI),</p>
                        <p>
                            Please find attached the <strong>Hospital Patient Statistics Report</strong>
                            for <strong>${dateStr}</strong>${hospitalId ? ` — Hospital: <strong>${hospitalId}</strong>` : ''}.
                        </p>
                        <p>This report includes:</p>
                        <ul>
                            <li>Patient Risk Level Progression &amp; Monthly Transition Summary</li>
                            <li>Heart Disease Distribution Analytics &amp; Cohort Analysis</li>
                            <li>Emergency Incidents &amp; Preventive Care Performance</li>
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
            filename: `Hospital_Patient_Statistics_${dateStr}.pdf`,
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
