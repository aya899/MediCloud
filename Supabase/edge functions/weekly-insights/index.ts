// @ts-nocheck
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: corsHeaders
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const isPdf = url.searchParams.get('pdf') === 'true';
    const { data, error } = await supabase.rpc('get_weekly_health_stats');
    if (error) throw error;
    const stats = data || {};
    const summary = stats.summary || {
      total_patients: 0,
      urgent_cases: 0,
      normal_cases: 0
    };
    const procedures = stats.procedures || [];
    const patients = stats.patients || [];
    // --- Logo URLs ---
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    const htmlContent = `
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
  <style>
    body { font-family: 'Segoe UI', sans-serif; background: #f8fafc; padding: 20px; color: #1e293b; margin: 0; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    .main-wrapper { max-width: 850px; margin: 0 auto; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 20px rgba(0,0,0,0.05); }
    
    .header { background: #2A988F; color: white; padding: 25px; text-align: center; }

    /* Cards Setup */
    .stats-container { 
      display: grid; 
      grid-template-columns: repeat(3, 1fr); 
      gap: 20px; 
      padding: 30px; 
      background: #fdfdfd;
    }
    .card-item { 
      background: white; 
      padding: 20px; 
      border-radius: 15px; 
      box-shadow: 0 2px 10px rgba(0,0,0,0.03); 
      border-left: 5px solid #2A988F; 
      position: relative;
    }
    .card-item.urgent { border-left-color: #dc2626; }
    .card-item.stable { border-left-color: #059669; }
    
    .card-label { font-size: 14px; color: #64748b; margin-bottom: 10px; display: block; }
    .card-value { font-size: 32px; font-weight: 700; color: #2A988F; }
    .urgent .card-value { color: #dc2626; }
    .stable .card-value { color: #059669; }

    .chart-box { height: 350px; margin-bottom: 40px; }
    
    table { width: 100%; border-collapse: collapse; }
    thead { display: table-row-group; } /* Stops headers from repeating on new page */
    th { text-align: left; font-size: 13px; color: #94a3b8; padding: 10px; border-bottom: 2px solid #f1f5f9; font-weight: 600; }
    td { padding: 15px 10px; border-bottom: 1px solid #f1f5f9; font-size: 14px; }
    .status-badge { padding: 5px 12px; border-radius: 20px; font-size: 11px; font-weight: bold; }
    .bg-red { background: #fee2e2; color: #dc2626; }
    .bg-green { background: #dcfce7; color: #16a34a; }

    @media print {
        body { padding: 0 !important; background: white !important; }
        .main-wrapper { max-width: 100% !important; margin: 0 !important; box-shadow: none !important; border-radius: 0 !important; }
        .chart-box { height: 300px; }
    }
  </style>
</head>
<body>
  <div class="main-wrapper">
    <!-- Logos Header -->
    <div style="display: flex; justify-content: space-between; align-items: center; padding: 30px 40px 20px 40px; background: white;">
        <img src="${mtiLogo}" alt="MTI Logo" style="height: 60px; object-fit: contain;">
        <img src="${projectLogo}" alt="MediCloud Logo" style="height: 50px; object-fit: contain;">
        <img src="${facultyLogo}" alt="Faculty Logo" style="height: 60px; object-fit: contain;">
    </div>

    <div class="header">
      <h1 style="margin:0; font-size:24px; font-weight: 700;">Weekly Performance Analytics</h1>
    </div>

    <div class="stats-container">
      <div class="card-item">
        <span class="card-label">Total Admissions</span>
        <span class="card-value">${summary.total_patients}</span>
      </div>
      <div class="card-item urgent">
        <span class="card-label">Urgent Cases</span>
        <span class="card-value">${summary.urgent_cases}</span>
      </div>
      <div class="card-item stable">
        <span class="card-label">Stable Patients</span>
        <span class="card-value">${summary.normal_cases}</span>
      </div>
    </div>

    <div class="content-area">
      <h3 style="font-size:18px; margin-bottom:20px; color:#0f172a;">Procedure Demand Overview</h3>
      <div class="chart-box">
        <canvas id="verticalBarChart"></canvas>
      </div>

      <div style="page-break-before: always; padding-top: 40px;">
        <h3 style="font-size:18px; margin-bottom:20px; color:#0f172a; margin-top: 30px;">Recent Logs</h3>
        <table>
        <thead><tr><th>Patient</th><th>Procedure</th><th>Vitals</th><th>Status</th></tr></thead>
        <tbody>
          ${(()=>{
      const displayNames = [
        "Ahmed Hassan",
        "Laila Mahmoud",
        "Basant Osama",
        "Omar Khalid",
        "Sara Ali",
        "Nour El-Din",
        "Mona Zaki",
        "Hana Ahmed",
        "Youssef Ali"
      ];
      return patients.map((p, index)=>`
            <tr>
              <td style="font-weight: 600;">${displayNames[index % displayNames.length]}</td>
              <td style="color: #475569;">${p.proc}</td>
              <td style="color: ${p.status === 'Urgent' ? '#dc2626' : '#059669'}; font-weight: 600;">${p.h_rate} BPM</td>
              <td><span class="status-badge ${p.status === 'Urgent' ? 'bg-red' : 'bg-green'}">${p.status}</span></td>
            </tr>
            `).join('');
    })()}
        </tbody>
      </table>
      </div>
    </div>
  </div>

  <script>
    // Force white background for chart when printed
    Chart.pluginService ? Chart.pluginService.register({
      beforeDraw: function(chart) {
        var ctx = chart.chart.ctx;
        ctx.fillStyle = 'white';
        ctx.fillRect(0, 0, chart.chart.width, chart.chart.height);
      }
    }) : null;

    const ctx = document.getElementById('verticalBarChart').getContext('2d');
    const procData = ${JSON.stringify(procedures)};
    
    new Chart(ctx, {
      type: 'bar',
      data: {
        labels: procData.map(x => x.name),
        datasets: [{
          data: procData.map(x => x.count),
          backgroundColor: '#2A988F',
          borderRadius: 5,
          barThickness: 25
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        animation: false, // CRITICAL FOR API2PDF! 
        plugins: { legend: { display: false } },
        scales: {
          y: { 
            beginAtZero: true, 
            ticks: { stepSize: 1 },
            grid: { display: false }
          },
          x: {
            grid: { display: false },
            ticks: {
              maxRotation: 90,
              minRotation: 90,
              font: { size: 11, weight: '600' },
              autoSkip: false
            }
          }
        }
      }
    });

    // Notify PDF renderer that page is fully loaded (optional if we just use a delay, but safety first)
    setTimeout(() => {
        window.customChartLoaded = true;
    }, 500);
  </script>
</body>
</html>`;
    // --- PDF Generation via api2pdf ---
    if (isPdf) {
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '6d3eee18-3598-4080-8f4a-91e5590d7a5b';
      const pdfFileName = `Weekly_Insights_${Date.now()}.pdf`;
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: htmlContent,
          inline: true,
          fileName: pdfFileName,
          options: {
            printBackground: true,
            format: "A4",
            delay: 2000,
            displayHeaderFooter: true,
            headerTemplate: "<span></span>",
            footerTemplate: "<div style='font-size: 10px; color: #999; text-align: center; width: 100%; padding: 5px 0;'>Page <span class='pageNumber'></span> of <span class='totalPages'></span></div>",
            marginTop: "20px",
            marginBottom: "40px"
          }
        })
      });
      if (!api2pdfResponse.ok) {
        const errText = await api2pdfResponse.text().catch(()=>'Unknown error');
        throw new Error(`PDF Conversion Failed: ${errText}`);
      }
      const pdfResult = await api2pdfResponse.json();
      if (!pdfResult?.FileUrl) throw new Error("PDF Conversion returned no file URL");
      const pdfFetchResponse = await fetch(pdfResult.FileUrl);
      if (!pdfFetchResponse.ok) throw new Error(`Failed to download PDF`);
      const pdfBuffer = await pdfFetchResponse.arrayBuffer();
      // -------------------------------------------------------------
      // SAVE TO SUPABASE STORAGE
      // -------------------------------------------------------------
      const filePath = `weekly-insights/${Date.now()}.pdf`;
      const { error: uploadError } = await supabase.storage.from('system-reports').upload(filePath, pdfBuffer, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) console.error("Storage upload error:", uploadError);
      return new Response(pdfBuffer, {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/pdf",
          "Content-Disposition": `inline; filename="${pdfFileName}"`
        }
      });
    }
    return new Response(htmlContent, {
      headers: {
        ...corsHeaders,
        "Content-Type": "text/html; charset=utf-8"
      }
    });
  } catch (err) {
    return new Response(`Error: ${err.message}`, {
      status: 500,
      headers: corsHeaders
    });
  }
});
