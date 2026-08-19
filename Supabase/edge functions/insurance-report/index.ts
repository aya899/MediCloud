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
  const page1 = data.page_1 || {};
  const page2 = data.page_2 || [];
  const page3 = data.page_3 || {};
  // Chart Data Preparation
  const sLow = page1.start_q?.severity_counts?.low || 0;
  const sMed = page1.start_q?.severity_counts?.medium || 0;
  const sHigh = page1.start_q?.severity_counts?.high || 0;
  const sCrit = page1.start_q?.severity_counts?.critical || 0;
  const sTotal = page1.start_q?.total_patients || 1;
  const eLow = page1.end_q?.severity_counts?.low || 0;
  const eMed = page1.end_q?.severity_counts?.medium || 0;
  const eHigh = page1.end_q?.severity_counts?.high || 0;
  const eCrit = page1.end_q?.severity_counts?.critical || 0;
  const eTotal = page1.end_q?.total_patients || 1;
  // Page 2 Data
  const diagLabels = page2.slice(0, 7).map((d)=>d.diagnosis);
  const diagCounts = page2.slice(0, 7).map((d)=>d.patient_count);
  // Page 3 Data
  const monthlyMetrics = page3.monthly_metrics || [];
  const months = monthlyMetrics.map((m)=>m.month_name.trim());
  const emergencies = monthlyMetrics.map((m)=>m.total_emergencies);
  const admissions = monthlyMetrics.map((m)=>m.admissions);
  const fatalities = monthlyMetrics.map((m)=>m.fatalities);
  const responseTimes = monthlyMetrics.map((m)=>m.avg_response_time);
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
                    <span style="color: #1f4e6e; font-size: 24px; font-weight: bold; margin-top: 8px; text-align: center;">Insurance Report</span>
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
    <title>Insurance Health Report | ${meta.quarter} ${meta.year}</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels@2.2.0"></script>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Google+Sans:wght@400;500;700&display=swap');
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Google Sans', 'Roboto', 'Arial', sans-serif; background: #f0f2f5; color: #1e293b; line-height: 1.4; }
        .page { width: 210mm; height: 297mm; padding: 15mm; margin: 0 auto 0mm; background: #fff; position: relative; overflow: hidden; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; border-bottom: 2px solid #e2e8f0; padding-bottom: 15px; }
        .header img { height: 80px; object-fit: contain; }
        .title-box { margin-bottom: 25px; }
        .title-box h1 { font-size: 26px; font-weight: 800; color: #154462; margin-bottom: 8px; }
        .title-box h2 { font-size: 17px; font-weight: 600; color: #64748b; }

        .chart-row { display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 25px; padding: 0 40px; }
        .chart-container { position: relative; width: 320px; height: 320px; padding: 10px; }
        .chart-label { text-align: center; font-weight: 700; color: #154462; margin-bottom: 5px; font-size: 15px; }
        
        .patients-center { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); text-align: center; }
        .patients-count { font-size: 20px; font-weight: 800; color: #154462; display: block; }
        .patients-text { font-size: 11px; color: #64748b; font-weight: 600; }

        .chart-legend-text { text-align: center; font-size: 9px; color: #94a3b8; font-style: italic; margin-bottom: 15px; font-weight: 500; }
        .figure-caption { text-align: center; font-weight: 700; color: #1e293b; font-size: 13px; margin-bottom: 30px; }

        table { width: 100%; border-collapse: collapse; margin-top: 60px; font-size: 12px; border-radius: 8px; overflow: hidden; border: 1px solid #154462; }
        th { background: #154462; color: #fff; padding: 12px; text-align: left; font-weight: 700; }
        td { border: 1px solid rgba(21, 68, 98, 0.2); padding: 12px; font-weight: 600; color: #1e293b; background: #e0f2fe; }
        tr td:first-child { font-weight: 800; }

        .footer { position: absolute; bottom: 8mm; left: 10mm; right: 10mm; display: flex; justify-content: space-between; font-size: 14px; color: #3b6b8b; font-weight: bold; border-top: 1px solid #e2e8f0; padding-top: 8px; }
        .footer b { color: #3b6b8b; }

        .bar-container { height: 320px; margin-bottom: 25px; padding: 20px; border: 1px solid #f1f5f9; border-radius: 12px; }

        .comments-box { border: 1px solid #e5e7eb; padding: 24px; min-height: 100px; background-color: #ffffff; margin-bottom: 24px; }
        .comments-box p { color: #6b7280; font-style: italic; font-size: 14px; margin: 0; }

        @media print { body { background: #fff; } .page { margin: 0; box-shadow: none; page-break-after: always; } }
    </style>
</head>
<body>

    <!-- PAGE 1 -->
    <div class="page">
        ${HEADER_TEMPLATE}
        <div class="title-box" style="text-align: center;">
            <h1>Patient Severity Distribution</h1>
        </div>

        <div class="chart-row">
            <div>
                <div class="chart-label">Start of Quarter</div>
                <div class="chart-container">
                    <canvas id="chartStart"></canvas>
                    <div class="patients-center">
                        <span class="patients-count">${sTotal}</span>
                        <span class="patients-text">Patients</span>
                    </div>
                </div>
            </div>
            <div>
                <div class="chart-label">End of Quarter</div>
                <div class="chart-container">
                    <canvas id="chartEnd"></canvas>
                    <div class="patients-center">
                        <span class="patients-count">${eTotal}</span>
                        <span class="patients-text">Patients</span>
                    </div>
                </div>
            </div>
        </div>

        <div class="chart-legend-text">
            Critical = ACS | High = Stable Angina + Heart Failure Exacerbation | Medium = Arrhythmia | Low = No Acute Event
        </div>
        <div class="figure-caption">Figure 1: Patient Severity comparison by quarter</div>

        <table>
            <thead>
                <tr>
                    <th style="width: 15%">Severity</th>
                    <th style="width: 45%">Diagnosis(es)</th>
                    <th style="width: 15%">Start Q</th>
                    <th style="width: 15%">End Q</th>
                    <th style="width: 10%">Change</th>
                </tr>
            </thead>
            <tbody>
                ${[
    {
      label: 'Low',
      desc: 'No Acute Event',
      s: sLow,
      e: eLow
    },
    {
      label: 'Medium',
      desc: 'Arrhythmia',
      s: sMed,
      e: eMed
    },
    {
      label: 'High',
      desc: 'Stable Angina + HF Exacerbation',
      s: sHigh,
      e: eHigh
    },
    {
      label: 'Critical',
      desc: 'ACS',
      s: sCrit,
      e: eCrit
    }
  ].filter((r)=>r.s > 0 || r.e > 0).map((r)=>`
                    <tr>
                        <td>${r.label}</td>
                        <td>${r.desc}</td>
                        <td>${r.s}</td>
                        <td>${r.e}</td>
                        <td>${r.e - r.s} ${r.e - r.s > 0 ? '(Up)' : r.e - r.s < 0 ? '(Down)' : ''}</td>
                    </tr>
                `).join('')}
            </tbody>
        </table>

        <div class="footer">
            <span>Page 1 of 3</span>
            <span>MediCloud - Insurance Report</span>
        </div>
    </div>

    <!-- PAGE 2 -->
    <div class="page">
        <div class="title-box">
            <h1>Heart Condition Distribution</h1>
            <h2>Condition Frequency based on Diagnostic Sessions</h2>
        </div>

        <div class="bar-container">
            <canvas id="chartConditions"></canvas>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Diagnosis</th>
                    <th>Severity</th>
                    <th>Patients</th>
                    <th>% of Total</th>
                    <th>Avg Age</th>
                </tr>
            </thead>
            <tbody>
                ${page2.map((d)=>`
                    <tr>
                        <td style="font-weight:700">${d.diagnosis}</td>
                        <td>${d.severity}</td>
                        <td>${d.patient_count}</td>
                        <td>${d.pct}%</td>
                        <td>${d.avg_age}</td>
                    </tr>
                `).join('')}
            </tbody>
        </table>

        <div class="footer">
            <span>Page 2 of 3</span>
            <span>MediCloud - Insurance Report</span>
        </div>
    </div>

    <!-- PAGE 3 -->
    <div class="page">
        <div class="title-box">
            <h1>Emergency Events Summary</h1>
            <h2>Quarterly Incident & Response Performance</h2>
        </div>

        <div class="bar-container">
            <canvas id="chartEmergency"></canvas>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Month</th>
                    <th>Total Emergencies</th>
                    <th>Avg Response Time</th>
                    <th>Hospital Admissions</th>
                    <th>Fatalities</th>
                </tr>
            </thead>
            <tbody>
                ${monthlyMetrics.map((m)=>`
                    <tr>
                        <td>${m.month_name}</td>
                        <td>${m.total_emergencies}</td>
                        <td>${m.avg_response_time} min</td>
                        <td>${m.admissions}</td>
                        <td>${m.fatalities}</td>
                    </tr>
                `).join('')}
                <tr style="background:#e2e8f0; font-weight:800; color:#154462">
                    <td>Quarter Total</td>
                    <td>${emergencies.reduce((a, b)=>a + b, 0)}</td>
                    <td>${Math.round(responseTimes.reduce((a, b)=>a + b, 0) / (responseTimes.length || 1))} min</td>
                    <td>${admissions.reduce((a, b)=>a + b, 0)}</td>
                    <td>${fatalities.reduce((a, b)=>a + b, 0)}</td>
                </tr>
            </tbody>
        </table>

        <div style="margin-top: 32px;">
            <h2 style="color: #1f4e6e; font-weight: bold; font-size: 20px; margin-bottom: 16px;">Comments:</h2>
            <div class="comments-box">
                <p>No additional comments for this coverage period.</p>
            </div>
        </div>

        <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-top: 32px; padding: 0 16px; padding-bottom: 20px;">
            <div style="font-weight: bold; color: #1f4e6e; font-size: 14px;">
                Physician Signature: <span style="font-weight: normal; letter-spacing: 0.2em; border-bottom: 2px dashed #9ca3af; display: inline-block; width: 192px; margin-left: 8px;"></span>
            </div>
        </div>

        <div class="footer">
            <span>Page 3 of 3</span>
            <span>MediCloud - Insurance Report</span>
        </div>
    </div>

    <script>
        Chart.register(ChartDataLabels);
        Chart.defaults.font.family = "'Google Sans', 'Roboto', 'Arial', sans-serif";
        Chart.defaults.color = "#64748b";
        Chart.defaults.animation = false;

        const colors_all = ['#22c55e', '#facc15', '#f97316', '#ef4444']; // Green, Yellow, Orange, Red
        const labels_all = ['Low', 'Medium', 'High', 'Critical'];

        const donutOptions = (total) => ({
            rotation: -15, // Rotate a bit to avoid top-center overlap
            layout: { padding: { top: 70, bottom: 50, left: 70, right: 70 } },
            plugins: {
                legend: { display: false },
                datalabels: {
                    display: true,
                    labels: {
                        name: {
                            align: 'end',
                            anchor: 'end',
                            color: '#64748b',
                            font: { size: 12, weight: '800' },
                            formatter: (value, ctx) => ctx.chart.data.labels[ctx.dataIndex] === 'No Data' ? '' : ctx.chart.data.labels[ctx.dataIndex],
                            offset: 25
                        },
                        value: {
                            align: 'center',
                            anchor: 'center',
                            color: '#fff',
                            font: { size: 11, weight: '900' },
                            formatter: (value, ctx) => ctx.chart.data.labels[ctx.dataIndex] === 'No Data' ? '' : (value > 0 ? (Math.round(value / total * 1000) / 10) + '%' : '')
                        }
                    }
                }
            }
        });

        // Helper to filter 0 values
        const filterData = (data) => {
            const filteredData = [];
            const filteredLabels = [];
            const filteredColors = [];
            data.forEach((val, i) => {
                if (val > 0) {
                    filteredData.push(val);
                    filteredLabels.push(labels_all[i]);
                    filteredColors.push(colors_all[i]);
                }
            });
            if (filteredData.length === 0) {
                filteredData.push(1);
                filteredLabels.push('No Data');
                filteredColors.push('#e2e8f0');
            }
            return { filteredData, filteredLabels, filteredColors };
        };

        // Chart 1: Start Q
        const sFiltered = filterData([${sLow}, ${sMed}, ${sHigh}, ${sCrit}]);
        new Chart(document.getElementById('chartStart'), {
            type: 'doughnut',
            data: {
                labels: sFiltered.filteredLabels,
                datasets: [{
                    data: sFiltered.filteredData,
                    backgroundColor: sFiltered.filteredColors,
                    borderWidth: 2,
                    borderColor: '#fff',
                    cutout: '60%'
                }]
            },
            options: donutOptions(${sTotal})
        });

        // Chart 2: End Q
        const eFiltered = filterData([${eLow}, ${eMed}, ${eHigh}, ${eCrit}]);
        new Chart(document.getElementById('chartEnd'), {
            type: 'doughnut',
            data: {
                labels: eFiltered.filteredLabels,
                datasets: [{
                    data: eFiltered.filteredData,
                    backgroundColor: eFiltered.filteredColors,
                    borderWidth: 2,
                    borderColor: '#fff',
                    cutout: '60%'
                }]
            },
            options: donutOptions(${eTotal})
        });

        // Chart 3: Conditions (Horizontal Bar)
        new Chart(document.getElementById('chartConditions'), {
            type: 'bar',
            data: {
                labels: ${JSON.stringify(diagLabels)},
                datasets: [{
                    label: 'Number of Patients',
                    data: ${JSON.stringify(diagCounts)},
                    backgroundColor: ['#22c55e', '#facc15', '#f97316', '#f97316', '#ef4444'],
                    borderRadius: 8,
                    barThickness: 30
                }]
            },
            options: {
                indexAxis: 'y',
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { x: { grid: { display: false } }, y: { grid: { display: false } } }
            }
        });

        // Chart 4: Emergency Summary (Combo)
        new Chart(document.getElementById('chartEmergency'), {
            type: 'bar',
            data: {
                labels: ${JSON.stringify(months)},
                datasets: [
                    { label: 'Total Emergencies', data: ${JSON.stringify(emergencies)}, backgroundColor: '#ef4444' },
                    { label: 'Admissions', data: ${JSON.stringify(admissions)}, backgroundColor: '#facc15' },
                    { label: 'Avg Response Time', data: ${JSON.stringify(responseTimes)}, type: 'line', borderColor: '#154462', yAxisID: 'y1', pointRadius: 5, fill: false }
                ]
            },
            options: {
                maintainAspectRatio: false,
                scales: {
                    y: { beginAtZero: true, title: { display: true, text: 'Number of Events' } },
                    y1: { beginAtZero: true, position: 'right', title: { display: true, text: 'Time (min)' }, grid: { display: false } }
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
    // 1. Fetch data from RPC
    const { data: reportData, error: dbError } = await supabase.rpc('get_insurance_report_data');
    if (dbError) throw dbError;
    // 2. Generate HTML
    const html = buildHtml(reportData);
    const url = new URL(req.url);
    if (url.searchParams.get('format') === 'json') {
      return new Response(JSON.stringify(reportData), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    if (url.searchParams.get('format') === 'html') {
      return new Response(html, {
        headers: {
          ...corsHeaders,
          'Content-Type': 'text/html'
        }
      });
    }
    // 3. Convert to PDF using API2PDF
    const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '3162c591-127f-4412-bc3c-ec515ec52f6f';
    const pdfResponse = await fetch('https://v2.api2pdf.com/chrome/pdf/html', {
      method: 'POST',
      headers: {
        'Authorization': API2PDF_KEY,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        html,
        inline: true,
        fileName: `Insurance_Health_Report_${reportData.metadata.quarter}.pdf`,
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
    // 4. Save to Storage
    const fileName = `insurance_reports/${reportData.metadata.year}/${reportData.metadata.quarter}/report_${Date.now()}.pdf`;
    const { error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
      contentType: 'application/pdf',
      upsert: true
    });
    if (uploadError) throw new Error(`Storage Upload Failed: ${uploadError.message}`);
    // 5. Index in system_reports table
    let baseUrl = Deno.env.get('SUPABASE_URL') ?? '';
    // Fix for local development: map internal Docker URL to accessible localhost URL
    if (baseUrl.includes('kong') || baseUrl.includes('internal')) {
      baseUrl = 'http://localhost:54321';
    }
    const publicPdfUrl = `${baseUrl}/storage/v1/object/public/system-reports/${fileName}`;
    const { error: insertError } = await supabase.from('system_reports').insert({
      report_type: 'insurance_reports',
      file_url: publicPdfUrl,
      title: `Insurance Health Report - ${reportData.metadata.quarter} ${reportData.metadata.year}`,
      hospital_id: null
    });
    if (insertError) throw new Error(`DB Insert Failed: ${insertError.message}`);
    // 6. Send Email with PDF attachment via Nodemailer
    const SMTP_HOST = Deno.env.get('SMTP_HOST') || 'smtp.gmail.com';
    const SMTP_PORT = parseInt(Deno.env.get('SMTP_PORT') || '465');
    const SMTP_USER = Deno.env.get('SMTP_USER') || '';
    const SMTP_PASS = Deno.env.get('SMTP_PASS') || '';
    const EMAIL_TO = Deno.env.get('INSURANCE_EMAIL_TO') || SMTP_USER;
    const EMAIL_FROM = Deno.env.get('SMTP_FROM') || `"MediCloud Reports" <${SMTP_USER}>`;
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
      // Attach the PDF binary directly
      const pdfBuffer = Buffer.from(pdfBinary);
      await transporter.sendMail({
        from: EMAIL_FROM,
        to: EMAIL_TO,
        subject: `Insurance Health Report - ${reportData.metadata.quarter} ${reportData.metadata.year}`,
        html: `
                    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                        <h2 style="color: #154462;">MediCloud - Insurance Report</h2>
                        <p>Dear Insurance Team,</p>
                        <p>
                            Please find attached the <strong>Insurance Health Report</strong> 
                            for <strong>${reportData.metadata.quarter} ${reportData.metadata.year}</strong>.
                        </p>
                        <p>This report includes:</p>
                        <ul>
                            <li>Patient Severity Distribution (Start vs End of Quarter)</li>
                            <li>Heart Condition Distribution Analytics</li>
                            <li>Emergency Events Summary &amp; Response Performance</li>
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
            filename: `Insurance_Health_Report_${reportData.metadata.quarter}_${reportData.metadata.year}.pdf`,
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
