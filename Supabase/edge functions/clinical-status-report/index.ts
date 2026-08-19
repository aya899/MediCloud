// @ts-nocheck
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { PDFDocument, rgb, StandardFonts, PageSizes } from "https://esm.sh/pdf-lib@1.17.1";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
Deno.serve(async (req)=>{
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const patient_id = url.searchParams.get('patient_id');
    const isPdf = url.searchParams.get('html') !== 'true'; // Default is now to return PDF!
    if (!patient_id) {
      return new Response("Missing patient_id in URL", {
        status: 400,
        headers: corsHeaders
      });
    }
    // Call the RPC function to get patient info + latest reading
    const { data: reportData, error: dbError } = await supabase.rpc('get_health_insights_data', {
      p_patient_id: patient_id
    });
    if (dbError) {
      throw new Error(`Database Error: ${dbError.message}`);
    }
    if (!reportData || !reportData.latest_reading) {
      return new Response("No reading records found for this patient", {
        status: 404,
        headers: corsHeaders
      });
    }
    const patient = reportData.patient || {};
    const doctor = reportData.doctor || {};
    const reading = reportData.latest_reading || {};
    const heartRate = reading.heart_rate || 0;
    const isHighRisk = heartRate > 100;
    const doctorNameRaw = doctor.first_name ? `Dr. ${doctor.first_name} ${doctor.last_name || ''}`.trim() : null;
    const doctorName = doctorNameRaw || "Unassigned";
    const patientName = patient.first_name ? `${patient.first_name} ${patient.last_name || ''}`.trim() : "Youssef Ali";
    const signatureContent = doctorNameRaw ? `<span style="font-style: italic; color: #334155; font-size: 16px; font-weight: 500;">${doctorNameRaw}</span>` : `<span style="display: inline-block; width: 250px; border-bottom: 2px dotted #94a3b8;"></span>`;
    // Fetch latest insurance claim for this patient to get actual Procedure & Claim ID
    const { data: claimData } = await supabase.from('insurance_claims').select('claim_number, procedure_name').eq('patient_id', patient_id).order('submission_date', {
      ascending: false
    }).limit(1).single();
    // Dynamically assign Procedure from db, fallback to the risk logic if not found
    const procedure = claimData?.procedure_name || (isHighRisk ? "Emergency Cardiac Protocol" : "Routine Remote Monitoring");
    const claimId = claimData?.claim_number ? `#${claimData.claim_number}` : "N/A";
    // Format Date "04-04-2026"
    const dateObj = reading.created_at ? new Date(reading.created_at) : new Date();
    const formattedDate = `${String(dateObj.getDate()).padStart(2, '0')}-${String(dateObj.getMonth() + 1).padStart(2, '0')}-${dateObj.getFullYear()}`;
    // Styling constants based on risk
    const heartRateColor = isHighRisk ? '#dc2626' : '#ea4335';
    const boxBg = isHighRisk ? '#fef2f2' : '#f0fdf4';
    const boxBorder = isHighRisk ? '#ef4444' : '#22c55e';
    const badgeColor = isHighRisk ? '#ef4444' : '#22c55e';
    const badgeShadow = isHighRisk ? 'rgba(239, 68, 68, 0.4)' : 'rgba(34, 197, 94, 0.4)';
    const statusTitle = isHighRisk ? 'Health Status - Critical' : 'Health Status - Stable';
    const statusMsg = isHighRisk ? 'Immediate medical intervention required due to elevated heart rate detected during remote monitoring.' : 'I recommend full coverage for the Remote Monitoring on a routine, elective basis.';
    const badgeText = isHighRisk ? 'HIGH RISK' : 'NORMAL';
    const facultyLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg";
    const mtiLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg";
    const projectLogo = "https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg";
    const renderHtml = `<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Daily Clinical Status</title>
    <style>
        body { 
            font-family: 'Inter', 'Google Sans', Arial, sans-serif;
            background: white;
            color: #0f172a;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px 40px 40px 40px;
        }
        
        .header-logos {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }
        .header-logos img { height: 60px; object-fit: contain; }
        
        .report-header { text-align: center; margin-bottom: 20px; }
        .report-title { font-size: 20px; font-weight: bold; color: #1e6091; margin: 0 0 10px 0; }
        .report-subtitle { font-size: 11px; color: #6b7280; margin-bottom: 25px; }
        .header-line { border: none; border-top: 1px solid #1e293b; margin: 0 0 40px 0; }
        
        .row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 0;
            border-bottom: 1px solid #f1f5f9;
        }
        .label { color: #64748b; font-size: 14px; }
        .val { font-weight: bold; font-size: 14px; color: #0f172a; }
        .val.red { color: #ef4444; }
        .val.green { color: #22c55e; }
        
        .box {
            margin-top: 40px;
            border-radius: 8px;
            padding: 25px;
            position: relative;
        }
        .box.normal { background-color: #f0fdf4; }
        .box.high-risk { background-color: #fef2f2; }
        
        .pill {
            position: absolute;
            top: 25px;
            right: 25px;
            color: white;
            font-weight: bold;
            font-size: 11px;
            padding: 5px 15px;
            border-radius: 9999px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.1);
        }
        .pill.normal { background-color: #22c55e; }
        .pill.high-risk { background-color: #ef4444; }

        .box-title { font-weight: bold; font-size: 12px; margin-bottom: 12px; }
        .box.normal .box-title { color: #047857; }
        .box.high-risk .box-title { color: #991b1b; }

        .box-main { font-weight: bold; font-size: 18px; margin-bottom: 5px; }
        .box.normal .box-main { color: #064e3b; }
        .box.high-risk .box-main { color: #7f1d1d; }

        .box-desc { font-size: 13px; }
        .box.normal .box-desc { color: #065f46; }
        .box.high-risk .box-desc { color: #991b1b; }

        .comments-label { font-weight: bold; font-size: 14px; color: #334155; margin-top: 40px; margin-bottom: 10px; }
        .comments-box { border: 1px solid #cbd5e1; border-radius: 6px; min-height: 80px; padding: 15px; color: #475569; font-size: 13px; }

        .sig-container { border-top: 1px solid #cbd5e1; margin-top: 40px; padding-top: 20px; display: flex; align-items: center; }
        .sig-label { font-weight: bold; color: #0f172a; font-size: 14px; }
        .sig-name { font-style: italic; color: #334155; font-size: 14px; margin-left: 10px; }
        
        .footer { border-top: 1px solid #cbd5e1; margin-top: 80px; padding-top: 15px; display: flex; justify-content: space-between; color: #3b6b8b; font-size: 11px; }
    </style>
</head>
<body>
    <div class="header-logos">
        <img src="${mtiLogo}" alt="MTI Logo">
        <img src="${projectLogo}" alt="MediCloud Logo">
        <img src="${facultyLogo}" alt="Faculty Logo">
    </div>

    <div class="report-header">
        <h1 class="report-title">Daily Clinical Status</h1>
        <div class="report-subtitle">Report Generated: ${new Date().toLocaleString('en-US', {
      month: 'numeric',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit',
      second: '2-digit',
      hour12: true
    })}</div>
    </div>
    <hr class="header-line">

    <div class="row" style="border-top: none;">
        <div class="label">Patient Name</div>
        <div class="val">${patientName}</div>
    </div>
    <div class="row">
        <div class="label">Procedure</div>
        <div class="val">${procedure}</div>
    </div>
    <div class="row">
        <div class="label">Claim ID</div>
        <div class="val">${claimId}</div>
    </div>
    <div class="row">
        <div class="label">Heart Rate</div>
        <div class="val ${isHighRisk ? 'red' : 'green'}">${heartRate} BPM</div>
    </div>

    <div class="box ${isHighRisk ? 'high-risk' : 'normal'}">
        <div class="pill ${isHighRisk ? 'high-risk' : 'normal'}">${badgeText}</div>
        <div class="box-title">Attending Doctor Recommendation</div>
        <div class="box-main">${statusTitle}</div>
        <div class="box-desc">${statusMsg}</div>
    </div>

    <div class="comments-label">Comments:</div>
    <div class="comments-box">${reading.comments || reading.notes || 'No clinical comments provided for this session.'}</div>

    <div class="sig-container">
        <div class="sig-label">Doctor's Signature:</div>
        ${doctorNameRaw ? `<div class="sig-name">${doctorNameRaw}</div>` : ''}
    </div>
    
    <div class="footer">
        <div>MediCloud system - Confidential report</div>
        <div>Page 1 of 1</div>
    </div>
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
      slate: rgb(0.059, 0.090, 0.165),
      grayLabel: rgb(0.392, 0.455, 0.545),
      lightGray: rgb(0.796, 0.835, 0.882),
      veryLight: rgb(0.945, 0.961, 0.976),
      red: rgb(0.937, 0.267, 0.267),
      green: rgb(0.133, 0.773, 0.369),
      white: rgb(1, 1, 1),
      boxRedBg: rgb(0.996, 0.949, 0.949),
      boxGreenBg: rgb(0.941, 0.992, 0.957),
      darkGreenTitle: rgb(0.016, 0.471, 0.341),
      darkGreenMain: rgb(0.024, 0.306, 0.231),
      darkGreenDesc: rgb(0.024, 0.373, 0.275),
      darkRedTitle: rgb(0.600, 0.106, 0.106),
      darkRedMain: rgb(0.498, 0.114, 0.114),
      darkRedDesc: rgb(0.600, 0.106, 0.106),
      titleBlue: rgb(0.118, 0.376, 0.569),
      headerBorder: rgb(0.118, 0.161, 0.231),
      footerBlue: rgb(0.231, 0.420, 0.545),
      accentBlue: rgb(0.122, 0.306, 0.431)
    };
    const valColor = isHighRisk ? C.red : C.green;
    const boxBgPdf = isHighRisk ? C.boxRedBg : C.boxGreenBg;
    const boxBorderPdf = isHighRisk ? C.red : C.green;
    const boxTitleColor = isHighRisk ? C.darkRedTitle : C.darkGreenTitle;
    const boxMainColor = isHighRisk ? C.darkRedMain : C.darkGreenMain;
    const boxDescColor = isHighRisk ? C.darkRedDesc : C.darkGreenDesc;
    const tryFetchImage = async (url)=>{
      try {
        const res = await fetch(url);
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
    let y = height - 30; // top margin
    const M = 40;
    const CW = width - M * 2;
    // Logos
    if (imgMti) {
      const d = imgMti.scaleToFit(60, 50);
      page.drawImage(imgMti, {
        x: M,
        y: y - d.height,
        ...d
      });
    }
    if (imgProj) {
      const d = imgProj.scaleToFit(60, 45);
      page.drawImage(imgProj, {
        x: width / 2 - d.width / 2,
        y: y - d.height,
        ...d
      });
    }
    if (imgFac) {
      const d = imgFac.scaleToFit(60, 50);
      page.drawImage(imgFac, {
        x: width - M - d.width,
        y: y - d.height,
        ...d
      });
    }
    y -= 65;
    // Header Title
    const titleText = "Daily Clinical Status";
    const subtitleText = `Report Generated: ${new Date().toLocaleString('en-US', {
      month: 'numeric',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit',
      second: '2-digit',
      hour12: true
    })}`;
    page.drawText(titleText, {
      x: width / 2 - bold.widthOfTextAtSize(titleText, 20) / 2,
      y,
      size: 20,
      font: bold,
      color: C.titleBlue
    });
    y -= 20;
    page.drawText(subtitleText, {
      x: width / 2 - reg.widthOfTextAtSize(subtitleText, 11) / 2,
      y,
      size: 11,
      font: reg,
      color: C.grayLabel
    });
    y -= 20;
    page.drawLine({
      start: {
        x: M,
        y
      },
      end: {
        x: M + CW,
        y
      },
      thickness: 1,
      color: C.headerBorder
    });
    y -= 40;
    const drawRow = (label, val, renderColor = C.slate)=>{
      page.drawText(label, {
        x: M,
        y,
        size: 12,
        font: reg,
        color: C.grayLabel
      });
      const valW = bold.widthOfTextAtSize(val, 12);
      page.drawText(val, {
        x: M + CW - valW,
        y,
        size: 12,
        font: bold,
        color: renderColor
      });
      y -= 15;
      page.drawLine({
        start: {
          x: M,
          y
        },
        end: {
          x: M + CW,
          y
        },
        thickness: 1,
        color: C.veryLight
      });
      y -= 25;
    };
    drawRow("Patient Name", patientName, C.slate);
    drawRow("Procedure", procedure, C.slate);
    drawRow("Claim ID", claimId, C.slate);
    drawRow("Heart Rate", `${heartRate} BPM`, valColor);
    y -= 20;
    // Clinical Assessment Box
    const boxHeight = 100;
    page.drawRectangle({
      x: M,
      y: y - boxHeight,
      width: CW,
      height: boxHeight,
      color: boxBgPdf
    });
    y -= 30;
    page.drawText("Attending Doctor Recommendation", {
      x: M + 20,
      y,
      size: 11,
      font: bold,
      color: boxTitleColor
    });
    // Pill
    const pillW = bold.widthOfTextAtSize(badgeText, 10) + 24;
    page.drawRectangle({
      x: M + CW - pillW - 20,
      y: y - 5,
      width: pillW,
      height: 20,
      color: boxBorderPdf,
      opacity: 1
    });
    const textW = bold.widthOfTextAtSize(badgeText, 10);
    page.drawText(badgeText, {
      x: M + CW - 20 - pillW / 2 - textW / 2,
      y: y + 2,
      size: 10,
      font: bold,
      color: C.white
    });
    y -= 25;
    page.drawText(statusTitle, {
      x: M + 20,
      y,
      size: 16,
      font: bold,
      color: boxMainColor
    });
    y -= 22;
    // Wrap box desc
    const words = statusMsg.split(' ');
    let line = '';
    let lineY = y;
    for (let w of words){
      let testLine = line + w + ' ';
      if (reg.widthOfTextAtSize(testLine, 11) > CW - 40) {
        page.drawText(line, {
          x: M + 20,
          y: lineY,
          size: 11,
          font: reg,
          color: boxDescColor
        });
        line = w + ' ';
        lineY -= 14;
      } else {
        line = testLine;
      }
    }
    page.drawText(line, {
      x: M + 20,
      y: lineY,
      size: 11,
      font: reg,
      color: boxDescColor
    });
    y -= 70;
    // Comments
    page.drawText("Comments:", {
      x: M,
      y,
      size: 12,
      font: bold,
      color: C.slate
    });
    y -= 15;
    const cBoxH = 80;
    page.drawRectangle({
      x: M,
      y: y - cBoxH,
      width: CW,
      height: cBoxH,
      color: C.white,
      borderColor: C.lightGray,
      borderWidth: 1
    });
    const comments = String(reading.comments || reading.notes || 'No clinical comments provided for this session.');
    page.drawText(comments.slice(0, 100), {
      x: M + 15,
      y: y - 25,
      size: 11,
      font: reg,
      color: C.grayLabel
    });
    y -= cBoxH;
    y -= 40;
    // Footer Signature
    page.drawLine({
      start: {
        x: M,
        y
      },
      end: {
        x: M + CW,
        y
      },
      thickness: 1,
      color: C.lightGray
    });
    y -= 25;
    const sigLabel = "Doctor's Signature:";
    page.drawText(sigLabel, {
      x: M,
      y,
      size: 12,
      font: bold,
      color: C.slate
    });
    if (doctorNameRaw) {
      const sigLabelW = bold.widthOfTextAtSize(sigLabel, 12);
      page.drawText(doctorNameRaw, {
        x: M + sigLabelW + 8,
        y,
        size: 12,
        font: italic,
        color: C.slate
      });
    }
    // Footer Wrap
    page.drawLine({
      start: {
        x: M,
        y: 35
      },
      end: {
        x: width - M,
        y: 35
      },
      thickness: 1,
      color: C.lightGray
    });
    page.drawText("MediCloud system - Confidential report", {
      x: M,
      y: 20,
      size: 11,
      font: reg,
      color: C.footerBlue
    });
    page.drawText("Page 1 of 1", {
      x: width - M - reg.widthOfTextAtSize("Page 1 of 1", 11),
      y: 20,
      size: 11,
      font: reg,
      color: C.footerBlue
    });
    const pdfBytes = await pdf.save();
    const pdfFileName = `Insight_${patient_id.substring(0, 8)}.pdf`;
    // -------------------------------------------------------------
    // SAVE TO SUPABASE STORAGE
    // -------------------------------------------------------------
    const bucketName = 'system-reports';
    const timestampStr = new Date().toISOString().replace(/[:.]/g, '-');
    const filePath = `clinical-status-report/${patient_id}/status_${timestampStr}.pdf`;
    console.log(`Attempting to upload PDF to bucket: ${bucketName}, path: ${filePath}`);
    // Convert Uint8Array to ArrayBuffer for Deno network transit safety
    const pdfArrayBuffer = pdfBytes.buffer;
    const { error: uploadError } = await supabase.storage.from(bucketName).upload(filePath, pdfArrayBuffer, {
      contentType: 'application/pdf',
      upsert: true
    });
    if (uploadError) {
      console.error("Storage upload error details:", JSON.stringify(uploadError));
    } else {
      console.log("PDF successfully uploaded to storage.");
      const { data: publicUrlData } = supabase.storage.from(bucketName).getPublicUrl(filePath);
      if (publicUrlData?.publicUrl) {
        // 1. Upsert into patient_daily_reports (for get-patient-daily-reports API)
        const { error: dbError } = await supabase.from('patient_daily_reports').upsert({
          patient_id: patient_id,
          pdf_url: publicUrlData.publicUrl,
          report_date: new Date().toISOString().split('T')[0]
        }, {
          onConflict: 'patient_id, report_date'
        });
        if (dbError) console.error("DB Upsert error:", dbError.message);
        // 2. Insert into system_reports (for get_all_system_reports_json RPC)
        const { error: sysError } = await supabase.from('system_reports').upsert({
          file_url: publicUrlData.publicUrl,
          report_type: 'daily_clinical_status',
          patient_id: patient_id,
          hospital_id: null
        });
        if (sysError) console.error('system_reports insert error:', sysError.message);
        else console.log('Inserted into system_reports successfully.');
      }
    }
    // -------------------------------------------------------------
    if (isPdf) {
      const _pdfHeaders = new Headers(corsHeaders);
      _pdfHeaders.set('Content-Type', 'application/pdf');
      _pdfHeaders.set('Content-Disposition', `inline; filename="${pdfFileName}"`);
      return new Response(pdfBytes, {
        status: 200,
        headers: _pdfHeaders
      });
    }
    // Default HTML Response
    const _htmlHeaders = new Headers(corsHeaders);
    _htmlHeaders.set('Content-Type', 'text/html; charset=utf-8');
    return new Response(renderHtml, {
      status: 200,
      headers: _htmlHeaders
    });
  } catch (err) {
    console.error(err);
    const _errHeaders = new Headers(corsHeaders);
    _errHeaders.set('Content-Type', 'text/html; charset=utf-8');
    return new Response(`<!DOCTYPE html><html><body><h1>Error</h1><p>${err.message}</p></body></html>`, {
      status: 500,
      headers: _errHeaders
    });
  }
});
