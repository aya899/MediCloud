import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { LOGO_MTI, LOGO_MEDICLOUD, LOGO_FACULTY } from "./logos.ts";
function buildReportHtml(data_in, sbUrl, sbKey) {
  const dataJson = JSON.stringify(data_in);
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Patient Full Report - MediCloud</title>
  <script src="https://cdn.tailwindcss.com"><\/script>
  <script>window.process = { env: { NODE_ENV: 'development' } };<\/script>
  <script src="https://unpkg.com/react@18/umd/react.development.js"><\/script>
  <script src="https://unpkg.com/react-dom@18/umd/react-dom.development.js"><\/script>
  <script src="https://unpkg.com/prop-types/prop-types.js"><\/script>
  <script src="https://unpkg.com/@babel/standalone/babel.min.js"><\/script>
  <script src="https://unpkg.com/recharts@2.1.9/umd/Recharts.js"><\/script>
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Google+Sans:wght@400;500;700&display=swap');
    body { font-family: 'Google Sans', 'Roboto', 'Arial', sans-serif; background-color: #f3f4f6; padding-top: 20px; }
    .page-box { width: 210mm; min-height: 297mm; background: white; margin: 0 auto 2rem auto; box-shadow: 0 10px 25px rgba(0,0,0,0.1); position: relative; display: flex; flex-direction: column; padding: 1.5rem 2.5rem 3.5rem 2.5rem; box-sizing: border-box; }
    @media print{body{background:none;padding:0}.page-box{margin:0;box-shadow:none;page-break-after:always;border:1px solid transparent}.page-box:last-child{page-break-after:auto}}
  <\/style>
</head>
<body>
  <div id="root"><\/div>
  <script type="text/babel">
    const { PieChart, Pie, Cell, LineChart, Line, AreaChart, Area, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip: RTooltip, Legend } = Recharts;

    const data = ${dataJson};

    const RISK_COLORS = ['#ef4444','#f59e0b','#3b82f6','#10b981'];
    const DEVICE_COLORS = ['#10b981','#f59e0b','#64748b'];
    const TRIGGER_COLORS = ['#2563eb','#ef4444','#0d9488'];
    const SEV_COLORS = ['#991b1b','#dc2626','#d97706','#16a34a'];

    const Badge = ({text, type}) => {
      const c = { High:'bg-red-100 text-red-700', Medium:'bg-amber-100 text-amber-700', Low:'bg-green-100 text-green-700', Normal:'bg-teal-100 text-teal-700', Elevated:'bg-amber-100 text-amber-700', Critical:'bg-red-200 text-red-900 border border-red-300', Active:'bg-blue-100 text-blue-700', Controlled:'bg-green-100 text-green-700', Resolved:'bg-gray-100 text-gray-600', Permanent:'bg-gray-100 text-gray-500', Borderline:'bg-amber-100 text-amber-700', Primary:'bg-red-200 text-red-900', Secondary:'bg-amber-100 text-amber-700', Medical:'bg-blue-100 text-blue-700' };
      const classNameStr = "inline-block px-2 py-0.5 rounded-full text-[10px] font-semibold " + (c[type] || "bg-gray-100 text-gray-600");
      return <span className={classNameStr}>{text}<\/span>;
    };

    const Header = ({ title, subtitle }) => (
      <div className="mb-4 border-b-[3px] border-[#154462] pb-4">
        <div className="flex justify-between items-center mb-0">
          <div className="w-1/4 text-left"><img src="${LOGO_MTI}" alt="MTI" className="h-[70px] object-contain" /></div>
          <div className="w-1/2 flex flex-col items-center justify-center">
            <img src="${LOGO_MEDICLOUD}" alt="MediCloud" className="h-[70px] object-contain" />
            <span className="text-2xl font-bold text-[#1f4e6e] mt-2 text-center">{title || 'Patient Full Report'}</span>
            <p className="text-center text-xs text-slate-500 mt-1">Report Generated: {generatedTimestamp}</p>
            {subtitle && <p className="text-center text-sm font-semibold text-[#3b6b8b] mt-0.5">{subtitle}</p>}
          </div>
          <div className="w-1/4 text-right flex justify-end"><img src="${LOGO_FACULTY}" alt="Faculty" className="h-[70px] object-contain" /></div>
        </div>
      </div>
    );

    const generatedTimestamp = new Date().toLocaleString('en-GB', { timeZone: 'Africa/Cairo', day:'2-digit', month:'2-digit', year:'numeric', hour:'2-digit', minute:'2-digit', second:'2-digit', hour12: false }).replace(',', ' -');

    const PageContainer = ({ pageNum, totalPages=5, children }) => (
      <div className="page-box">
        {pageNum === 1 && <Header title={data.metadata?.report_title} />}
        {children}
        <div style={{position:'absolute',bottom:'8mm',left:'10mm',right:'10mm',display:'flex',justifyContent:'space-between',alignItems:'center',fontSize:'14px',color:'#3b6b8b',fontWeight:'bold',borderTop:'1px solid #e2e8f0',paddingTop:'8px'}}>
          <span>Page {pageNum} of {totalPages}<\/span>
          <span>MediCloud - Patient Full Report<\/span>
        <\/div>
      <\/div>
    );

    const TH = ({children}) => <th className="border border-slate-700 bg-[#1f4e6e] text-white py-1 px-2 font-medium">{children}<\/th>;
    const TD = ({children, className=""}) => <td className={"border border-slate-700 py-1 px-1 " + className}>{children}<\/td>;
    const StyledTable = ({ headers, children }) => (
      <table className="w-full border-collapse border border-slate-700 text-xs mb-12 text-center shadow-[0_2px_8px_rgba(0,0,0,0.04)]">
        <thead><tr>{headers.map((h,i) => <TH key={i}>{h}<\/TH>)}<\/tr><\/thead>
        <tbody>{children}<\/tbody>
      <\/table>
    );

    const SectionTitle = ({children, top="mt-8"}) => <h2 className={"text-sm font-bold text-[#1f4e6e] border-b border-slate-200 pb-1 mb-4 " + top}>{children}<\/h2>;
    const FigCaption = ({children, top="mt-8"}) => <p className={"text-center italic text-[#3b6b8b] text-xs mb-3 " + top}>{children}<\/p>;

    function PatientFullReport() {
      return (
        <div className="text-slate-800">

          {/* PAGE 1: Demographics + Risk + Doctor + Insurance */}
          <PageContainer pageNum={1}>
            <div className="flex gap-4 mb-4">
              <div className="flex-1">
                <SectionTitle top="mt-2">Patient Demographics</SectionTitle>
                <div className="grid grid-cols-2 gap-x-4 gap-y-0.5 text-xs">
                  {data.patient && Object.entries(data.patient).map(([k,v]) => (
                    <div key={k} className="flex gap-1 border-b border-slate-100 py-0.5">
                      <span className="text-slate-500 font-medium capitalize w-20">{k}<\/span>
                      <span className="font-semibold">{String(v)}<\/span>
                    <\/div>
                  ))}
                <\/div>
              <\/div>
              <div className="w-[260px] flex flex-col items-center">
                <span className="text-xs font-semibold text-slate-600 mb-1">Risk Distribution<\/span>
                <PieChart width={250} height={200}>
                  <Pie data={data.risk_donut} cx="50%" cy="45%" outerRadius={70} innerRadius={38} dataKey="value" isAnimationActive={false} label={{fontSize:9}}>
                    {data.risk_donut?.map((_,i) => <Cell key={i} fill={RISK_COLORS[i]} />)}
                  <\/Pie>
                  <Legend wrapperStyle={{fontSize:10}} />
                <\/PieChart>
              <\/div>
            <\/div>
            <SectionTitle>Risk Factors<\/SectionTitle>
            <StyledTable headers={["Risk Factor","Category","Severity","Since","Status"]}>
              {data.risk_factors?.map((r,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD className="text-left font-medium">{r.factor}<\/TD><TD>{r.category}<\/TD><TD><Badge text={r.severity} type={r.severity}/><\/TD><TD>{r.since}<\/TD><TD><Badge text={r.status} type={r.status}/><\/TD><\/tr>
              ))}
            <\/StyledTable>
            <div className="grid grid-cols-2 gap-5">
              <div>
                <SectionTitle>Attending Physician<\/SectionTitle>
                <StyledTable headers={["Field","Details"]}>
                  {data.doctor && Object.entries(data.doctor).map(([k,v],i) => (<tr key={k} className={i%2===1?"bg-sky-50":""}><TD className="text-left capitalize font-medium">{k}<\/TD><TD className="font-semibold">{String(v)}<\/TD><\/tr>))}
                <\/StyledTable>
              <\/div>
              <div>
                <SectionTitle>Insurance Information<\/SectionTitle>
                <StyledTable headers={["Field","Details"]}>
                  {data.insurance && Object.entries(data.insurance).map(([k,v],i) => (<tr key={k} className={i%2===1?"bg-sky-50":""}><TD className="text-left capitalize font-medium">{k}<\/TD><TD className="font-semibold">{k==='status'?<Badge text={String(v)} type={String(v)}/>:String(v)}<\/TD><\/tr>))}
                <\/StyledTable>
              <\/div>
            <\/div>
          <\/PageContainer>

          {/* PAGE 2: Wearable + Vital Signs */}
          <PageContainer pageNum={2}>
            <h2 className="text-lg font-bold text-[#1f4e6e] mb-4 mt-2 text-center">Wearable and Vital Signs<\/h2>
            <FigCaption top="mt-4">Figure 1: Heart Rate Trend (BPM) - Last 6 Weeks<\/FigCaption>
            <div className="flex justify-center mb-10">
              <LineChart width={640} height={250} data={data.hr_trend}>
                <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                <XAxis dataKey="d" tick={{fontSize:10}} />
                <YAxis domain={[50,160]} tick={{fontSize:10}} label={{value:'BPM',angle:-90,position:'insideLeft',fontSize:11}} />
                <RTooltip /><Legend wrapperStyle={{fontSize:10}} />
                <Line type="monotone" dataKey="v" stroke="#dc2626" strokeWidth={2.5} dot={{r:4}} name="Resting HR" isAnimationActive={false} />
              <\/LineChart>
            <\/div>
            <div className="flex gap-5 mb-10">
              <div className="flex-1">
                <FigCaption top="mt-0">Figure 2: Blood Oxygen (SpO2 %) - Last 7 Days<\/FigCaption>
                <AreaChart width={420} height={210} data={data.spo2_trend}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                  <XAxis dataKey="d" tick={{fontSize:10}} />
                  <YAxis domain={[85,100]} tick={{fontSize:10}} />
                  <RTooltip />
                  <Area type="monotone" dataKey="v" stroke="#0d9488" strokeWidth={2.5} fill="rgba(20,184,166,.18)" name="SpO2" isAnimationActive={false} />
                <\/AreaChart>
              <\/div>
              <div className="w-[230px] flex flex-col items-center">
                <FigCaption top="mt-0">Device Sync Status<\/FigCaption>
                <PieChart width={220} height={200}>
                  <Pie data={data.device_donut} cx="50%" cy="45%" outerRadius={68} innerRadius={34} dataKey="value" isAnimationActive={false} label={{fontSize:9}}>
                    {data.device_donut?.map((_,i) => <Cell key={i} fill={DEVICE_COLORS[i]} />)}
                  <\/Pie>
                  <Legend wrapperStyle={{fontSize:10}} />
                <\/PieChart>
              <\/div>
            <\/div>
            <FigCaption>Table 1: Latest Vital Signs<\/FigCaption>
            <StyledTable headers={["Vital Sign","Value","Normal Range","Status","Recorded At"]}>
              {data.vitals?.map((v,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD className="text-left font-medium">{v.sign}<\/TD><TD className="font-bold">{v.value}<\/TD><TD>{v.range}<\/TD><TD><Badge text={v.status} type={v.status}/><\/TD><TD className="text-[10px]">{v.at}<\/TD><\/tr>
              ))}
            <\/StyledTable>
          <\/PageContainer>

          {/* PAGE 3: AI Sessions + Response Time Chart */}
          <PageContainer pageNum={3}>
            <h2 className="text-lg font-bold text-[#1f4e6e] mb-4 mt-2 text-center">AI Sessions and Emergency Response<\/h2>
            <div className="flex gap-6 mb-12">
              <div className="flex-1 flex flex-col items-center">
                <FigCaption top="mt-4">Session Trigger Type<\/FigCaption>
                <PieChart width={240} height={210}>
                  <Pie data={data.trigger_donut} cx="50%" cy="45%" outerRadius={72} innerRadius={36} dataKey="value" isAnimationActive={false} label={{fontSize:10}}>
                    {data.trigger_donut?.map((_,i) => <Cell key={i} fill={TRIGGER_COLORS[i]} />)}
                  <\/Pie>
                  <Legend wrapperStyle={{fontSize:10}} />
                <\/PieChart>
              <\/div>
              <div className="flex-1 flex flex-col items-center">
                <FigCaption top="mt-4">Diagnosis Severity<\/FigCaption>
                <BarChart width={340} height={200} data={data.severity_bar} layout="vertical">
                  <CartesianGrid strokeDasharray="3 3" vertical={true} horizontal={false} />
                  <XAxis type="number" tick={{fontSize:10}} />
                  <YAxis dataKey="name" type="category" tick={{fontSize:10}} width={65} />
                  <Bar dataKey="count" isAnimationActive={false} barSize={24} radius={5}>
                    {data.severity_bar?.map((_,i) => <Cell key={i} fill={SEV_COLORS[i]} />)}
                  <\/Bar>
                <\/BarChart>
              <\/div>
            <\/div>
            <FigCaption>Table 2: Recent AI Sessions<\/FigCaption>
            <StyledTable headers={["#","Date","Trigger","Complaint","Confidence","Outcome"]}>
              {data.ai_sessions?.map((s,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD>{s.id}<\/TD><TD>{s.date}<\/TD><TD>{s.trigger}<\/TD><TD className="text-left">{s.complaint}<\/TD><TD className="font-bold">{s.confidence}<\/TD><TD className="text-left">{s.outcome}<\/TD><\/tr>
              ))}
            <\/StyledTable>
            <FigCaption top="mt-4">Figure 3: Emergency Response Time (Minutes)<\/FigCaption>
            <div className="flex justify-center mb-8">
              <BarChart width={600} height={210} data={data.response_bar}>
                <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                <XAxis dataKey="label" tick={{fontSize:10}} />
                <YAxis tick={{fontSize:10}} label={{value:'Minutes',angle:-90,position:'insideLeft',fontSize:11}} />
                <RTooltip /><Legend wrapperStyle={{fontSize:10}} />
                <Bar dataKey="time" fill="#dc2626" barSize={30} radius={5} name="Response Time (min)" isAnimationActive={false} />
              <\/BarChart>
            <\/div>
          <\/PageContainer>

          {/* PAGE 4: Alerts + Visits + Labs (3 Tables) */}
          <PageContainer pageNum={4}>
            <h2 className="text-lg font-bold text-[#1f4e6e] mb-2 mt-2 text-center">Alerts, Hospital Visits and Lab Results<\/h2>
            <FigCaption top="mt-6">Table 3: Emergency Alert History<\/FigCaption>
            <StyledTable headers={["Date/Time","Type","Severity","Trigger","Response","Time"]}>
              {data.alerts?.map((a,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD className="text-[10px]">{a.dt}<\/TD><TD>{a.type}<\/TD><TD><Badge text={a.sev} type={a.sev}/><\/TD><TD>{a.trigger}<\/TD><TD>{a.response}<\/TD><TD className="font-bold">{a.time}<\/TD><\/tr>
              ))}
            <\/StyledTable>
            <FigCaption>Table 4: Hospital Visits<\/FigCaption>
            <StyledTable headers={["Date","Hospital","Department","Reason","Duration","Outcome"]}>
              {data.visits?.map((v,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD>{v.date}<\/TD><TD className="text-left">{v.hospital}<\/TD><TD>{v.dept}<\/TD><TD>{v.reason}<\/TD><TD>{v.dur}<\/TD><TD>{v.out}<\/TD><\/tr>
              ))}
            <\/StyledTable>
            <FigCaption>Table 5: Laboratory Results<\/FigCaption>
            <StyledTable headers={["Test","Result","Reference","Unit","Flag"]}>
              {data.labs?.map((l,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD className="text-left font-medium">{l.test}<\/TD><TD className="font-bold">{l.result}<\/TD><TD>{l.ref}<\/TD><TD>{l.unit}<\/TD><TD><Badge text={l.flag} type={l.flag}/><\/TD><\/tr>
              ))}
            <\/StyledTable>
          <\/PageContainer>

          {/* PAGE 5: Care Plan + Contacts + AI Recs + Signature */}
          <PageContainer pageNum={5}>
            <h2 className="text-lg font-bold text-[#1f4e6e] mb-2 mt-2 text-center">Care Plan, Contacts and Recommendations<\/h2>
            <FigCaption top="mt-6">Table 6: Care Plan<\/FigCaption>
            <StyledTable headers={["Goal","Intervention","Frequency","Target","Progress"]}>
              {data.care_plan?.map((c,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD className="text-left font-medium">{c.goal}<\/TD><TD className="text-left">{c.intervention}<\/TD><TD>{c.freq}<\/TD><TD>{c.target}<\/TD><TD className="font-bold">{c.progress}<\/TD><\/tr>
              ))}
            <\/StyledTable>
            <FigCaption>Table 7: Emergency Contacts<\/FigCaption>
            <StyledTable headers={["Name","Relationship","Phone","Priority"]}>
              {data.emergency_contacts?.map((e,i) => (
                <tr key={i} className={i%2===1?"bg-sky-50":""}><TD className="text-left font-bold">{e.name}<\/TD><TD>{e.rel}<\/TD><TD>{e.phone}<\/TD><TD><Badge text={e.priority} type={e.priority}/><\/TD><\/tr>
              ))}
            <\/StyledTable>
            <SectionTitle top="mt-10">Comments:<\/SectionTitle>
            <div className="border border-gray-200 p-6 min-h-[100px] bg-white mb-8 mt-2">
              <p className="text-gray-500 italic text-sm m-0">No additional comments for this coverage period.<\/p>
            <\/div>
            <div className="flex justify-between items-end mt-2 px-2">
              <div className="font-bold text-[#1f4e6e] text-sm">
                Physician Signature: <span className="font-normal border-b-2 border-dashed border-gray-400 inline-block w-40 ml-2"><\/span>
              <\/div>
            <\/div>
          <\/PageContainer>

        <\/div>
      );
    }

    const root = ReactDOM.createRoot(document.getElementById('root'));
    root.render(<PatientFullReport />);
  <\/script>
  
  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/dist/umd/supabase.min.js"><\/script>
  <script>
    (function(){
      var sb = supabase.createClient('${sbUrl}', '${sbKey}');
      sb.channel('report-live')
        .on('postgres_changes', {event: '*', schema: 'public'}, function(payload){
          console.log('DB change detected:', payload);
          window.location.reload();
        })
        .subscribe();
    })();
  <\/script>
</body>
</html>`;
}
function buildLookupHtml() {
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Patient Lookup | MediCloud</title>
  <style>
    body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #e9eff5; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; }
    .container { background: #fff; padding: 40px; border-radius: 12px; box-shadow: 0 8px 30px rgba(0,0,0,0.1); width: 420px; text-align: center; border-bottom: 4px solid #2c5f8a; }
    .container img { height: 60px; margin-bottom: 25px; }
    h2 { margin-bottom: 15px; color: #1a365d; font-size: 22px; font-weight: 700; }
    p { margin-bottom: 25px; color: #555; font-size: 14px; }
    input { width: 100%; padding: 12px; margin-bottom: 20px; border: 1px solid #ccc; border-radius: 6px; box-sizing: border-box; font-size: 15px; outline: none; transition: border-color 0.3s; }
    input:focus { border-color: #2c5f8a; }
    button { width: 100%; padding: 12px; background: #2c5f8a; color: white; border: none; border-radius: 6px; font-size: 16px; font-weight: bold; cursor: pointer; transition: background 0.3s; }
    button:hover { background: #1f4e6e; }
  <\/style>
</head>
<body>
  <div class="container">
    <img src="${LOGO_MEDICLOUD}" alt="MediCloud Logo">
    <h2>Secure Vault Access</h2>
    <p>Please enter the unique ID to view full health records.</p>
    <div id="error"><\/div>
    <input type="text" id="patientId" placeholder="e.g. 550e8400-e29b-41d4-a716-446655440000">
    <button onclick="goToReport()">Fetch Report<\/button>
  <\/div>
  <script>
    function goToReport() {
      const pid = document.getElementById('patientId').value.trim();
      if (!pid) return;
      window.location.href = '?patient_id=' + pid + '&pdf=true&inline=true';
    }
    document.getElementById('patientId').addEventListener('keypress', function(e) {
      if (e.key === 'Enter') goToReport();
    });
  <\/script>
</body>
</html>`;
}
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
    const url = new URL(req.url);
    const patientId = url.searchParams.get('patient_id');
    if (!patientId) {
      const html = buildLookupHtml();
      return new Response(html, {
        headers: {
          ...corsHeaders,
          'Content-Type': 'text/html; charset=utf-8'
        }
      });
    }
    const SUPABASE_URL = Deno.env.get('SUPABASE_URL') || '';
    const SUPABASE_ANON_KEY = Deno.env.get('SUPABASE_ANON_KEY') || '';
    const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || SUPABASE_ANON_KEY;
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    /*
    if (Deno.args && !Deno.args.includes('--no-verify-jwt')) {
        const authHeader = req.headers.get('Authorization');
        if (!authHeader) {
            return new Response(JSON.stringify({ error: "Missing Auth header." }), {
                status: 401, headers: { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' }
            });
        }
        
        const token = authHeader.replace('Bearer ', '');
        const { data: { user }, error: authError } = await supabase.auth.getUser(token);

        if (authError || !user) {
            return new Response(JSON.stringify({ error: "Unauthorized access. Invalid JWT." }), {
                status: 401, headers: { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*' }
            });
        }
    }
    */ const { data: reportData, error: dbError } = await supabase.rpc('get_patient_full_report', {
      p_patient_id: patientId
    });
    if (dbError) {
      return new Response(JSON.stringify({
        error: "Database Error: " + dbError.message
      }), {
        status: 500,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json'
        }
      });
    }
    const html = buildReportHtml(reportData, SUPABASE_URL, SUPABASE_ANON_KEY);
    const isPdf = url.searchParams.get('pdf') === 'true' || url.searchParams.get('format') === 'pdf';
    if (isPdf) {
      console.log("--- PATIENT PDF GENERATION TRIGGERED ---");
      const API2PDF_KEY = Deno.env.get('API2PDF_KEY') || '1bbbdb0a-ec6a-4679-985e-6188bd834ed0';
      const api2pdfResponse = await fetch("https://v2.api2pdf.com/chrome/pdf/html", {
        method: "POST",
        headers: {
          "Authorization": API2PDF_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          html: html,
          inline: true,
          fileName: "Patient_Full_Report_" + patientId + ".pdf",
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
      if (!api2pdfResponse.ok) throw new Error("Api2Pdf Error: " + await api2pdfResponse.text());
      const pdfResult = await api2pdfResponse.json();
      const pdfBinary = await fetch(pdfResult.FileUrl).then((res)=>res.arrayBuffer());
      // AUTO-ARCHIVE TO STORAGE
      const fileName = "patient_full_report/" + patientId + "/report_" + Date.now() + ".pdf";
      const { data: uploadData, error: uploadError } = await supabase.storage.from('system-reports').upload(fileName, pdfBinary, {
        contentType: 'application/pdf',
        upsert: true
      });
      if (uploadError) {
        console.error("Storage Upload Error: ", uploadError);
        throw new Error("Storage Upload Failed: " + uploadError.message);
      }
      // INDEX IN system_reports
      let publicPdfUrl = SUPABASE_URL + "/storage/v1/object/public/system-reports/" + fileName;
      if (publicPdfUrl.includes('kong:8000')) {
        publicPdfUrl = publicPdfUrl.replace('http://kong:8000', 'http://localhost:54321');
      }
      const dbResponse = await fetch(SUPABASE_URL + "/rest/v1/system_reports", {
        method: "POST",
        headers: {
          "Authorization": "Bearer " + SUPABASE_SERVICE_ROLE_KEY,
          "apikey": SUPABASE_SERVICE_ROLE_KEY,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          patient_id: patientId,
          report_type: 'patient_full_report',
          file_url: publicPdfUrl,
          title: "Live Generated Patient Full Report for " + patientId
        })
      });
      if (!dbResponse.ok) {
        throw new Error("DB Insert Failed: " + await dbResponse.text());
      }
      return new Response(JSON.stringify({
        success: true,
        pdf_url: publicPdfUrl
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
