// @ts-nocheck
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";
import { PDFDocument, rgb, StandardFonts, LineCapStyle } from "https://esm.sh/pdf-lib@1.17.1";
const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: CORS
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const url = new URL(req.url);
    const customComment = url.searchParams.get('comment') || '';
    // Fetch claims with patient names and status for richer table display
    const { data: allClaims, error: fetchError } = await supabase.from('insurance_claims').select('claim_id, patient_id, procedure_name, estimated_cost, created_at, approval_status, patients(first_name, last_name)').order('created_at', {
      ascending: false
    }).limit(500);
    if (fetchError) throw fetchError;
    // Smart Date Filter: Target today, but if no data today, use the most recent date in DB
    const today = new Date();
    let targetCairoDate = new Intl.DateTimeFormat('en-CA', {
      timeZone: 'Africa/Cairo'
    }).format(today);
    if (allClaims && allClaims.length > 0) {
      const latestCairoDateStr = new Intl.DateTimeFormat('en-CA', {
        timeZone: 'Africa/Cairo'
      }).format(new Date(allClaims[0].created_at));
      // Just auto-fallback to the latest date that actually has data in the system for demonstration/testing
      targetCairoDate = latestCairoDateStr;
    }
    const baseClaims = (allClaims || []).filter((c)=>c.created_at && c.created_at.startsWith(targetCairoDate));
    // ── Enforce 2 Patients Limit ──
    const selectedPatients = new Set();
    const claims = [];
    for (const c of baseClaims){
      const pid = c.patient_id || 'unknown';
      if (selectedPatients.has(pid)) {
        claims.push(c);
      } else if (selectedPatients.size < 2) {
        selectedPatients.add(pid);
        claims.push(c);
      }
    }
    // Convert target date string back to Date object for the header display
    const reportDate = new Date(targetCairoDate);
    const summary = {
      count: 0,
      total_cost: 0
    };
    const chartMap = {};
    claims.forEach((claim)=>{
      summary.count += 1;
      const cost = claim.estimated_cost || 0;
      summary.total_cost += cost;
      const proc = claim.procedure_name || 'N/A';
      if (proc && cost) {
        chartMap[proc] = (chartMap[proc] || 0) + cost;
      }
    });
    const labels = Object.keys(chartMap);
    const values = Object.values(chartMap);
    // ── Logos ─────────────────────────────────────────────────────────────
    const LOGO_MTI = 'https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg';
    const LOGO_PROJ = 'https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg';
    const LOGO_FAC = 'https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg';
    // ── QuickChart Bar Chart ──────────────────────────────────────────────
    const chartCfg = {
      type: 'bar',
      data: {
        labels: labels.length > 0 ? labels : [
          'No Data'
        ],
        datasets: [
          {
            data: values.length > 0 ? values : [
              0
            ],
            backgroundColor: '#1e6091',
            borderRadius: 4,
            barThickness: Math.min(25, 400 / (labels.length || 1))
          }
        ]
      },
      options: {
        legend: {
          display: false
        },
        plugins: {
          datalabels: {
            display: false
          }
        },
        scales: {
          xAxes: [
            {
              gridLines: {
                display: false
              },
              ticks: {
                fontSize: 10,
                fontStyle: 'bold'
              }
            }
          ],
          yAxes: [
            {
              ticks: {
                beginAtZero: true
              },
              gridLines: {
                color: '#f1f5f9',
                drawBorder: false
              }
            }
          ]
        }
      }
    };
    const chartUrl = `https://quickchart.io/chart?c=${encodeURIComponent(JSON.stringify(chartCfg))}&w=500&h=150&bkg=white&f=png`;
    // ── Fetch all assets in parallel ──────────────────────────────────────
    const [rMti, rProj, rFac, rChart] = await Promise.allSettled([
      fetch(LOGO_MTI),
      fetch(LOGO_PROJ),
      fetch(LOGO_FAC),
      fetch(chartUrl)
    ]);
    // ── Init PDF ──────────────────────────────────────────────────────────
    const pdf = await PDFDocument.create();
    const bold = await pdf.embedFont(StandardFonts.HelveticaBold);
    const reg = await pdf.embedFont(StandardFonts.Helvetica);
    const ital = await pdf.embedFont(StandardFonts.HelveticaOblique);
    const C = {
      primary: rgb(0.118, 0.376, 0.569),
      stable: rgb(0.063, 0.725, 0.506),
      gray: rgb(0.44, 0.44, 0.44),
      lightGray: rgb(0.92, 0.93, 0.95),
      border: rgb(0.85, 0.90, 0.95),
      lightBg: rgb(0.95, 0.97, 0.99),
      zebra: rgb(0.97, 0.98, 0.99),
      green: rgb(0.11, 0.53, 0.37),
      greenBg: rgb(0.90, 0.98, 0.94),
      greenTxt: rgb(0.06, 0.45, 0.29),
      redBg: rgb(0.99, 0.92, 0.92),
      redTxt: rgb(0.60, 0.13, 0.13),
      amberBg: rgb(1.00, 0.97, 0.82),
      amberTxt: rgb(0.55, 0.36, 0.05),
      white: rgb(1, 1, 1),
      dark: rgb(0, 0, 0)
    };
    const M = 40;
    const PW = 595;
    const PH = 842;
    const CW = PW - M * 2;
    const tryJpeg = async (r)=>{
      try {
        if (r.status === 'fulfilled' && r.value.ok) return await pdf.embedJpg(await r.value.arrayBuffer());
      } catch  {}
      return null;
    };
    const tryPng = async (r)=>{
      try {
        if (r.status === 'fulfilled' && r.value.ok) return await pdf.embedPng(await r.value.arrayBuffer());
      } catch  {}
      return null;
    };
    const [imgMti, imgProj, imgFac] = await Promise.all([
      tryJpeg(rMti),
      tryJpeg(rProj),
      tryJpeg(rFac)
    ]);
    const imgChart = await tryPng(rChart);
    // ── Page management ───────────────────────────────────────────────────
    const pages = [];
    let pg;
    let y;
    const newPage = ()=>{
      pg = pdf.addPage([
        PW,
        PH
      ]);
      pages.push(pg);
      // Removed the blue bottom stripe and adjusted spacing for a cleaner look
      y = PH - 20;
    };
    const need = (pts)=>{
      if (y - pts < 40) newPage();
    };
    const section = (title, color = C.primary)=>{
      need(28);
      pg.drawLine({
        start: {
          x: M + 1.5,
          y: y - 10
        },
        end: {
          x: M + 1.5,
          y: y - 1
        },
        thickness: 3.5,
        color,
        lineCap: LineCapStyle.Round
      });
      pg.drawText(title, {
        x: M + 10,
        y: y - 10,
        size: 13,
        font: bold,
        color
      });
      y -= 28;
    };
    newPage();
    // ── Logos ─────────────────────────────────────────────────────────────
    const LH = 38;
    if (imgMti) {
      const d = imgMti.scaleToFit(55, LH);
      pg.drawImage(imgMti, {
        x: M,
        y: y - d.height,
        ...d
      });
    }
    if (imgProj) {
      const d = imgProj.scaleToFit(48, LH);
      pg.drawImage(imgProj, {
        x: (PW - d.width) / 2,
        y: y - d.height,
        ...d
      });
    }
    if (imgFac) {
      const d = imgFac.scaleToFit(55, LH);
      pg.drawImage(imgFac, {
        x: PW - M - d.width,
        y: y - d.height,
        ...d
      });
    }
    y -= LH + 22;
    // Title
    const titleTxt = 'Daily Insurance Authorization';
    pg.drawText(titleTxt, {
      x: (PW - bold.widthOfTextAtSize(titleTxt, 20)) / 2,
      y,
      size: 20,
      font: bold,
      color: C.primary
    });
    y -= 24; // Increased space like the other report
    const now = new Date();
    const timestampStr = now.toLocaleString('en-US', {
      year: 'numeric',
      month: 'numeric',
      day: 'numeric',
      hour: 'numeric',
      minute: 'numeric',
      second: 'numeric',
      hour12: true
    });
    const subTxt = `Report Generated: ${timestampStr}`;
    pg.drawText(subTxt, {
      x: (PW - reg.widthOfTextAtSize(subTxt, 11)) / 2,
      y,
      size: 11,
      font: reg,
      color: C.gray
    });
    y -= 12;
    pg.drawLine({
      start: {
        x: M,
        y
      },
      end: {
        x: PW - M,
        y
      },
      thickness: 1.5,
      color: rgb(0, 0, 0)
    });
    y -= 30;
    // ── Stats Row ─────────────────────────────────────────────────────────
    section('Request Summary');
    need(60);
    const boxStatRow = [
      {
        label: "Requests Count",
        value: String(summary.count),
        color: C.primary,
        size: 24
      },
      {
        label: "Total Estimated Revenue",
        value: `${summary.total_cost.toLocaleString()} EGP`,
        color: C.primary,
        size: 18
      }
    ];
    const bcH = 58;
    const bcW = (CW - 12) / 2;
    boxStatRow.forEach((s, i)=>{
      const bx = M + i * (bcW + 12);
      const by = y - bcH;
      pg.drawRectangle({
        x: bx,
        y: by,
        width: bcW,
        height: bcH,
        color: C.white,
        borderColor: C.lightGray,
        borderWidth: 0.8
      });
      const vw = bold.widthOfTextAtSize(s.value, s.size);
      pg.drawText(s.value, {
        x: bx + bcW / 2 - vw / 2,
        y: by + bcH - 28,
        size: s.size,
        font: bold,
        color: s.color
      });
      const lw = reg.widthOfTextAtSize(s.label, 9);
      pg.drawText(s.label, {
        x: bx + bcW / 2 - lw / 2,
        y: by + 9,
        size: 9,
        font: reg,
        color: C.gray
      });
    });
    y -= bcH + 30;
    // ── Chart ─────────────────────────────────────────────────────────────
    section('Cost Distribution by Procedure');
    need(170); // Adjusted height required
    const CH = 150; // Reduced from 180
    pg.drawRectangle({
      x: M,
      y: y - CH,
      width: CW,
      height: CH,
      color: C.white,
      borderColor: C.lightGray,
      borderWidth: 0.8
    });
    if (imgChart && labels.length > 0) {
      const d = imgChart.scaleToFit(CW - 12, CH - 8);
      pg.drawImage(imgChart, {
        x: M + 6,
        y: y - CH + (CH - d.height) / 2,
        ...d
      });
    } else {
      const msg = 'No data available for today';
      pg.drawText(msg, {
        x: M + CW / 2 - reg.widthOfTextAtSize(msg, 10) / 2,
        y: y - CH / 2 - 5,
        size: 10,
        font: reg,
        color: C.gray
      });
    }
    y -= CH + 30;
    // ── Table ─────────────────────────────────────────────────────────────
    section('Detailed Claim Registry');
    need(60);
    const tCols = [
      {
        w: CW * 0.16,
        title: 'Claim #'
      },
      {
        w: CW * 0.22,
        title: 'Patient Name'
      },
      {
        w: CW * 0.35,
        title: 'Procedure'
      },
      {
        w: CW * 0.16,
        title: 'Est. Cost'
      },
      {
        w: CW * 0.11,
        title: 'Date'
      }
    ];
    // Table Header (Matches photo design)
    const TH = 27;
    pg.drawRectangle({
      x: M,
      y: y - TH,
      width: CW,
      height: TH,
      color: C.lightBg
    });
    let tx = M;
    tCols.forEach((col, i)=>{
      pg.drawText(col.title, {
        x: tx + 8,
        y: y - TH + 9,
        size: 9.5,
        font: bold,
        color: C.primary
      });
      tx += col.w;
      if (i < tCols.length - 1) pg.drawLine({
        start: {
          x: tx,
          y
        },
        end: {
          x: tx,
          y: y - TH
        },
        thickness: 0.5,
        color: C.border
      });
    });
    pg.drawRectangle({
      x: M,
      y: y - TH,
      width: CW,
      height: TH,
      borderColor: C.border,
      borderWidth: 0.5
    });
    y -= TH;
    if (claims.length === 0) {
      need(30);
      pg.drawText('No claims found for today', {
        x: M + CW / 2 - 70,
        y: y - 20,
        size: 10,
        font: ital,
        color: C.gray
      });
      y -= 30;
    } else {
      claims.forEach((claim, i)=>{
        const RH = 28;
        need(RH + 5);
        tx = M;
        const claimIdStr = `#CLM-${String(claim.claim_id || '000').substring(0, 4).toUpperCase()}`;
        const pObj = claim.patients;
        const pName = pObj ? `${pObj.first_name || ''} ${pObj.last_name || ''}`.trim() : `Patient #${String(claim.patient_id).substring(0, 4)}`;
        const procStr = claim.procedure_name || 'N/A';
        const costStr = (claim.estimated_cost || 0).toLocaleString() + ' EGP';
        const timeStr = claim.created_at ? new Date(claim.created_at).toLocaleDateString('en-GB') : 'N/A';
        const s = (claim.approval_status || 'pending').toLowerCase();
        const badgeBg = s === 'approved' ? C.greenBg : s === 'rejected' ? C.redBg : C.amberBg;
        const badgeTxt = s === 'approved' ? C.greenTxt : s === 'rejected' ? C.redTxt : C.amberTxt;
        const badgeLbl = s.charAt(0).toUpperCase() + s.slice(1);
        // Zebra striping
        if (i % 2 === 1) {
          pg.drawRectangle({
            x: M,
            y: y - RH,
            width: CW,
            height: RH,
            color: C.zebra
          });
        }
        // Claim # Pill
        const cnTxtW = bold.widthOfTextAtSize(claimIdStr, 8);
        const cnW = cnTxtW + 14, cnH = 16, cnR = cnH / 2;
        const cnX = tx + 8, cnY = y - RH + 6;
        pg.drawCircle({
          x: cnX + cnR,
          y: cnY + cnR,
          size: cnR,
          color: C.lightGray
        });
        pg.drawCircle({
          x: cnX + cnW - cnR,
          y: cnY + cnR,
          size: cnR,
          color: C.lightGray
        });
        pg.drawRectangle({
          x: cnX + cnR,
          y: cnY,
          width: cnW - cnH,
          height: cnH,
          color: C.lightGray
        });
        pg.drawText(claimIdStr, {
          x: cnX + 7,
          y: y - RH + 10,
          size: 8,
          font: bold,
          color: C.primary
        });
        tx += tCols[0].w;
        // Patient Name
        pg.drawText(pName.substring(0, 18), {
          x: tx + 8,
          y: y - RH + 10,
          size: 9,
          font: bold,
          color: C.dark
        });
        tx += tCols[1].w;
        // Procedure
        pg.drawText(procStr.substring(0, 26), {
          x: tx + 8,
          y: y - RH + 10,
          size: 9,
          font: reg,
          color: C.gray
        });
        tx += tCols[2].w;
        // Cost (Green Bold)
        pg.drawText(costStr, {
          x: tx + 8,
          y: y - RH + 10,
          size: 9,
          font: bold,
          color: C.greenTxt
        });
        tx += tCols[3].w;
        // Date
        pg.drawText(timeStr, {
          x: tx + 8,
          y: y - RH + 10,
          size: 9,
          font: reg,
          color: C.gray
        });
        // Row border and dividers
        pg.drawLine({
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
        pg.drawLine({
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
        pg.drawLine({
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
        tCols.forEach((col, j)=>{
          dx += col.w;
          if (j < tCols.length - 1) pg.drawLine({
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
      y -= 25; // Balanced spacing, not glued
    }
    // ── Comments + Signature ─────────────────────────────────────────────
    need(105); // Increased from 85 to ensure 40px margin above footer
    pg.drawText('Comments:', {
      x: M,
      y,
      size: 12,
      font: bold,
      color: C.primary
    });
    y -= 14;
    const commH = 50;
    pg.drawRectangle({
      x: M,
      y: y - commH,
      width: CW,
      height: commH,
      color: C.white,
      borderColor: C.lightGray,
      borderWidth: 1
    });
    const commentTxt = customComment || "No additional comments for this coverage period.";
    pg.drawText(commentTxt.slice(0, 85), {
      x: M + 12,
      y: y - 22,
      size: 10,
      font: ital,
      color: C.gray
    });
    y -= commH + 15; // Reduced spacing after comment box
    pg.drawLine({
      start: {
        x: M,
        y
      },
      end: {
        x: PW - M,
        y
      },
      thickness: 0.5,
      color: C.lightGray
    });
    y -= 20; // Reduced spacing before signature
    // Signature
    pg.drawText("Signature:", {
      x: M,
      y,
      size: 12,
      font: bold,
      color: C.primary
    });
    pg.drawText("........................................................", {
      x: M + 74,
      y: y,
      size: 12,
      font: bold,
      color: C.primary
    });
    // ── Footer (Sync with Monthly Report style) ──────────────────────────
    const total = pages.length;
    pages.forEach((p, i)=>{
      const fy = 25; // Footer Y position
      p.drawLine({
        start: {
          x: M,
          y: fy + 14
        },
        end: {
          x: PW - M,
          y: fy + 14
        },
        thickness: 0.5,
        color: C.lightGray
      });
      p.drawText("MediCloud System - Confidential Report", {
        x: M,
        y: fy,
        size: 8.5,
        font: reg,
        color: C.gray
      });
      const pt = `Page ${i + 1} of ${total}`;
      p.drawText(pt, {
        x: PW - M - reg.widthOfTextAtSize(pt, 8.5),
        y: fy,
        size: 8.5,
        font: reg,
        color: C.gray
      });
    });
    // ── Save & return ─────────────────────────────────────────────────────
    const pdfBytes = await pdf.save();
    // We optionally save to storage (ignoring await to be fast)
    const fname = `medical-actions-authorization-log-daily/${Date.now()}.pdf`;
    supabase.storage.from('system-reports').upload(fname, pdfBytes, {
      contentType: 'application/pdf',
      upsert: true
    }).catch(console.error);
    return new Response(pdfBytes, {
      headers: {
        ...CORS,
        'Content-Type': 'application/pdf',
        'Content-Disposition': `inline; filename="Daily_Insurance_Auth_Log_${Date.now()}.pdf"`
      }
    });
  } catch (err) {
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500,
      headers: {
        ...CORS,
        'Content-Type': 'application/json'
      }
    });
  }
});
