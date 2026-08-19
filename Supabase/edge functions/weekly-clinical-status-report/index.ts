// @ts-nocheck
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";
import { PDFDocument, rgb, StandardFonts, PageSizes } from "https://esm.sh/pdf-lib@1.17.1";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
Deno.serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: corsHeaders
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const isPdf = url.searchParams.get('html') !== 'true'; // Default is now to return PDF!
    // --- Data Fetching (Last 7 Days) ---
    const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString();
    const { data: recentReadings } = await supabase.from('heart_health_readings').select('*, patients!inner(first_name, last_name, id)').gte('created_at', sevenDaysAgo).order('created_at', {
      ascending: false
    });
    const { data: claimsData } = await supabase.from('insurance_claims').select('patient_id, procedure_name').gte('created_at', sevenDaysAgo);
    // --- Aggregations ---
    const urgent_cases = recentReadings?.filter((r)=>r.heart_rate > 100).length || 0;
    const normal_cases = recentReadings?.filter((r)=>r.heart_rate <= 100).length || 0;
    const total_patients = urgent_cases + normal_cases;
    const patientClaimMap = {};
    if (claimsData) {
      for (const claim of claimsData){
        if (claim.patient_id && claim.procedure_name) {
          patientClaimMap[claim.patient_id] = claim.procedure_name;
        }
      }
    }
    // 1. Build the Table Data first (Last 8)
    const patients = (recentReadings || []).slice(0, 8).map((r)=>({
        patient_name: r.patients?.first_name ? `${r.patients.first_name} ${r.patients.last_name || ''}`.trim() : 'Unknown Patient',
        proc: patientClaimMap[r.patient_id] || 'General Checkup',
        h_rate: String(r.heart_rate || 0),
        status: r.heart_rate > 100 ? 'Urgent' : 'Stable'
      }));
    if (patients.length === 0) {
      patients.push({
        patient_name: 'No records',
        proc: '-',
        h_rate: '-',
        status: '-'
      });
    }
    // 2. Build Graph Data ONLY from what is in the table (Sync)
    const currentProcMap = {};
    for (const p of patients){
      if (p.proc !== '-') {
        currentProcMap[p.proc] = (currentProcMap[p.proc] || 0) + 1;
      }
    }
    const procedures = Object.keys(currentProcMap).map((k)=>({
        name: k,
        count: currentProcMap[k]
      })).sort((a, b)=>b.count - a.count);
    if (procedures.length === 0) procedures.push({
      name: 'System Check',
      count: 0
    });
    // --- Environment Variables ---
    const timestampStr = new Date().toLocaleString('en-US', {
      month: 'numeric',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit',
      second: '2-digit',
      hour12: true
    });
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    // --- HTML TEMPLATE ---
    const renderHtml = `
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Weekly Clinical Status</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body { 
            font-family: 'Inter', 'Google Sans', Arial, sans-serif;
            background: #ffffff;
            color: #0f172a;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px 40px 40px 40px;
        }
        
        .header-logos { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; }
        .header-logos img { height: 60px; object-fit: contain; }
        
        .report-header { text-align: center; margin-bottom: 20px; }
        .report-title { font-size: 20px; font-weight: bold; color: #1e6091; margin: 0 0 10px 0; }
        .report-subtitle { font-size: 11px; color: #64748b; margin-bottom: 25px; }
        .header-line { border: none; border-top: 1px solid #1e293b; margin: 0 0 40px 0; }
        
        .stats-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-bottom: 40px; }
        .stat-card {
            background: #ffffff; padding: 20px; border-radius: 8px; border: 1px solid #f1f5f9;
            box-shadow: 0 2px 10px rgba(0,0,0,0.03); border-left: 4px solid #2A988F;
        }
        .stat-card.urgent { border-left-color: #dc2626; }
        .stat-card.stable { border-left-color: #059669; }
        
        .stat-label { font-size: 12px; color: #64748b; margin-bottom: 8px; display: block; }
        .stat-val { font-size: 28px; font-weight: bold; color: #2A988F; }
        .urgent-val { color: #dc2626; }
        .stable-val { color: #059669; }

        .section-title { font-size: 16px; font-weight: bold; color: #1e6091; margin-bottom: 20px; }

        .chart-container { height: 280px; margin-bottom: 40px; padding: 0 20px; }
        
        table { width: 100%; border-collapse: collapse; margin-bottom: 40px; }
        th { text-align: left; font-size: 11px; color: #64748b; padding: 12px 10px; border-bottom: 2px solid #f1f5f9; }
        td { padding: 15px 10px; font-size: 12px; border-bottom: 1px solid #f1f5f9; color: #0f172a; }
        .status-badge { padding: 4px 12px; border-radius: 20px; font-size: 10px; font-weight: bold; }
        .badge-urgent { background: #fee2e2; color: #dc2626; }
        .badge-stable { background: #dcfce7; color: #059669; }

        .comments-label { font-weight: bold; color: #0f172a; font-size: 12px; margin-bottom: 5px; }
        .comments-box { border: 1px solid #cbd5e1; border-radius: 4px; min-height: 80px; padding: 15px; font-size: 11px; color: #64748b; margin-bottom: 40px; }
        
        .footer-line { border-top: 1px solid #cbd5e1; margin-bottom: 25px; }
        .sig-container { display: flex; align-items: center; margin-bottom: 40px; }
        .sig-label { font-weight: bold; color: #0f172a; font-size: 12px; }
        .footer { border-top: 1px solid #cbd5e1; padding-top: 15px; display: flex; justify-content: space-between; color: #3b6b8b; font-size: 11px; }
    </style>
</head>
<body>
    <div class="header-logos">
        <img src="${mtiLogo}" alt="MTI Logo">
        <img src="${projectLogo}" alt="MediCloud Logo">
        <img src="${facultyLogo}" alt="Faculty Logo">
    </div>

    <div class="report-header">
        <h1 class="report-title">Weekly Clinical Status</h1>
        <div class="report-subtitle">Report Generated: ${timestampStr}</div>
    </div>
    <hr class="header-line">

    <div class="stats-grid">
        <div class="stat-card">
            <span class="stat-label">TOTAL ADMISSIONS</span>
            <span class="stat-val">${total_patients}</span>
        </div>
        <div class="stat-card urgent">
            <span class="stat-label">URGENT CASES</span>
            <span class="stat-val urgent-val">${urgent_cases}</span>
        </div>
        <div class="stat-card stable">
            <span class="stat-label">STABLE PATIENTS</span>
            <span class="stat-val stable-val">${normal_cases}</span>
        </div>
    </div>

    <div class="section-title">Procedure Demand Overview</div>
    <div class="chart-container">
        <canvas id="demandChart"></canvas>
    </div>

    <div class="section-title">Recent Medical Logs</div>
    <table>
        <thead><tr><th>Patient</th><th>Procedure</th><th>Vitals</th><th>Status</th></tr></thead>
        <tbody>
            ${patients.map((p)=>`<tr>
                <td style="font-weight: bold; text-transform: uppercase;">${p.patient_name}</td>
                <td style="color: #64748b;">${p.proc}</td>
                <td style="font-weight: bold; color: ${p.status === 'Urgent' ? '#dc2626' : '#059669'};">${p.h_rate} BPM</td>
                <td><span class="status-badge ${p.status === 'Urgent' ? 'badge-urgent' : 'badge-stable'}">${p.status}</span></td>
            </tr>`).join('')}
        </tbody>
    </table>

    <div class="comments-label">Comments:</div>
    <div class="comments-box">Weekly operational and clinical tolerances strictly maintained.</div>

    <div class="footer-line"></div>
    
    <div class="footer">
        <div>MediCloud system - Confidential report</div>
        <div>Page 1 of 1</div>
    </div>

    <script>
        const ctx = document.getElementById('demandChart').getContext('2d');
        const procData = ${JSON.stringify(procedures)};
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: procData.map(d => d.name),
                datasets: [{
                    data: procData.map(d => d.count),
                    backgroundColor: '#1e6091',
                    borderRadius: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } }
            }
        });
    </script>
</body>
</html>`;
    // --- PDF Generation via pdf-lib ---
    const pdf = await PDFDocument.create();
    const page = pdf.addPage(PageSizes.A4);
    const { width, height } = page.getSize();
    const bold = await pdf.embedFont(StandardFonts.HelveticaBold);
    const reg = await pdf.embedFont(StandardFonts.Helvetica);
    const italic = await pdf.embedFont(StandardFonts.HelveticaOblique);
    const C = {
      primary: rgb(0.118, 0.376, 0.569),
      footerBlue: rgb(0.231, 0.420, 0.545),
      border: rgb(0.85, 0.90, 0.95),
      lightBg: rgb(0.95, 0.97, 0.99),
      zebra: rgb(0.97, 0.98, 0.99),
      gray: rgb(0.44, 0.44, 0.44),
      green: rgb(0.020, 0.588, 0.412),
      greenBg: rgb(0.90, 0.98, 0.94),
      greenTxt: rgb(0.06, 0.45, 0.29),
      red: rgb(0.863, 0.149, 0.149),
      redBg: rgb(0.99, 0.92, 0.92),
      redTxt: rgb(0.60, 0.13, 0.13),
      white: rgb(1, 1, 1),
      dark: rgb(0, 0, 0)
    };
    const drawPill = (x, y, w, h, color)=>{
      const r = h / 2;
      page.drawCircle({
        x: x + r,
        y: y + r,
        size: r,
        color
      });
      page.drawCircle({
        x: x + w - r,
        y: y + r,
        size: r,
        color
      });
      page.drawRectangle({
        x: x + r,
        y,
        width: w - h,
        height: h,
        color
      });
    };
    const tryFetchImage = async (imgUrl)=>{
      try {
        const res = await fetch(imgUrl);
        if (res.ok) return await res.arrayBuffer();
      } catch (e) {}
      return null;
    };
    const [mtiBuf, projBuf, facBuf] = await Promise.all([
      tryFetchImage(mtiLogo),
      tryFetchImage(projectLogo),
      tryFetchImage(facultyLogo)
    ]);
    const tryEmbed = async (buf)=>{
      if (buf) {
        try {
          return await pdf.embedJpg(buf);
        } catch (e) {
          return await pdf.embedPng(buf).catch(()=>null);
        }
      }
      return null;
    };
    const imgMti = await tryEmbed(mtiBuf);
    const imgProj = await tryEmbed(projBuf);
    const imgFac = await tryEmbed(facBuf);
    // --- DRAWING ---
    let y = height - 40;
    const M = 40;
    const CW = width - M * 2;
    // 1. Logos
    if (imgMti) {
      const d = imgMti.scaleToFit(60, 45);
      page.drawImage(imgMti, {
        x: M,
        y: y - d.height,
        ...d
      });
    }
    if (imgProj) {
      const d = imgProj.scaleToFit(60, 40);
      page.drawImage(imgProj, {
        x: width / 2 - d.width / 2,
        y: y - d.height,
        ...d
      });
    }
    if (imgFac) {
      const d = imgFac.scaleToFit(60, 45);
      page.drawImage(imgFac, {
        x: width - M - d.width,
        y: y - d.height,
        ...d
      });
    }
    y -= 65;
    // 2. Header
    const titleText = "Weekly Clinical Status";
    const subtitleText = `Report Generated: ${timestampStr}`;
    page.drawText(titleText, {
      x: width / 2 - bold.widthOfTextAtSize(titleText, 20) / 2,
      y,
      size: 20,
      font: bold,
      color: C.primary
    });
    y -= 18;
    page.drawText(subtitleText, {
      x: width / 2 - reg.widthOfTextAtSize(subtitleText, 11) / 2,
      y,
      size: 11,
      font: reg,
      color: C.gray
    });
    y -= 25;
    page.drawLine({
      start: {
        x: M,
        y
      },
      end: {
        x: M + CW,
        y
      },
      thickness: 1.5,
      color: rgb(0, 0, 0)
    });
    y -= 40;
    // 3. Stat Cards removed as requested
    // 4. Bar Chart with Axes
    page.drawText("Procedure Demand Overview", {
      x: M,
      y,
      size: 13,
      font: bold,
      color: C.primary
    });
    y -= 20;
    const chartH = 70;
    const chartY = y - chartH;
    const maxVal = Math.max(...procedures.map((p)=>p.count), 4);
    page.drawLine({
      start: {
        x: M + 20,
        y: chartY
      },
      end: {
        x: M + 20,
        y: chartY + chartH
      },
      thickness: 1,
      color: C.slate400
    });
    page.drawLine({
      start: {
        x: M + 20,
        y: chartY
      },
      end: {
        x: M + CW,
        y: chartY
      },
      thickness: 1,
      color: C.slate400
    });
    const ySteps = [
      0,
      Math.ceil(maxVal / 2),
      maxVal
    ];
    ySteps.forEach((val)=>{
      const ny = chartY + val / maxVal * chartH;
      page.drawText(String(val), {
        x: M + 5,
        y: ny - 3,
        size: 9,
        font: reg,
        color: C.gray
      });
      page.drawLine({
        start: {
          x: M + 18,
          y: ny
        },
        end: {
          x: M + CW,
          y: ny
        },
        thickness: 0.5,
        color: C.lightBg
      });
    });
    const gap = Math.min((CW - 60) / Math.max(procedures.length, 1), 100);
    procedures.forEach((p, i)=>{
      const barH = p.count / maxVal * chartH;
      const bx = M + 45 + i * gap;
      page.drawRectangle({
        x: bx,
        y: chartY + 1,
        width: 14,
        height: barH,
        color: C.primary
      });
      // Truncate long procedure names to prevent extreme overflow
      let label = p.name;
      if (label.length > 18) label = label.substring(0, 16) + '...';
      page.drawText(label, {
        x: bx + 4,
        y: chartY - 8,
        size: 8,
        font: reg,
        color: C.primary,
        rotate: {
          type: 'degrees',
          angle: -90
        }
      });
    });
    y = chartY - 95; // Enough space for up to 18 chars at size 8
    // 5. Medical Activity Table
    page.drawText("Recent Medical Logs", {
      x: M,
      y,
      size: 14,
      font: bold,
      color: C.primary
    });
    y -= 15; // Reduced from 20
    const logCols = [
      CW * 0.35,
      CW * 0.30,
      CW * 0.20,
      CW * 0.15
    ];
    const logLabels = [
      "Patient",
      "Procedure",
      "Vitals",
      "Status"
    ];
    const TH = 27;
    page.drawRectangle({
      x: M,
      y: y - TH,
      width: CW,
      height: TH,
      color: C.lightBg
    });
    let lc = M;
    logLabels.forEach((l, i)=>{
      page.drawText(l, {
        x: lc + 8,
        y: y - TH + 9,
        size: 10,
        font: bold,
        color: C.primary
      });
      lc += logCols[i];
      if (i < logLabels.length - 1) page.drawLine({
        start: {
          x: lc,
          y
        },
        end: {
          x: lc,
          y: y - TH
        },
        thickness: 0.5,
        color: C.border
      });
    });
    page.drawRectangle({
      x: M,
      y: y - TH,
      width: CW,
      height: TH,
      borderColor: C.border,
      borderWidth: 0.5
    });
    y -= TH;
    patients.forEach((p, i)=>{
      const RH = 28;
      lc = M;
      if (i % 2 === 1) {
        page.drawRectangle({
          x: M,
          y: y - RH,
          width: CW,
          height: RH,
          color: C.zebra
        });
      }
      page.drawText(p.patient_name.substring(0, 20), {
        x: lc + 8,
        y: y - RH + 10,
        size: 10,
        font: bold,
        color: C.dark
      });
      lc += logCols[0];
      page.drawText(p.proc.substring(0, 18), {
        x: lc + 8,
        y: y - RH + 10,
        size: 10,
        font: reg,
        color: C.gray
      });
      lc += logCols[1];
      page.drawText(`${p.h_rate} BPM`, {
        x: lc + 8,
        y: y - RH + 10,
        size: 10,
        font: bold,
        color: p.status === 'Urgent' ? C.red : C.green
      });
      lc += logCols[2];
      const isUrg = p.status === 'Urgent';
      const pillW = 50;
      const pillH = 16;
      const px = lc + 6, py = y - RH + 6;
      drawPill(px, py, pillW, pillH, isUrg ? C.redBg : C.greenBg);
      page.drawText(p.status, {
        x: px + pillW / 2 - bold.widthOfTextAtSize(p.status, 8) / 2,
        y: y - RH + 10,
        size: 8,
        font: bold,
        color: isUrg ? C.redTxt : C.greenTxt
      });
      page.drawLine({
        start: {
          x: M,
          y: y - RH
        },
        end: {
          x: M + CW,
          y: y - RH
        },
        thickness: 0.5,
        color: C.border
      });
      page.drawLine({
        start: {
          x: M,
          y
        },
        end: {
          x: M,
          y: y - RH
        },
        thickness: 0.5,
        color: C.border
      });
      page.drawLine({
        start: {
          x: M + CW,
          y
        },
        end: {
          x: M + CW,
          y: y - RH
        },
        thickness: 0.5,
        color: C.border
      });
      let dx = M;
      logCols.forEach((w, j)=>{
        dx += w;
        if (j < logCols.length - 1) page.drawLine({
          start: {
            x: dx,
            y
          },
          end: {
            x: dx,
            y: y - RH
          },
          thickness: 0.5,
          color: C.border
        });
      });
      y -= RH;
    });
    // 6. Comments & Signature
    y -= 20; // Increased spacing between table and Comments
    page.drawText("Comments:", {
      x: M,
      y,
      size: 12,
      font: bold,
      color: C.primary
    });
    y -= 15;
    const cBoxH = 50;
    page.drawRectangle({
      x: M,
      y: y - cBoxH,
      width: CW,
      height: cBoxH,
      borderColor: C.border,
      borderWidth: 1,
      color: C.white
    });
    page.drawText("No additional clinical comments for this week.", {
      x: M + 15,
      y: y - 22,
      size: 10,
      font: italic,
      color: C.gray
    });
    y -= cBoxH + 15;
    page.drawLine({
      start: {
        x: M,
        y
      },
      end: {
        x: M + CW,
        y
      },
      thickness: 0.5,
      color: C.border
    });
    y -= 20;
    page.drawText("Signature:", {
      x: M,
      y,
      size: 12,
      font: bold,
      color: C.primary
    });
    page.drawText("....................................................", {
      x: M + 75,
      y: y,
      size: 12,
      font: bold,
      color: C.primary
    });
    // 7. Fixed Footer (Sync with Monthly/Insurance style)
    const fy = 25;
    page.drawLine({
      start: {
        x: M,
        y: fy + 14
      },
      end: {
        x: width - M,
        y: fy + 14
      },
      thickness: 0.5,
      color: C.border
    });
    page.drawText("MediCloud System - Confidential Report", {
      x: M,
      y: fy,
      size: 8.5,
      font: reg,
      color: C.gray
    });
    const pt = "Page 1 of 1";
    page.drawText(pt, {
      x: width - M - reg.widthOfTextAtSize(pt, 8.5),
      y: fy,
      size: 8.5,
      font: reg,
      color: C.gray
    });
    const pdfBytes = await pdf.save();
    const pdfFileName = `Weekly_Clinical_Report_${Date.now()}.pdf`;
    // Validate Environment
    const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
    if (!serviceKey) {
      console.error("CRITICAL: SUPABASE_SERVICE_ROLE_KEY is missing from environment variables!");
    }
    // Archive with precise path and folder
    const timestamp = Date.now();
    const storagePath = `weekly-clinical-status-report/weekly_${timestamp}.pdf`;
    console.log(`Uploading to: system-reports/${storagePath}`);
    const { data: uploadData, error: storageErr } = await supabase.storage.from('system-reports').upload(storagePath, pdfBytes, {
      contentType: 'application/pdf',
      upsert: true
    });
    if (storageErr) {
      console.error("STORAGE ERROR DETAILS:", JSON.stringify(storageErr));
    } else {
      console.log("STORAGE SUCCESS:", uploadData);
      // Insert into system_reports for get_all_system_reports_json RPC
      const { data: publicUrlData } = supabase.storage.from('system-reports').getPublicUrl(storagePath);
      if (publicUrlData?.publicUrl) {
        const { error: dbError } = await supabase.from('system_reports').upsert({
          file_url: publicUrlData.publicUrl,
          report_type: 'weekly_clinical_status',
          patient_id: null,
          hospital_id: null
        });
        if (dbError) console.error('system_reports insert error:', dbError.message);
        else console.log('Inserted into system_reports successfully.');
      }
    }
    if (isPdf) {
      const _pdfHeaders = new Headers(corsHeaders);
      _pdfHeaders.set('Content-Type', 'application/pdf');
      _pdfHeaders.set('Content-Disposition', `inline; filename="${pdfFileName}"`);
      return new Response(pdfBytes, {
        status: 200,
        headers: _pdfHeaders
      });
    }
    const _htmlHeaders = new Headers(corsHeaders);
    _htmlHeaders.set('Content-Type', 'text/html; charset=utf-8');
    return new Response(renderHtml, {
      status: 200,
      headers: _htmlHeaders
    });
  } catch (err) {
    console.error("GLOBAL ERROR:", err);
    const _errHeaders = new Headers(corsHeaders);
    _errHeaders.set('Content-Type', 'text/html; charset=utf-8');
    return new Response(`Error: ${err.message}`, {
      status: 500,
      headers: _errHeaders
    });
  }
});
