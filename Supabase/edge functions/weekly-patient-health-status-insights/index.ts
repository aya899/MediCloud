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
    // 1. جلب بيانات الإحصائيات الأسبوعية من الفانكشن الجديدة
    const { data, error } = await supabase.rpc('get_weekly_health_stats');
    if (error) throw error;
    const summary = data.summary || {
      total_patients: 0,
      urgent_cases: 0,
      normal_cases: 0
    };
    const patients = data.patients || [];
    const htmlContent = `
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
  @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap');
  body { font-family: 'Inter', sans-serif; background-color: #f1f5f9; padding: 40px 20px; direction: ltr; margin: 0; color: #1e293b; }
  .dashboard-container { max-width: 900px; margin: auto; }
  
  /* الهيدر */
  .header { background: #064e3b; color: white; padding: 30px; border-radius: 12px 12px 0 0; text-align: center; }
  .header h1 { margin: 0; font-size: 22px; }
  .header p { margin: 5px 0 0 0; font-size: 13px; opacity: 0.8; }

  /* كروت الأرقام السريعة */
  .stats-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin: 20px 0; }
  .stat-card { background: white; padding: 20px; border-radius: 10px; border: 1px solid #e2e8f0; text-align: center; }
  .stat-num { display: block; font-size: 24px; font-weight: 700; color: #064e3b; }
  .stat-label { font-size: 12px; color: #64748b; text-transform: uppercase; font-weight: 600; }

  /* منطقة الـ Chart والجدول */
  .main-card { background: white; padding: 30px; border-radius: 0 0 12px 12px; border: 1px solid #e2e8f0; border-top: none; }
  
  .chart-box { max-width: 300px; margin: 0 auto 40px auto; text-align: center; }
  .chart-title { font-size: 14px; font-weight: 700; margin-bottom: 15px; color: #475569; }

  /* الجدول */
  table { width: 100%; border-collapse: collapse; margin-top: 20px; font-size: 14px; }
  th { text-align: left; padding: 12px; background: #f8fafc; color: #64748b; font-weight: 600; border-bottom: 2px solid #e2e8f0; }
  td { padding: 12px; border-bottom: 1px solid #f1f5f9; }
  .badge { padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700; }
  .badge-urgent { background: #fee2e2; color: #ef4444; }
  .badge-normal { background: #dcfce7; color: #22c55e; }

  .footer { text-align: center; padding: 30px; color: #94a3b8; font-size: 11px; }
</style>
</head>
<body>
  <div class="dashboard-container">
    <div class="header">
      <h1>Weekly Health Operations Dashboard</h1>
      <p>System Overview: Last 7 Days Activity</p>
    </div>

    <div class="stats-grid">
      <div class="stat-card"><span class="stat-num">${summary.total_patients}</span><span class="stat-label">Total Admissions</span></div>
      <div class="stat-card"><span class="stat-num" style="color:#ef4444;">${summary.urgent_cases}</span><span class="stat-label">Urgent Cases</span></div>
      <div class="stat-card"><span class="stat-num" style="color:#22c55e;">${summary.normal_cases}</span><span class="stat-label">Normal Vitals</span></div>
    </div>

    <div class="main-card">
      <div class="chart-box">
        <div class="chart-title">Patient Status Distribution</div>
        <canvas id="statusChart"></canvas>
      </div>

      <div class="chart-title" style="margin-bottom:10px;">Recent Admissions List</div>
      <table>
        <thead>
          <tr>
            <th>Patient Name</th>
            <th>ID</th>
            <th>Date</th>
            <th>Heart Rate</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          ${patients.map((p)=>`
            <tr>
              <td style="font-weight:600;">${p.p_name}</td>
              <td style="color:#64748b;">${p.p_id}</td>
              <td>${p.r_date}</td>
              <td>${p.h_rate} BPM</td>
              <td><span class="badge ${p.status === 'Urgent' ? 'badge-urgent' : 'badge-normal'}">${p.status.toUpperCase()}</span></td>
            </tr>
          `).join('')}
        </tbody>
      </table>
    </div>

    <div class="footer">MediCloud Administrative Document • Confidential • 2026</div>
  </div>

  <script>
    const ctx = document.getElementById('statusChart').getContext('2d');
    new Chart(ctx, {
      type: 'doughnut',
      data: {
        labels: ['Normal', 'Urgent'],
        datasets: [{
          data: [${summary.normal_cases}, ${summary.urgent_cases}],
          backgroundColor: ['#22c55e', '#ef4444'],
          borderWidth: 0,
          hoverOffset: 4
        }]
      },
      options: {
        plugins: {
          legend: { position: 'bottom', labels: { boxWidth: 12, font: { size: 11 } } }
        },
        cutout: '70%'
      }
    });
  </script>
</body>
</html>`;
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
