// @ts-nocheck
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: corsHeaders
  });
  try {
    const url = new URL(req.url);
    const patientId = url.searchParams.get('patient_id');
    const isPdf = url.searchParams.get('pdf') === 'true';
    if (!patientId) throw new Error("patient_id is required");
    const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? '';
    const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const { data: reportData, error: dbError } = await supabase.rpc('get_medicloud_report_data', {
      p_patient_id: patientId
    });
    if (dbError) {
      console.error("Database Error:", dbError.message);
      throw new Error("Database Error: " + dbError.message);
    }
    // --- Logo URLs ---
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    // --- Extract data from get_medicloud_report_data ---
    const patient = reportData?.patient || {};
    const clean_patient_id = patientId.substring(0, 8);
    const doctor = reportData?.doctor || {};
    const doctorName = doctor.first_name ? `${doctor.first_name} ${doctor.last_name || ''}`.trim() : "N/A";
    // Readings from the SQL function
    const readings = reportData?.readings || [];
    // Compute alerts: readings with heart_rate > 100
    const alertReadings = readings.filter((r)=>r.heart_rate > 100);
    // Compute stats from readings
    const averageHR = readings.length > 0 ? Math.round(readings.reduce((acc, curr)=>acc + curr.heart_rate, 0) / readings.length) : "0";
    const peakHR = readings.length > 0 ? Math.max(...readings.map((r)=>r.heart_rate)) : "0";
    const condition = alertReadings.length > 0 ? "Critical" : "Stable";
    // --- Build HTML ---
    const html = `<!DOCTYPE html>
<html lang="en" dir="ltr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Comprehensive Remote Patient Monitoring Assessment - ${patient.first_name || ''} ${patient.last_name || ''}</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: #f0f2f5;
            color: #1a202c;
            padding: 40px;
        }
        .report-container {
            max-width: 950px;
            margin: 10px auto;
            background: white;
            padding: 15px 30px;
            border-radius: 12px;
        }
        .report-header {
            display: flex;
            justify-content: space-around;
            align-items: center;
            padding: 10px 0;
            margin-bottom: 15px;
            width: 100%;
        }
        .patient-info {
            display: flex;
            justify-content: space-between;
            gap: 10px;
            background: #f7fafc;
            padding: 12px 20px;
            border-radius: 8px;
            margin-bottom: 15px;
        }
        .stat-box {
            border: 1px solid #e2e8f0;
            padding: 15px;
            border-radius: 10px;
            text-align: center;
        }
        .stat-value { font-size: 20px; font-weight: bold; color: #2d3748; }
        .stat-label { font-size: 12px; color: #718096; text-transform: uppercase; }
        .section-title {
            font-size: 18px;
            font-weight: 700;
            margin: 30px 0 15px;
            color: #2d3748;
            display: flex;
            align-items: center;
        }
        .section-title::before {
            content: '';
            width: 4px;
            height: 20px;
            background: #4299e1;
            margin-right: 10px;
            border-radius: 2px;
        }
        .chart-wrapper {
            height: 250px;
            margin-bottom: 20px;
        }
        @media print {
            body { padding: 0; background: white; }
            .report-container { box-shadow: none; margin: 0; padding: 10px 20px; }
            .page-break { page-break-before: always; }
        }
    </style>
</head>
<body>
    <div class="report-container">

        <!-- Header with logos -->
        <div class="report-header">
            <img src="${mtiLogo}" style="height: 60px; object-fit: contain;" alt="MTI Logo">
            <div style="text-align: center; display: flex; flex-direction: column; align-items: center;">
                <img src="${projectLogo}" style="height: 65px; margin-bottom: 5px; object-fit: contain;" alt="Project Logo">
            </div>
            <img src="${facultyLogo}" style="height: 60px; object-fit: contain;" alt="Faculty Logo">
        </div>

        <!-- Report Title -->
        <div style="text-align: center; padding: 10px 0 5px 0;">
            <h1 style="margin: 0 0 8px 0; font-family: 'Helvetica Neue', Arial, sans-serif; font-size: 30px; font-weight: 700; letter-spacing: 0.5px; color: #1F4E79;">Remote Patient Monitoring</h1>
            <div style="font-family: 'Helvetica Neue', Arial, sans-serif; font-size: 15px; color: #64748b; margin-bottom: 14px;">Observation Period: Last 14 Days</div>
            <hr style="border: none; border-top: 2px solid #94a3b8; margin: 0 0 20px 0;">
        </div>

        <!-- Patient Info -->
        <div class="patient-info" style="display: flex; justify-content: space-between; align-items: flex-start; gap: 20px;">
            <div style="flex: 1;">
                <div style="font-size: 11px; color: #718096; text-transform: capitalize; margin-bottom: 4px;">Patient name</div>
                <div style="font-size: 16px; font-weight: bold; color: #2d3748;">
                    ${patient.first_name || ''} ${patient.last_name || ''}
                </div>
            </div>
            <div style="flex: 1.5;">
                <div style="font-size: 11px; color: #718096; text-transform: capitalize; margin-bottom: 4px;">Patient ID</div>
                <div style="font-size: 14px; font-weight: bold; color: #2d3748; font-family: monospace;">
                    #${clean_patient_id}
                </div>
            </div>
            <div style="flex: 1; text-align: right;">
                <div style="font-size: 11px; color: #718096; text-transform: capitalize; margin-bottom: 4px; letter-spacing: 0.5px;">
                    Responsible doctor
                </div>
                <div style="font-size: 15px; font-weight: bold; color: #2d3748; text-transform: capitalize;">
                    ${doctorName}
                </div>
            </div>
        </div>

        <!-- Vitals Statistics -->
        <div class="section-title">Vitals Statistics (Last 14 Days)</div>
        <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 15px; margin-bottom: 30px;">
            <div class="stat-box">
                <div class="stat-value">${averageHR} <small>BPM</small></div>
                <div class="stat-label">Average HR</div>
            </div>
            <div class="stat-box">
                <div class="stat-value" style="color: #e53e3e;">${peakHR} <small>BPM</small></div>
                <div class="stat-label">Peak HR</div>
            </div>
            <div class="stat-box">
                <div class="stat-value" style="color: #38a169;">${condition}</div>
                <div class="stat-label">Condition</div>
            </div>
        </div>

        <!-- Heart Rate Chart -->
        <div class="section-title">Heart Rate Performance</div>
        <div class="chart-wrapper"><canvas id="hrChart"></canvas></div>

        <!-- Important Alerts -->
        <div class="section-title" style="margin-top: 20px; color: #e53e3e;">Important Alerts</div>
        <div style="background: #fff5f5; border-radius: 12px; border: 1px solid #feb2b2; overflow: hidden; margin-bottom: 20px;">
            <table style="width: 100%; border-collapse: collapse; text-align: left;">
                <thead>
                    <tr style="background-color: #fff1f1;">
                        <th style="padding: 10px 15px; font-size: 12px; color: #c53030; text-transform: capitalize; border-bottom: 1px solid #feb2b2;">Date &amp; time</th>
                        <th style="padding: 10px 15px; font-size: 12px; color: #c53030; text-transform: capitalize; border-bottom: 1px solid #feb2b2;">Reading</th>
                        <th style="padding: 10px 15px; font-size: 12px; color: #c53030; text-transform: capitalize; border-bottom: 1px solid #feb2b2;">Severity</th>
                    </tr>
                </thead>
                <tbody>
                    ${alertReadings.length > 0 ? alertReadings.map((r)=>`
                    <tr>
                        <td style="padding: 10px 15px; font-size: 13px; color: #c53030;">
                            ${new Date(r.created_at).toLocaleString('en-US', {
        month: 'short',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      })}
                        </td>
                        <td style="padding: 10px 15px; font-size: 13px; font-weight: bold; color: #c53030;">
                            ${r.heart_rate} Bpm
                        </td>
                        <td style="padding: 10px 15px;">
                            <span style="background: #e53e3e; color: white; padding: 2px 8px; border-radius: 4px; font-size: 10px; font-weight: bold; text-transform: capitalize;">
                                High risk
                            </span>
                        </td>
                    </tr>
                    `).join('') : `<tr><td colspan="3" style="padding: 15px; text-align: center; color: #fc8181; font-size: 13px;">No critical alerts detected</td></tr>`}
                </tbody>
            </table>
        </div>

        <!-- Detailed Readings -->
        <div class="page-break"></div>
        <div class="section-title" style="margin-top: 10px;">Detailed Readings History</div>
        <div style="background: white; border-radius: 12px; box-shadow: 0 4px 6px rgba(0,0,0,0.05); overflow: hidden; border: 1px solid #e2e8f0; margin-bottom: 30px;">
            <table style="width: 100%; border-collapse: collapse; text-align: left;">
                <thead>
                    <tr style="background-color: #f8fafc;">
                        <th style="padding: 12px 15px; font-size: 11px; color: #718096; text-transform: capitalize; border-bottom: 2px solid #edf2f7;">Date &amp; Time</th>
                        <th style="padding: 12px 15px; font-size: 11px; color: #718096; text-transform: capitalize; border-bottom: 2px solid #edf2f7;">Heart Rate</th>
                        <th style="padding: 12px 15px; font-size: 11px; color: #718096; text-transform: capitalize; border-bottom: 2px solid #edf2f7;">Status</th>
                    </tr>
                </thead>
                <tbody>
                    ${readings && readings.length > 0 ? readings.map((r)=>`
                    <tr style="border-bottom: 1px solid #edf2f7;">
                        <td style="padding: 12px 15px; font-size: 13px; color: #4a5568;">
                            ${new Date(r.created_at).toLocaleString('en-US', {
        month: 'short',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      })}
                        </td>
                        <td style="padding: 12px 15px; font-size: 14px; font-weight: bold; color: ${r.heart_rate > 100 ? '#e53e3e' : '#2d3748'};">
                            ${r.heart_rate} <span style="font-size: 10px; font-weight: normal; color: #a0aec0;">BPM</span>
                        </td>
                        <td style="padding: 12px 15px;">
                            <span style="display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 10px; font-weight: bold;
                                background-color: ${r.heart_rate > 100 ? '#fff5f5' : '#f0fff4'};
                                color: ${r.heart_rate > 100 ? '#c53030' : '#2f855a'}; border: 1px solid ${r.heart_rate > 100 ? '#feb2b2' : '#c6f6d5'};">
                                ${r.heart_rate > 100 ? 'HIGH' : 'NORMAL'}
                            </span>
                        </td>
                    </tr>
                    `).join('') : '<tr><td colspan="3" style="padding: 20px; text-align: center;">No data</td></tr>'}
                </tbody>
            </table>
        </div>

        <!-- Footer Block -->
        <div style="margin-top: 40px; font-size: 13px; color: #334155;">
            <div style="font-weight: 700; color: #334155; margin-bottom: 8px;">Comments:</div>
            <div style="background-color: #ffffff; padding: 15px; border-radius: 6px; border: 1px solid #cbd5e1; min-height: 60px; margin-bottom: 20px; font-size: 13px; color: #334155;">
                ${readings && readings.length > 0 && readings[0].data_quality_notes ? readings[0].data_quality_notes : ''}
            </div>

            <hr style="border: none; border-top: 1px solid #cbd5e1; margin-bottom: 18px;">

            <div style="display: flex; justify-content: space-between; align-items: center;">
                <div style="display: flex; align-items: center;">
                    <span style="font-weight: 700; color: #334155; font-size: 13px; margin-right: 15px;">Doctor's Signature:</span>
                    <span style="font-style: italic; color: #334155; font-size: 16px; font-weight: 500;">Dr. ${doctorName}</span>
                </div>
                <div style="color: #64748b; font-size: 12px; text-align: right; line-height: 1.5;">
                    Report Generated:<br>
                    ${new Date().toLocaleString('en-US', {
      month: 'numeric',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit',
      second: '2-digit',
      hour12: true
    })}
                </div>
            </div>

        </div>

    </div><!-- end .report-container -->

    <script>
        const heartReadings = ${JSON.stringify(readings.length > 0 ? readings.map((r)=>r.heart_rate) : [])};
        const dateLabels = ${JSON.stringify(readings.length > 0 ? readings.map((r)=>new Date(r.created_at).toLocaleDateString('en-US', {
        month: 'short',
        day: 'numeric'
      })) : [])};

        new Chart(document.getElementById('hrChart'), {
            type: 'line',
            data: {
                labels: dateLabels,
                datasets: [
                    {
                        label: 'Heart Rate (BPM)',
                        data: heartReadings,
                        borderColor: '#4299e1',
                        backgroundColor: 'rgba(66, 153, 225, 0.1)',
                        borderWidth: 3,
                        pointRadius: 6,
                        pointBackgroundColor: heartReadings.map(hr => hr > 100 ? '#e53e3e' : '#4299e1'),
                        tension: 0.4,
                        fill: true
                    },
                    {
                        label: 'Risk Threshold (100 BPM)',
                        data: new Array(heartReadings.length).fill(100),
                        borderColor: '#e53e3e',
                        borderDash: [5, 5],
                        borderWidth: 2,
                        pointRadius: 0,
                        fill: false
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: true, position: 'top' }
                },
                scales: {
                    x: { title: { display: true, text: 'Days of Observation', font: { weight: 'bold' } } },
                    y: { title: { display: true, text: 'Beats Per Minute (BPM)', font: { weight: 'bold' } }, suggestedMin: 50, suggestedMax: 140 }
                }
            }
        });


    </script>
</body>
</html>`;
    // --- PDF Generation via api2pdf ---
    if (isPdf) {
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '6d3eee18-3598-4080-8f4a-91e5590d7a5b';
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: html,
          inline: true,
          fileName: `Report_${clean_patient_id}.pdf`,
          options: {
            printBackground: true,
            format: "A4",
            delay: 5000,
            displayHeaderFooter: true,
            headerTemplate: "<span></span>",
            footerTemplate: "<div style='width: 100%; margin: 0 40px; border-top: 1px solid #cbd5e1; padding-top: 10px; font-size: 11px; font-family: sans-serif; color: #64748b; display: flex; justify-content: space-between;'><span style='text-align: left;'>MediCloud System - Confidential Report</span><span style='text-align: right;'>Page <span class='pageNumber'></span> of <span class='totalPages'></span></span></div>",
            marginTop: "20px",
            marginBottom: "40px"
          }
        })
      });
      if (!api2pdfResponse.ok) {
        const errText = await api2pdfResponse.text().catch(()=>'Unknown error');
        throw new Error(`PDF Conversion Failed (${api2pdfResponse.status}): ${errText}`);
      }
      const pdfResult = await api2pdfResponse.json();
      if (!pdfResult?.FileUrl) {
        throw new Error("PDF Conversion returned no file URL");
      }
      const pdfFetchResponse = await fetch(pdfResult.FileUrl);
      if (!pdfFetchResponse.ok) {
        throw new Error(`Failed to download generated PDF (${pdfFetchResponse.status})`);
      }
      const pdfBinary = await pdfFetchResponse.arrayBuffer();
      // Upload to Supabase Storage
      const fileName = `patient-medical-report/${patientId}/report_${Date.now()}.pdf`;
      const { error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) {
        throw new Error("Storage upload failed: " + uploadError.message);
      }
      // Record in the reports table
      const publicPdfUrl = `${SUPABASE_URL}/storage/v1/object/public/system-reports/${fileName}`;
      await supabase.from('system_reports').insert([
        {
          patient_id: patientId,
          report_type: 'patient-medical-report',
          file_url: publicPdfUrl,
          title: "Generated PDF Report"
        }
      ]);
      return new Response(pdfBinary, {
        headers: {
          ...corsHeaders,
          "Content-Type": "application/pdf"
        }
      });
    }
    // --- Return HTML ---
    return new Response(html, {
      headers: {
        ...corsHeaders,
        "Content-Type": "text/html; charset=utf-8"
      }
    });
  } catch (error) {
    return new Response(JSON.stringify({
      error: error.message
    }), {
      status: 500,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json"
      }
    });
  }
});
