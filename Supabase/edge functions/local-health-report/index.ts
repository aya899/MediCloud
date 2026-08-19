import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
import nodemailer from "npm:nodemailer@6.9.13";
import { Buffer } from "node:buffer";
const templateHtml = `<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="UTF-8">
  <title>Local Health Report (React Preview)</title>

  <!-- Error Catcher -->
  <script>
    window.addEventListener('error', function (e) {
      document.body.innerHTML += '<div style="color:red; font-size:20px; font-weight:bold; padding:20px;">JS Error: ' + e.message + '</div>';
    });
  <\/script>

  <!-- Add Tailwind CSS -->
  <script src="https://cdn.tailwindcss.com"><\/script>

  <!-- Add React Configuration -->
  <script>window.process = { env: { NODE_ENV: 'development' } };<\/script>
  <script src="https://unpkg.com/react@18/umd/react.development.js" crossorigin="anonymous"><\/script>
  <script src="https://unpkg.com/react-dom@18/umd/react-dom.development.js" crossorigin="anonymous"><\/script>
  <script src="https://unpkg.com/prop-types/prop-types.js" crossorigin="anonymous"><\/script>

  <!-- Add Babel to compile JSX in the browser -->
  <script src="https://unpkg.com/@babel/standalone/babel.min.js" crossorigin="anonymous"><\/script>

  <!-- Add Recharts (Pinned to 2.1.9 because newer versions removed the UMD folder) -->
  <script src="https://unpkg.com/recharts@2.1.9/umd/Recharts.js" crossorigin="anonymous"><\/script>

  <style>
    @import url('https://fonts.googleapis.com/css2?family=Google+Sans:wght@400;500;700&display=swap');
    body {
      font-family: 'Google Sans', 'Roboto', 'Arial', sans-serif;
      background-color: #ffffff;
      padding-top: 0;
    }

    .page-box {
      width: 210mm;
      min-height: 297mm;
      background: white;
      margin: 0 auto;
      position: relative;
      display: flex;
      flex-direction: column;
      padding: 3rem 4rem 4rem 4rem;
      box-sizing: border-box;
      border: none;
      outline: none;
    }
  </style>
</head>

<body>
  <!-- The React App will mount here -->
  <div id="root"></div>

  <script type="text/babel">
    const { useState, useMemo } = React;
    const { Radar, RadarChart, PolarGrid, PolarAngleAxis, PolarRadiusAxis, AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip: RechartsTooltip, Legend, ComposedChart, Bar, Scatter, ReferenceLine } = Recharts;

    const initialData = {{{json_payload}}};

    function LocalHealthReport() {
      const [data, setData] = useState(initialData);

      if (!data) {
        return (
          <div className="min-h-screen flex items-center justify-center bg-gray-100">
            <div className="bg-white shadow-lg rounded-2xl p-10 text-center max-w-md">
              <h2 className="text-2xl font-bold text-red-600 mb-4">No Data Found</h2>
              <p className="text-gray-600">No report data was found for this hospital ID. Please check the ID and try again.</p>
              <button onClick={() => window.history.back()} className="mt-6 bg-blue-600 text-white px-6 py-2 rounded-lg hover:bg-blue-700">Go Back</button>
            </div>
          </div>
        );
      }

      let {
        metadata,
        strategic_metrics,
        risk_distribution_by_age,
        emergency_audit_trail,
        symptom_trends,
      } = data;
      metadata = metadata || {};
      strategic_metrics = strategic_metrics || {};
      risk_distribution_by_age = risk_distribution_by_age || [];
      emergency_audit_trail = emergency_audit_trail || [];
      symptom_trends = symptom_trends || [];

      const radarData = useMemo(() => [
        { subject: 'AI Accuracy', value: strategic_metrics?.ai_accuracy || 0 },
        { subject: 'Patient Satisfaction', value: strategic_metrics?.patient_satisfaction || 0 },
        { subject: 'Device Sync', value: strategic_metrics?.device_sync || 0 },
        { subject: 'Staff Efficiency', value: strategic_metrics?.staff_efficiency || 0 },
        { subject: 'Response Speed', value: strategic_metrics?.response_speed || 0 },
      ], [strategic_metrics]);

      const lollipopData = useMemo(() => {
        return (emergency_audit_trail || []).map((audit, idx) => ({
          caseNum: idx + 1,
          time: audit.response_time_min || 0,
          isPending: audit.response_time_min === null,
          caseId: audit.case_id
        }));
      }, [emergency_audit_trail]);
      const completedCases = lollipopData.filter(d => !d.isPending);
      const avgResponseTime = completedCases.length > 0
        ? completedCases.reduce((acc, curr) => acc + curr.time, 0) / completedCases.length
        : 0;

      const heatmapMaxValue = useMemo(() => {
        let max = 0;
        (risk_distribution_by_age || []).forEach(row => {
          if (row.stable > max) max = row.stable;
          if (row.moderate > max) max = row.moderate;
          if (row.high_risk > max) max = row.high_risk;
        });
        return max || 1;
      }, [risk_distribution_by_age]);

      const getHeatmapColor = (value) => {
        const intensity = Math.min(value / heatmapMaxValue, 1);
        return 'rgba(30, 58, 138, ' + intensity + ')';
      };

      const PageContainer = ({ pageNum, children }) => (
        <div className="page-box">
          {children}
          <div style={{position:'absolute',bottom:'8mm',left:'10mm',right:'10mm',display:'flex',justifyContent:'space-between',alignItems:'center',fontSize:'14px',color:'#3b6b8b',fontWeight:'bold',borderTop:'1px solid #e2e8f0',paddingTop:'8px'}}>
            <span>Page {pageNum} of 5</span>
            <span>MediCloud — Local Health Report</span>
          </div>
        </div>
      );

      const Header = () => {
        return (
        <div className="mb-6">
          <div className="flex justify-between items-start border-b-[3px] border-[#154462] pb-4 mb-6">
            <div className="w-1/4">
              <img src="${LOGO_MTI}" className="h-24 object-contain" alt="MTI Logo" />
            </div>
            <div className="w-1/2 flex flex-col items-center justify-center">
            <img src="${LOGO_MEDICLOUD}" className="h-28 object-contain" alt="MediCloud Logo" />
            <span className="text-2xl font-bold text-[#1f4e6e] mt-2">Local Health Report</span>
            <p className="text-xs text-slate-500 mt-1">{new Date().toLocaleString('en-GB', { timeZone: 'Africa/Cairo', day:'2-digit', month:'2-digit', year:'numeric', hour:'2-digit', minute:'2-digit', hour12: false }).replace(',', ' -')}</p>
          </div>
          <div className="w-1/4 flex justify-end">
            <img src="${LOGO_FACULTY}" className="h-24 object-contain" alt="Faculty Logo" />
          </div>
        </div>
        <h1 className="text-center text-xl font-bold text-[#1f4e6e] mt-2">
          {metadata?.hospital_name || (metadata?.hospital_id ? (metadata.hospital_id.split('-').map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join(' ') + ' Hospital') : 'Ain Shams Specialized Hospital')} - Operational Efficiency
        </h1>
      </div>
        );
      };

      const StyledTable = ({ headers, children }) => (
        <table className="w-full border-collapse border border-slate-700 text-sm mb-10 text-center">
          <thead>
            <tr>
              {headers.map((h, i) => (
                <th key={i} className="border border-slate-700 bg-[#3b6b8b] text-white py-1 px-2 font-medium">{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>{children}</tbody>
        </table>
      );

      return (
        <div className="text-slate-800">
          {/* PAGE 1 */}
          <PageContainer pageNum={1}>
            <Header />
            <div className="flex-1 flex flex-col items-center justify-start pt-24 relative">
              <RadarChart cx="50%" cy="50%" outerRadius="85%" width={650} height={500} data={radarData}>
                <PolarGrid stroke="#cbd5e1" />
                <PolarAngleAxis dataKey="subject" tick={{ fill: '#475569', fontSize: 13, fontWeight: 500 }} />
                <PolarRadiusAxis angle={120} domain={[0, 100]} stroke="#94a3b8" />
                <Radar name="Efficiency" dataKey="value" stroke="#0ea5e9" strokeWidth={3} fill="#38bdf8" fillOpacity={0.4} dot={{ r: 4, fill: '#0369a1' }} isAnimationActive={false} />
              </RadarChart>
            </div>
          </PageContainer>

          {/* PAGE 2 */}
          <PageContainer pageNum={2}>
            <p className="text-center italic text-[#3b6b8b] mb-8 mt-12">Table 1: Strategic Performance Metrics</p>
            <StyledTable headers={["Performance Metric", "Target", "Actual", "Percentage"]}>
              {Object.entries(strategic_metrics || {}).map(([key, value], idx) => {
                const formattedKey = key.split('_').map(w => w.charAt(0).toUpperCase() + w.slice(1)).join(' ');
                return (
                  <tr key={key} className={idx % 2 === 1 ? "bg-sky-50" : "bg-white"}>
                    <td className="border border-slate-700 py-1 px-4 text-left font-medium">{formattedKey}</td>
                    <td className="border border-slate-700 py-1">100</td>
                    <td className="border border-slate-700 py-1 font-bold">{value}</td>
                    <td className="border border-slate-700 py-1">{value}%</td>
                  </tr>
                );
              })}
            </StyledTable>
            <p className="text-center italic text-[#3b6b8b] mb-6 mt-16">Figure 2: Heatmap Correlation</p>
            <div className="flex-1 flex flex-col items-center justify-start pt-4">
              <h3 className="font-semibold text-slate-700 mb-4">Patient Density: Age vs. Clinical Risk</h3>
              <div className="w-[80%] border-2 border-slate-600 flex flex-col">
                <div className="flex w-full font-bold text-sm text-center border-b-2 border-slate-600 bg-slate-50">
                  <div className="w-1/4 py-2 border-r border-slate-400">Age Group</div>
                  <div className="w-1/4 py-2 border-r border-slate-400">Stable</div>
                  <div className="w-1/4 py-2 border-r border-slate-400">Moderate</div>
                  <div className="w-1/4 py-2">High Risk</div>
                </div>
                {(risk_distribution_by_age || []).map((row) => (
                  <div key={row.age_group} className="flex w-full text-center text-sm border-b border-slate-400 last:border-b-0 h-[35px]">
                    <div className="w-1/4 flex items-center justify-center font-bold border-r border-slate-400 bg-slate-50">{row.age_group}</div>
                    <div className="w-1/4 flex items-center justify-center border-r border-slate-400" style={{ backgroundColor: getHeatmapColor(row.stable), color: (row.stable / heatmapMaxValue > 0.5) ? 'white' : 'black' }}>{row.stable}</div>
                    <div className="w-1/4 flex items-center justify-center border-r border-slate-400" style={{ backgroundColor: getHeatmapColor(row.moderate), color: (row.moderate / heatmapMaxValue > 0.5) ? 'white' : 'black' }}>{row.moderate}</div>
                    <div className="w-1/4 flex items-center justify-center" style={{ backgroundColor: getHeatmapColor(row.high_risk), color: (row.high_risk / heatmapMaxValue > 0.5) ? 'white' : 'black' }}>{row.high_risk}</div>
                  </div>
                ))}
              </div>
            </div>
          </PageContainer>

          {/* PAGE 3 */}
          <PageContainer pageNum={3}>
            <p className="text-center italic text-[#3b6b8b] mb-12 mt-12">Table 2: Statistical Distribution of Patient Risk Levels</p>
            <StyledTable headers={["Age Group", "Stable", "Moderate", "High Risk", "Total"]}>
              {(risk_distribution_by_age || []).map((row, idx) => (
                <tr key={idx} className={idx % 2 === 1 ? "bg-sky-50" : "bg-white"}>
                  <td className="border border-slate-700 py-1 px-4 font-bold text-left">{row.age_group}</td>
                  <td className="border border-slate-700 py-1">{row.stable}</td>
                  <td className="border border-slate-700 py-1">{row.moderate}</td>
                  <td className="border border-slate-700 py-1">{row.high_risk}</td>
                  <td className="border border-slate-700 py-1 font-semibold">{row.total}</td>
                </tr>
              ))}
            </StyledTable>
            <p className="text-center italic text-[#3b6b8b] mb-6 mt-8">Figure 3: Discrete Event Analysis of Emergency Response</p>
            <div className="flex flex-col items-center justify-center pt-6">
              {lollipopData && lollipopData.length > 0 ? (
                <ComposedChart width={550} height={400} data={lollipopData} margin={{ top: 20, right: 20, bottom: 20, left: -10 }}>
                  <CartesianGrid strokeDasharray="3 3" vertical={false} />
                  <XAxis dataKey="caseNum" label={{ value: 'Emergency Case Number', position: 'insideBottom', offset: -10 }} />
                  <YAxis label={{ value: 'Response Time (Minutes)', angle: -90, position: 'insideLeft' }} />
                  <RechartsTooltip />
                  <Legend verticalAlign="top" height={36} />
                  <Bar dataKey="time" barSize={3} fill="#b91c1c" name="Response Speed" isAnimationActive={false} />
                  <Scatter dataKey="time" fill="#991b1b" shape="circle" isAnimationActive={false} />
                  <ReferenceLine y={avgResponseTime} stroke="#000" strokeDasharray="5 5" label={{ position: 'top', value: 'Avg: ' + avgResponseTime.toFixed(1) + ' m', fontSize: 12, fontWeight: 'bold' }} />
                </ComposedChart>
              ) : (
                <div className="flex items-center justify-center h-[350px] w-full text-slate-400 italic">
                  No emergency response events recorded for this hospital.
                </div>
              )}
            </div>
          </PageContainer>

          {/* PAGE 4 */}
          <PageContainer pageNum={4}>
            <p className="text-center italic text-[#3b6b8b] mb-12 mt-12">Table 3: Audit Trail of Emergency Protocols</p>
            <StyledTable headers={["Case ID", "Response Time (Min)", "Severity", "Evaluation"]}>
              {(emergency_audit_trail || []).map((audit, idx) => (
                <tr key={idx} className={idx % 2 === 1 ? "bg-sky-50" : "bg-white"}>
                  <td className="border border-slate-700 py-1 font-medium">{audit.case_id}</td>
                  <td className="border border-slate-700 py-1">{audit.response_time_min}</td>
                  <td className="border border-slate-700 py-1 capitalize">{audit.severity_status}</td>
                  <td className="border border-slate-700 py-1">{audit.evaluation}</td>
                </tr>
              ))}
            </StyledTable>
            <p className="text-center italic text-[#3b6b8b] mb-6 mt-8">Figure 4: Cumulative Longitudinal Progression</p>
            <div className="flex flex-col items-center justify-center pt-6">
              <AreaChart width={550} height={400} data={symptom_trends} margin={{ top: 10, right: 30, left: 0, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="month" />
                <YAxis label={{ value: 'Reported Cases', angle: -90, position: 'insideLeft', offset: 15 }} />
                <RechartsTooltip />
                <Legend verticalAlign="top" height={36} />
                <Area type="monotone" dataKey="chest_pain" name="Chest Pain" stackId="1" stroke="#1d4ed8" fill="#2563eb" fillOpacity={0.9} isAnimationActive={false} />
                <Area type="monotone" dataKey="shortness_of_breath" name="Shortness of Breath" stackId="1" stroke="#3b82f6" fill="#60a5fa" fillOpacity={0.8} isAnimationActive={false} />
                <Area type="monotone" dataKey="fatigue" name="Fatigue" stackId="1" stroke="#93c5fd" fill="#bfdbfe" fillOpacity={0.8} isAnimationActive={false} />
              </AreaChart>
            </div>
          </PageContainer>

          {/* PAGE 5 */}
          <PageContainer pageNum={5}>
            <p className="text-center italic text-[#3b6b8b] mb-12 mt-12">Table 4: Monthly Aggregation of Reported Symptoms</p>
            <StyledTable headers={["Reporting Period", "Chest Pain", "Shortness Breath", "Fatigue", "Aggregated Total"]}>
              {(symptom_trends || []).map((trend, idx) => (
                <tr key={idx} className={idx % 2 === 1 ? "bg-sky-50" : "bg-white"}>
                  <td className="border border-slate-700 py-1 text-left px-4 font-bold">{trend.month}</td>
                  <td className="border border-slate-700 py-1">{trend.chest_pain}</td>
                  <td className="border border-slate-700 py-1">{trend.shortness_of_breath}</td>
                  <td className="border border-slate-700 py-1">{trend.fatigue}</td>
                  <td className="border border-slate-700 py-1 font-bold text-blue-800 bg-slate-100">{trend.aggregated_total}</td>
                </tr>
              ))}
            </StyledTable>
            <div className="mt-8 flex flex-col">
              <h2 className="text-[#1f4e6e] font-bold text-xl mb-4">Comments:</h2>
              <div className="border border-gray-200 p-6 min-h-[100px] bg-white mb-6">
                <p className="text-gray-500 italic text-sm m-0">No additional comments for this coverage period.</p>
              </div>
              <div className="flex justify-between items-end mt-12 px-4">
                <div className="font-bold text-[#1f4e6e] text-sm">
                  Physician Signature: <span className="font-normal tracking-[0.2em] border-b-2 border-dashed border-gray-400 inline-block w-48 ml-2"></span>
                </div>
              </div>
            </div>
          </PageContainer>
        </div>
      );
    }

    const root = ReactDOM.createRoot(document.getElementById('root'));
    root.render(<LocalHealthReport />);
  <\/script>
</body>

</html>`;
function buildLookupHtml() {
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Hospital Lookup | MediCloud</title>
  <style>
    *{margin:0;padding:0;box-sizing:border-box}
    body{font-family:'Segoe UI',Roboto,sans-serif;background:#f0f0f0;display:flex;justify-content:center;align-items:center;min-height:100vh}
    .card{background:#fff;border-radius:16px;box-shadow:0 8px 30px rgba(0,0,0,.12);overflow:hidden;width:420px}
    .card-top{background:#2c5f8a;padding:40px 30px;text-align:center}
    .card-top h1{color:#fff;font-size:32px;font-weight:900;font-style:italic}
    .card-top p{color:#a8d4f5;font-size:11px;text-transform:uppercase;letter-spacing:3px;margin-top:8px}
    .card-body{padding:35px 30px}
    .card-body h2{color:#2c5f8a;font-size:20px;font-weight:700;margin-bottom:8px;text-align:center}
    .card-body .desc{color:#888;font-size:13px;text-align:center;margin-bottom:25px}
    .card-body input{width:100%;padding:14px 18px;border:2px solid #e0e0e0;border-radius:12px;font-size:15px;color:#2c5f8a;font-weight:600;outline:none;transition:border .2s}
    .card-body input:focus{border-color:#2c5f8a}
    .card-body button{width:100%;padding:14px;background:#2c5f8a;color:#fff;border:none;border-radius:12px;font-size:16px;font-weight:700;cursor:pointer;margin-top:15px;transition:background .2s}
    .card-body button:hover{background:#1e4a6e}
  </style>
</head>
<body>
  <div class="card">
    <div class="card-top"><h1>MediCloud</h1><p>Health Report Portal</p></div>
    <div class="card-body">
      <h2>Hospital Lookup</h2>
      <p class="desc">Enter the hospital ID to generate a local health report.</p>
      <input type="text" id="hid" placeholder="e.g. CAIRO-01">
      <button onclick="goLocal()">Generate Local Report</button>
    </div>
  </div>
  <script>
    function goLocal(){var id=document.getElementById('hid').value;if(!id){alert('Please enter a Hospital ID');return;}var u=new URL(window.location.href);u.searchParams.set('hospital_id',id);window.location.href=u.toString();}
  <\/script>
</body>
</html>`;
}
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
Deno.serve(async (req)=>{
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? '';
    const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const url = new URL(req.url);
    const hospitalId = url.searchParams.get('hospital_id');
    if (!hospitalId && url.searchParams.get('format') !== 'json') {
      return new Response(buildLookupHtml(), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'text/html; charset=utf-8'
        }
      });
    }
    const action = url.searchParams.get('action');
    if (hospitalId && /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/.test(hospitalId)) {
      throw new Error("Invalid Request: This report requires a Hospital ID (e.g., CAIRO-01), but you provided a Patient UUID.");
    }
    const { createClient } = await import("https://esm.sh/@supabase/supabase-js@2");
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    if (action === 'get_latest') {
      const { data, error } = await supabase.rpc('get_latest_archived_report', {
        p_patient_id: null,
        p_hospital_id: hospitalId,
        p_report_type: 'local_health'
      });
      if (error) {
        return new Response(JSON.stringify({
          success: false,
          error: error.message
        }), {
          headers: {
            ...corsHeaders,
            'Content-Type': 'application/json'
          }
        });
      }
      return new Response(JSON.stringify({
        success: true,
        result: data[0] || null
      }), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    console.log(`--- STANDALONE ENGINE: Processing (${hospitalId || 'Global'}) ---`);
    const rpcName = hospitalId ? 'get_local_health_report' : 'get_global_health_report';
    const body = hospitalId ? JSON.stringify({
      p_hospital_id: hospitalId
    }) : '{}';
    const response = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${rpcName}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'apikey': SUPABASE_SERVICE_ROLE_KEY,
        'Authorization': `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`
      },
      body: body
    });
    if (!response.ok) {
      const errText = await response.text();
      throw new Error(`DB Error: ${errText}`);
    }
    let reportData = await response.json();
    if (Array.isArray(reportData)) reportData = reportData[0] || null;
    const format = url.searchParams.get('format');
    if (format === 'json') {
      return new Response(JSON.stringify(reportData), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    const custom_hospital_name = url.searchParams.get('hospital_name');
    if (reportData && reportData.metadata) {
      if (custom_hospital_name) reportData.metadata.hospital_name = custom_hospital_name;
      if (hospitalId) reportData.metadata.hospital_id = hospitalId;
    }
    const html = templateHtml.replace('{{{json_payload}}}', JSON.stringify(reportData));
    const isPdf = url.searchParams.get('pdf') === 'true' || url.searchParams.get('format') === 'pdf';
    if (isPdf) {
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '7b6e6d02-92d8-4cf5-9b0f-395ebd8304c9';
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html,
          inline: true,
          fileName: `Local_Health_Report_${hospitalId || 'Global'}.pdf`,
          options: {
            printBackground: true,
            format: "A4",
            margin: {
              top: "0mm",
              right: "0mm",
              bottom: "0mm",
              left: "0mm"
            },
            delay: 6000,
            puppeteerWaitForMethod: "WaitForNavigation",
            puppeteerWaitForValue: "networkidle0"
          }
        })
      });
      if (!api2pdfResponse.ok) throw new Error(`Api2Pdf Error: ${await api2pdfResponse.text()}`);
      const pdfResult = await api2pdfResponse.json();
      if (!pdfResult.FileUrl) throw new Error(`Api2Pdf returned no FileUrl`);
      const pdfBinary = await fetch(pdfResult.FileUrl).then((res)=>res.arrayBuffer());
      // ── STORAGE ONLY (no system_reports insert) ──
      const fileName = `local_health_report/${hospitalId || 'global'}/report_${Date.now()}.pdf`;
      const { error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) throw new Error(`Storage Upload Failed: ${uploadError.message}`);
      let baseUrl = Deno.env.get('SUPABASE_URL') ?? '';
      if (baseUrl.includes('kong') || baseUrl.includes('internal')) baseUrl = 'http://localhost:54321';
      const publicPdfUrl = `${baseUrl}/storage/v1/object/public/system-reports/${fileName}`;
      // ── EMAIL: Ministry of Health + personal copy ──
      const SMTP_HOST = Deno.env.get('SMTP_HOST') || 'smtp.gmail.com';
      const SMTP_PORT = parseInt(Deno.env.get('SMTP_PORT') || '465');
      const SMTP_USER = Deno.env.get('SMTP_USER') || '';
      const SMTP_PASS = Deno.env.get('SMTP_PASS') || '';
      const EMAIL_FROM = Deno.env.get('SMTP_FROM') || `"MediCloud Reports" <${SMTP_USER}>`;
      // Primary recipient: Ministry of Health
      const MOH_EMAIL = 'mohp_eg@mohp.gov.eg';
      // Your personal copy (always delivered to real inbox)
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
          subject: `[To: ${MOH_EMAIL}] Local Health Report - ${hospitalId || 'Facility'}`,
          html: `
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
              <h2 style="color: #154462;">MediCloud — Local Health Report</h2>
              <p>Dear Ministry of Health Administration,</p>
              <p>
                Please find attached the <strong>Local Health Report</strong>
                for <strong>${hospitalId || 'your facility'}</strong>.
              </p>
              <p>This report includes:</p>
              <ul>
                <li>Strategic Performance Metrics &amp; Efficiency Radar</li>
                <li>Patient Risk Distribution &amp; Age Correlation</li>
                <li>Emergency Protocol Audit Trail &amp; Symptom Trends</li>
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
              filename: `Local_Health_Report_${hospitalId || 'Report'}.pdf`,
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
    }
    return new Response(html, {
      headers: {
        ...corsHeaders,
        'Content-Type': 'text/html; charset=utf-8'
      }
    });
  } catch (err) {
    console.error("--- WORKER CRASH ---", err.message);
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
