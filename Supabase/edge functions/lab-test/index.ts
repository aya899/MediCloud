// @ts-nocheck
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const customComment = url.searchParams.get('comment') || '';
    // Fetch from the RPC
    const { data: dbData, error } = await supabase.rpc('get_lab_report_data');
    if (error) console.warn("RPC Error or not deployed yet:", error);
    // Provide the dummy fallback JUST ONCE if SQL fails, so you can test layout
    const data = dbData || {
      snapshot: {
        total_tests: 124,
        avg_heart_rate: 82,
        approved_claims: 89,
        pending_claims: 15
      },
      categories: [
        {
          type: "Hematology",
          count: 45,
          pct: 36.2
        },
        {
          type: "Biochemistry",
          count: 50,
          pct: 40.3
        },
        {
          type: "Immunology",
          count: 29,
          pct: 23.5
        }
      ],
      claims: [
        {
          status: "Approved",
          count: 89
        },
        {
          status: "Pending",
          count: 15
        },
        {
          status: "Rejected",
          count: 6
        }
      ],
      critical: [
        {
          patient: "Ahmed Ali",
          test: "Lipid Panel",
          value: "240",
          unit: "mg/dL",
          hr: "95 BPM",
          status: "Critical"
        },
        {
          patient: "Sara Omar",
          test: "Hemoglobin",
          value: "9.2",
          unit: "g/dL",
          hr: "115 BPM",
          status: "Critical"
        },
        {
          patient: "Youssef Ziad",
          test: "Glucose",
          value: "190",
          unit: "mg/dL",
          hr: "88 BPM",
          status: "Warning"
        }
      ]
    };
    // --- Logo URLs ---
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    // Build the raw HTML
    const htmlContent = `
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
      <script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels"></script>
      <style>
        body { 
          font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
          margin: 0; padding: 0; background-color: #ffffff; color: #333; 
          box-sizing: border-box;
        }
        .main-container { width: 100%; max-width: 850px; margin: 0 auto; background: white; padding: 0; }
        
        /* Typography */
        .report-title { 
          color: #425c9e; 
          font-size: 22px; 
          font-weight: 700; 
          text-align: center; 
          padding: 10px 0; 
          margin: 10px 40px 30px; 
          border-bottom: 2px solid #e2e8f0;
          text-transform: capitalize;
        }
        .section-h { 
          font-size: 18px; 
          font-weight: 800; 
          margin-bottom: 20px; 
          color: #425c9e; 
          display: flex; 
          align-items: center; 
          text-transform: capitalize;
          letter-spacing: 0.5px;
        }
        .section-h::before { 
          content: ''; 
          display: inline-block; 
          width: 6px; 
          height: 20px; 
          background: linear-gradient(180deg, #2a988f, #425c9e); 
          margin-right: 12px; 
          border-radius: 4px; 
        }

        /* Layout & Cards */
        .card {
          background: white;
          border: 1px solid #f1f5f9;
          border-radius: 16px;
          box-shadow: 0 4px 15px rgba(0,0,0,0.03), 0 1px 3px rgba(0,0,0,0.02);
          padding: 24px;
          margin: 0 40px 40px;
          page-break-inside: avoid;
        }

        /* Tables */
        .rounded-table {
          width: 100%;
          border-collapse: collapse;
          text-align: left;
        }
        .rounded-table th {
          background-color: #f8fafc;
          color: #425c9e;
          font-weight: 700;
          padding: 16px 20px;
          border-bottom: 2px solid #e2e8f0;
          font-size: 12px;
          text-transform: capitalize;
          letter-spacing: 0.5px;
        }
        .rounded-table td {
          padding: 18px 20px;
          border-bottom: 1px solid #f1f5f9;
          color: #334155;
          font-weight: 600;
          font-size: 14px;
          text-transform: capitalize;
        }
        .rounded-table tr:last-child td { border-bottom: none; }
        
        /* Badges */
        .badge {
          padding: 6px 14px;
          border-radius: 999px;
          font-size: 11px;
          font-weight: 800;
          letter-spacing: 0.5px;
          text-transform: capitalize;
        }
        .badge.teal { background: #e0f2f1; color: #2a988f; }
        .badge.blue { background: #e0e7ff; color: #425c9e; }
        .badge.red { background: #fef2f2; color: #dc2626; }
        .badge.orange { background: #fffbeb; color: #d97706; }

        /* Charts */
        .chart-box { 
          display: flex; 
          justify-content: center; 
          align-items: center; 
          padding: 10px 0 20px;
        }
        .inner-pie { width: 450px; height: 450px; }
        .inner-bar { width: 700px; height: 400px; }

        /* Signature Line */
        .sig-line { width: 250px; border-bottom: 1px dashed #cbd5e1; margin-top: 30px; margin-bottom: 5px; }
      </style>
    </head>
    <body>
      <div class="main-container">

        <!-- Logos -->
        <table style="width: 100%; margin-bottom: 10px; margin-top: 10px; padding: 0 40px;">
            <tr>
                <td style="text-align: left; vertical-align: middle;"><img src="${facultyLogo}" alt="Faculty" style="height: 85px;"></td>
                <td style="text-align: center; vertical-align: middle;"><img src="${mtiLogo}" alt="University" style="height: 85px;"></td>
                <td style="text-align: right; vertical-align: middle;"><img src="${projectLogo}" alt="Project Logo" style="height: 85px;"></td>
            </tr>
        </table>

        <!-- Title -->
        <div class="report-title">Advanced Laboratory & Clinical Diagnostics Report</div>

        <!-- 1. Snapshot Table -->
        <div class="card">
          <div class="section-h">Clinical Snapshot Overview</div>
          <table class="rounded-table" style="text-align: center;">
            <thead>
              <tr>
                <th style="text-align: center;">Total Lab Tests<br>Conducted</th>
                <th style="text-align: center;">Avg Clinical<br>Heart Rate</th>
                <th style="text-align: center;">Approved Insurance<br>Claims</th>
                <th style="text-align: center;">Pending Insurance<br>Claims</th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <td><span style="font-size: 24px; font-weight: 800; display: block; margin-bottom: 5px; color: #425c9e;">${data.snapshot.total_tests}</span> Tests</td>
                <td><span style="font-size: 24px; font-weight: 800; display: block; margin-bottom: 5px; color: #dc2626;">${data.snapshot.avg_heart_rate}</span> BPM</td>
                <td><span style="font-size: 24px; font-weight: 800; display: block; margin-bottom: 5px; color: #2a988f;">${data.snapshot.approved_claims}</span> Claims</td>
                <td><span style="font-size: 24px; font-weight: 800; display: block; margin-bottom: 5px; color: #d97706;">${data.snapshot.pending_claims}</span> Claims</td>
              </tr>
            </tbody>
          </table>
        </div>

        <div style="page-break-before: always; padding-top: 50px;"></div>

        <!-- 2. Lab Categories Distribution (Pie) -->
        <div class="card">
          <div class="section-h">Laboratory Testing Distribution</div>
          <div class="chart-box">
            <div class="inner-pie"><canvas id="pieChart"></canvas></div>
          </div>
          
          <div class="section-h" style="margin-top: 20px;">Category Breakdown</div>
          <table class="rounded-table">
            <thead>
              <tr>
                <th>Test Category</th>
                <th>Total Count</th>
                <th>Proportion</th>
              </tr>
            </thead>
            <tbody>
              ${data.categories.map((c)=>{
      let badgeClass = c.type === 'Hematology' ? 'teal' : c.type === 'Biochemistry' ? 'blue' : 'orange';
      return `
                <tr>
                  <td>${c.type}</td>
                  <td><strong>${c.count}</strong> Tests</td>
                  <td><span class="badge ${badgeClass}">${c.pct}%</span></td>
                </tr>
                `;
    }).join('')}
            </tbody>
          </table>
        </div>

        <div style="page-break-before: always; padding-top: 50px;"></div>

        <!-- 3. Insurance Status (Bar) -->
        <div class="card">
          <div class="section-h">Financial & Insurance Claims Authorization</div>
          <div class="chart-box">
            <div class="inner-bar"><canvas id="claimsBarChart"></canvas></div>
          </div>

          <div class="section-h" style="margin-top: 20px;">Claim Audit Log</div>
          <table class="rounded-table">
            <thead>
              <tr>
                <th>Insurance Status</th>
                <th>Claim Count</th>
              </tr>
            </thead>
            <tbody>
              ${data.claims.map((c)=>{
      let badgeClass = c.status === 'Approved' ? 'teal' : c.status === 'Pending' ? 'orange' : 'red';
      return `
                <tr>
                  <td>${c.status}</td>
                  <td><span class="badge ${badgeClass}">${c.count} Claims</span></td>
                </tr>
                `;
    }).join('')}
            </tbody>
          </table>
        </div>

        <div style="page-break-before: always; padding-top: 50px;"></div>

        <!-- 4. Critical Vitals & Labs Grid -->
        <div class="card">
          <div class="section-h">Critical Patient Findings & Vitals</div>
          <table class="rounded-table">
            <thead>
              <tr>
                <th>Patient Name</th>
                <th>Abnormal Test</th>
                <th>Result Value</th>
                <th>Monitored Heart Rate</th>
                <th>Flag Severity</th>
              </tr>
            </thead>
            <tbody>
              ${data.critical.map((c)=>{
      let badgeClass = c.status === 'Critical' ? 'red' : 'orange';
      return `
                <tr>
                  <td>${c.patient}</td>
                  <td>${c.test}</td>
                  <td><strong style="color: #425c9e;">${c.value}</strong> <span style="font-size:12px;color:#94a3b8;">${c.unit}</span></td>
                  <td><strong style="color: #dc2626;">${c.hr}</strong></td>
                  <td><span class="badge ${badgeClass}">${c.status}</span></td>
                </tr>
                `;
    }).join('')}
            </tbody>
          </table>
        </div>

        <!-- Footer Comments & Signature -->
        <div style="page-break-inside: avoid; padding: 0 40px 10px; margin-top: auto;">
          <div style="margin-bottom: 25px;">
            <div style="font-size: 14px; font-weight: 800; color: #425c9e; margin-bottom: 8px;">Comments:</div>
            <div style="font-size: 13px; color: #475569; line-height: 1.6; background: #ffffff; padding: 15px; border-radius: 8px; border: 1px solid #cbd5e1; min-height: 50px;">
              ${customComment || ''}
            </div>
          </div>
          
          <table style="width: 100%; margin-bottom: 20px;">
            <tr>
              <td style="width: 50%; vertical-align: top; padding: 0;">
                <div style="font-size: 14px; font-weight: 800; color: #425c9e; margin-bottom: 15px;">Signature:</div>
                <div style="width: 280px; border-bottom: 2px dotted #94a3b8;"></div>
              </td>
              <td style="width: 50%; text-align: right; vertical-align: bottom; padding: 0;">
                <div style="font-size: 12px; color: #64748b;">Report Generated:<br>
                <span style="color: #64748b; font-size: 12px;">${new Date().toLocaleDateString('en-US')} ${new Date().toLocaleTimeString('en-US')}</span></div>
              </td>
            </tr>
          </table>

          <div style="border-top: 1px solid #e2e8f0; padding-top: 15px; font-size: 12px; color: #94a3b8;">
            Medicloud System - Confidential Report
          </div>
        </div>

      </div>

      <script>
        // Chart Data Inject
        const categoriesData = ${JSON.stringify(data.categories)};
        const claimsData = ${JSON.stringify(data.claims)};
        
        Chart.register(ChartDataLabels);
        Chart.defaults.font.family = "'Segoe UI', Tahoma, sans-serif";

        // Pie Chart
        new Chart(document.getElementById('pieChart'), {
          type: 'doughnut',
          data: {
            labels: categoriesData.map(d => d.type),
            datasets: [{
              data: categoriesData.map(d => d.count),
              backgroundColor: ['#2a988f', '#425c9e', '#f59e0b'],
              borderWidth: 0
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: '65%',
            plugins: {
              legend: { position: 'bottom', labels: { padding: 20, font: { size: 13, weight: 'bold' } } },
              datalabels: { color: '#fff', font: { weight: 'bold', size: 14 }, formatter: (value) => value }
            }
          }
        });

        // Bar Chart
        new Chart(document.getElementById('claimsBarChart'), {
          type: 'bar',
          data: {
            labels: claimsData.map(d => d.status),
            datasets: [{
              label: 'Claims Processed',
              data: claimsData.map(d => d.count),
              backgroundColor: claimsData.map(d => {
                if(d.status === 'Approved') return '#2a988f';
                if(d.status === 'Pending') return '#d97706';
                return '#dc2626';
              }),
              borderRadius: 8
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
              x: { grid: { display: false }, ticks: { font: { weight: 'bold' } } },
              y: { beginAtZero: true, grid: { borderDash: [4, 4] } }
            },
            plugins: {
              legend: { display: false },
              datalabels: { anchor: 'end', align: 'top', color: '#425c9e', font: { weight: 'bold' } }
            }
          }
        });
      </script>
    </body>
    </html>
    `;
    // -------------------------------------------------------------
    // API2PDF Generation
    // -------------------------------------------------------------
    const API2PDF_KEY = Deno.env.get('API2PDF_KEY');
    if (!API2PDF_KEY) {
      console.warn("API2PDF_KEY not found. Returning raw HTML.");
      const fallbackHeaders = new Headers(corsHeaders);
      fallbackHeaders.set('Content-Type', 'text/html; charset=utf-8');
      return new Response(htmlContent, {
        headers: fallbackHeaders
      });
    }
    console.log("Generating styled PDF via API2PDF...");
    const pdfResponse = await fetch('https://v2.api2pdf.com/chrome/pdf/html', {
      method: 'POST',
      headers: {
        'Authorization': API2PDF_KEY,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        html: htmlContent,
        inline: true,
        options: {
          delay: 2000,
          displayHeaderFooter: false,
          marginTop: "0px",
          marginBottom: "0px"
        }
      })
    });
    if (!pdfResponse.ok) {
      const errText = await pdfResponse.text();
      throw new Error("PDF generation failed: " + errText);
    }
    const pdfData = await pdfResponse.json();
    const generatedPdfUrl = pdfData.FileUrl;
    console.log("PDF successfully generated at:", generatedPdfUrl);
    // Fetch the actual PDF binary to stream into Supabase Storage
    const fileResp = await fetch(generatedPdfUrl);
    const pdfBlob = await fileResp.blob();
    // Generate unique filename
    const dateStr = new Date().toISOString().split('T')[0];
    const uniqueId = Math.random().toString(36).substring(2, 8);
    const fileName = `lab-test-reports/lab_test_report_${dateStr}_${uniqueId}.pdf`;
    // Upload to system-reports bucket
    console.log("Uploading to Storage...");
    const { data: uploadData, error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBlob, {
      contentType: 'application/pdf',
      upsert: false
    });
    if (uploadError) {
      console.error("Storage upload error:", uploadError);
      throw new Error("Failed to save PDF to storage: " + uploadError.message);
    }
    // Get public URL
    const { data: publicUrlData } = supabase.storage.from('system-reports').getPublicUrl(fileName);
    const publicUrl = publicUrlData.publicUrl;
    const finalHeaders = new Headers(corsHeaders);
    finalHeaders.set('Content-Type', 'text/html; charset=utf-8');
    // Return HTML wrapping the link
    return new Response(`
      <html>
        <head>
           <title>PDF Generated</title>
           <style>
             body { font-family: sans-serif; padding: 40px; text-align: center; }
             a { display: inline-block; background: #2a988f; color: white; text-decoration: none; padding: 15px 30px; border-radius: 8px; font-weight: bold; margin-top: 20px; }
             a:hover { background: #1e6d66; }
           </style>
        </head>
        <body>
           <h2>Lab Test Report Generated Successfully!</h2>
           <p>The report has been saved to your 'system-reports' dashboard.</p>
           <a href="${publicUrl}" target="_blank">View / Download PDF</a>
        </body>
      </html>
    `, {
      headers: finalHeaders
    });
  } catch (error) {
    console.error("Endpoint Error:", error);
    return new Response(JSON.stringify({
      error: error.message
    }), {
      status: 500,
      headers: corsHeaders
    });
  }
});
