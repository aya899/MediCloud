// @ts-nocheck
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { PDFDocument, rgb, StandardFonts, LineCapStyle } from "https://esm.sh/pdf-lib@1.17.1";
const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
Deno.serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: CORS
  });
  try {
    const url = new URL(req.url);
    const patientId = url.searchParams.get('patient_id');
    if (!patientId) throw new Error('patient_id is required');
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const { data: reportData, error: dbError } = await supabase.rpc('get_medicloud_report_data', {
      p_patient_id: patientId
    });
    if (dbError) throw new Error('DB Error: ' + dbError.message);
    const patient = reportData?.patient || {};
    const doctor = reportData?.doctor || {};
    const readings = reportData?.readings || [];
    const clean_id = patientId.substring(0, 8).toUpperCase();
    const doctorName = doctor.first_name ? `${doctor.first_name} ${doctor.last_name || ''}`.trim() : 'N/A';
    const pName = `${patient.first_name || ''} ${patient.last_name || ''}`.trim() || 'Unknown';
    const twoWeeksAgo = new Date();
    twoWeeksAgo.setDate(twoWeeksAgo.getDate() - 14);
    const recentReadings = readings.filter((r)=>new Date(r.created_at) >= twoWeeksAgo);
    const alertReadings = recentReadings.filter((r)=>r.heart_rate > 100);
    const averageHR = recentReadings.length > 0 ? Math.round(recentReadings.reduce((a, c)=>a + c.heart_rate, 0) / recentReadings.length) : 0;
    const peakHR = recentReadings.length > 0 ? Math.max(...recentReadings.map((r)=>r.heart_rate)) : 0;
    const condition = alertReadings.length > 0 ? 'Critical' : 'Stable';
    // ── Logos ─────────────────────────────────────────────────────────────
    const LOGO_MTI = 'https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg';
    const LOGO_PROJ = 'https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg';
    const LOGO_FAC = 'https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg';
    // ── QuickChart line chart ─────────────────────────────────────────────
    const chartReadings = [
      ...recentReadings
    ].slice(0, 14).sort((a, b)=>new Date(a.created_at).getTime() - new Date(b.created_at).getTime());
    const hrData = chartReadings.map((r)=>r.heart_rate);
    const hrLabels = chartReadings.map((r)=>new Date(r.created_at).toLocaleDateString('en-US', {
        month: 'short',
        day: 'numeric'
      }));
    const chartCfg = {
      type: 'line',
      data: {
        labels: hrLabels.length > 0 ? hrLabels : [
          'No Data'
        ],
        datasets: [
          {
            label: 'Heart Rate (BPM)',
            data: hrData.length > 0 ? hrData : [
              0
            ],
            borderColor: '#1e6091',
            backgroundColor: 'rgba(30,96,145,0.08)',
            borderWidth: 2.5,
            pointRadius: 5,
            pointBackgroundColor: hrData.map((v)=>v > 100 ? '#dc2626' : '#1e6091'),
            tension: 0.4,
            fill: true
          },
          {
            label: 'Risk Threshold (100 BPM)',
            data: new Array(Math.max(hrData.length, 1)).fill(100),
            borderColor: '#dc2626',
            borderDash: [
              5,
              5
            ],
            borderWidth: 1.5,
            pointRadius: 0,
            fill: false
          }
        ]
      },
      options: {
        plugins: {
          legend: {
            display: true,
            position: 'top',
            labels: {
              font: {
                size: 10
              },
              boxWidth: 10
            }
          },
          datalabels: {
            display: false
          }
        },
        scales: {
          x: {
            ticks: {
              font: {
                size: 9
              }
            },
            grid: {
              display: false
            }
          },
          y: {
            suggestedMin: 50,
            suggestedMax: 140,
            ticks: {
              font: {
                size: 9
              }
            },
            grid: {
              color: '#f1f5f9'
            }
          }
        }
      }
    };
    const chartUrl = `https://quickchart.io/chart?c=${encodeURIComponent(JSON.stringify(chartCfg))}&w=500&h=160&bkg=white&f=png`;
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
    const C = {
      primary: rgb(0.118, 0.376, 0.569),
      critical: rgb(0.863, 0.149, 0.149),
      stable: rgb(0.063, 0.725, 0.506),
      greenTxt: rgb(0.10, 0.55, 0.35),
      gray: rgb(0.40, 0.45, 0.49),
      lightGray: rgb(0.90, 0.92, 0.94),
      lightBg: rgb(0.96, 0.97, 0.98),
      border: rgb(0.85, 0.88, 0.91),
      white: rgb(1, 1, 1),
      zebra: rgb(0.98, 0.99, 1),
      veryLight: rgb(0.972, 0.976, 0.984),
      dark: rgb(0.15, 0.15, 0.20),
      badgeRed: rgb(1, 0.88, 0.88),
      badgeGrn: rgb(0.88, 1, 0.90)
    };
    const M = 30;
    const PW = 595;
    const PH = 842;
    const CW = PW - M * 2;
    const RH = 17;
    const SAFE_BOTTOM = 42;
    // Embed images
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
    // ── Page management (single y variable) ──────────────────────────────
    const pages = [];
    let pg;
    let y;
    const newPage = ()=>{
      pg = pdf.addPage([
        PW,
        PH
      ]);
      pages.push(pg);
      y = PH - 20;
    };
    // Ensure there's enough vertical space; if not, start a new page
    const need = (pts)=>{
      if (y - pts < SAFE_BOTTOM) newPage();
    };
    // Section header helper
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
    const drawPill = (txt, x, yRaw, fontObj, size, color, bgColor, fixedWidth = 0)=>{
      const txtW = fontObj.widthOfTextAtSize(txt, size);
      const pH = 18, pR = pH / 2;
      const pW = fixedWidth > 0 ? fixedWidth : txtW + 14;
      pg.drawCircle({
        x: x + pR,
        y: yRaw + pR,
        size: pR,
        color: bgColor
      });
      pg.drawCircle({
        x: x + pW - pR,
        y: yRaw + pR,
        size: pR,
        color: bgColor
      });
      pg.drawRectangle({
        x: x + pR,
        y: yRaw,
        width: pW - pH,
        height: pH,
        color: bgColor
      });
      const xOffset = fixedWidth > 0 ? (fixedWidth - txtW) / 2 : 7;
      pg.drawText(txt, {
        x: x + xOffset,
        y: yRaw + 5,
        size,
        font: fontObj,
        color
      });
      return pW;
    };
    // ── PAGE 1 ────────────────────────────────────────────────────────────
    newPage();
    // Logos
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
        x: PW / 2 - d.width / 2,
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
    const titleTxt = 'Remote Patient Monitoring';
    pg.drawText(titleTxt, {
      x: (PW - bold.widthOfTextAtSize(titleTxt, 20)) / 2,
      y,
      size: 20,
      font: bold,
      color: C.primary
    });
    y -= 20; // Increased space between title and subtitle
    // Subtitle (Generated Time)
    const genDateStr = new Date().toLocaleString('en-US', {
      month: 'numeric',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit',
      second: '2-digit',
      hour12: true
    });
    const subTxt = `Report Generated: ${genDateStr}`;
    pg.drawText(subTxt, {
      x: (PW - reg.widthOfTextAtSize(subTxt, 11)) / 2,
      y,
      size: 11,
      font: reg,
      color: C.gray
    });
    y -= 12; // Space before line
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
    }); // Dark black line
    y -= 18;
    // Patient Info Card
    need(44);
    const infoH = 38;
    pg.drawRectangle({
      x: M,
      y: y - infoH,
      width: CW,
      height: infoH,
      color: C.veryLight,
      borderColor: C.lightGray,
      borderWidth: 0.8
    });
    const col = CW / 3;
    [
      {
        label: 'Patient Name',
        val: pName,
        lx: M + 8
      },
      {
        label: 'Patient ID',
        val: `#${clean_id}`,
        lx: M + col + 8
      },
      {
        label: 'Responsible Doctor',
        val: doctorName,
        lx: M + col * 2 + 8
      }
    ].forEach(({ label, val, lx })=>{
      pg.drawText(label, {
        x: lx,
        y: y - 11,
        size: 9,
        font: bold,
        color: C.gray
      });
      pg.drawText(val, {
        x: lx,
        y: y - 25,
        size: 11,
        font: bold,
        color: C.dark
      });
    });
    y -= infoH + 16;
    // Vitals Stats
    section('Vitals Statistics (Last 14 Days)');
    need(50);
    const GAP = 10;
    const SW = (CW - GAP * 2) / 3;
    const SH = 52;
    [
      {
        label: 'Average HR',
        value: `${averageHR} BPM`,
        color: C.primary
      },
      {
        label: 'Peak HR',
        value: `${peakHR} BPM`,
        color: C.critical
      },
      {
        label: 'Condition',
        value: condition,
        color: condition === 'Critical' ? C.critical : C.stable
      }
    ].forEach((s, i)=>{
      const sx = M + i * (SW + GAP);
      pg.drawRectangle({
        x: sx,
        y: y - SH,
        width: SW,
        height: SH,
        color: C.white,
        borderColor: C.lightGray,
        borderWidth: 0.8
      });
      pg.drawRectangle({
        x: sx,
        y: y - SH,
        width: SW,
        height: 3,
        color: s.color
      });
      pg.drawText(s.value, {
        x: sx + SW / 2 - bold.widthOfTextAtSize(s.value, 14) / 2,
        y: y - 20,
        size: 14,
        font: bold,
        color: s.color
      });
      pg.drawText(s.label, {
        x: sx + SW / 2 - reg.widthOfTextAtSize(s.label, 9) / 2,
        y: y - 34,
        size: 9,
        font: bold,
        color: C.gray
      });
    });
    y -= SH + 16;
    // Heart Rate Chart
    section('Heart Rate Performance');
    need(125);
    const CH = 120;
    pg.drawRectangle({
      x: M,
      y: y - CH,
      width: CW,
      height: CH,
      color: C.white,
      borderColor: C.lightGray,
      borderWidth: 0.8
    });
    if (imgChart) {
      const d = imgChart.scaleToFit(CW - 12, CH - 8);
      pg.drawImage(imgChart, {
        x: M + 6,
        y: y - CH + (CH - d.height) / 2,
        ...d
      });
    } else {
      pg.drawText('No readings available', {
        x: M + 10,
        y: y - CH / 2,
        size: 10,
        font: reg,
        color: C.gray
      });
    }
    y -= CH + 16;
    // Alerts
    section('Important Alerts', C.critical);
    need(RH * 3);
    const aCols = [
      {
        w: CW * 0.42
      },
      {
        w: CW * 0.28
      },
      {
        w: CW * 0.30
      }
    ];
    const aLabels = [
      'Date & Time',
      'Reading',
      'Severity'
    ];
    const AH = 27;
    const drawAlertsHeader = ()=>{
      pg.drawRectangle({
        x: M,
        y: y - AH,
        width: CW,
        height: AH,
        color: rgb(1, 0.93, 0.93)
      });
      let hx = M;
      aLabels.forEach((l, i)=>{
        pg.drawText(l, {
          x: hx + 8,
          y: y - AH + 9,
          size: 9.5,
          font: bold,
          color: C.critical
        });
        hx += aCols[i].w;
        if (i < aLabels.length - 1) pg.drawLine({
          start: {
            x: hx,
            y
          },
          end: {
            x: hx,
            y: y - AH
          },
          thickness: 0.5,
          color: C.border
        });
      });
      pg.drawRectangle({
        x: M,
        y: y - AH,
        width: CW,
        height: AH,
        borderColor: C.border,
        borderWidth: 0.5
      });
      y -= AH;
    };
    drawAlertsHeader();
    const alertRows = alertReadings.slice(0, 5);
    const TRH = 26; // Taller row to fit pills comfortably
    if (alertRows.length === 0) {
      need(TRH);
      pg.drawRectangle({
        x: M,
        y: y - TRH,
        width: CW,
        height: TRH,
        color: rgb(1, 0.98, 0.98)
      });
      pg.drawText('No critical alerts detected', {
        x: M + 8,
        y: y - TRH + 8,
        size: 9.5,
        font: reg,
        color: C.critical
      });
      pg.drawRectangle({
        x: M,
        y: y - TRH,
        width: CW,
        height: TRH,
        borderColor: C.border,
        borderWidth: 0.5
      });
      y -= TRH;
    } else {
      alertRows.forEach((r, ri)=>{
        if (y - (TRH + 2) < SAFE_BOTTOM) {
          newPage();
          drawAlertsHeader();
        }
        const rowBg = ri % 2 === 0 ? rgb(1, 0.98, 0.98) : C.white;
        pg.drawRectangle({
          x: M,
          y: y - TRH,
          width: CW,
          height: TRH,
          color: rowBg
        });
        let rtx = M;
        const ds = new Date(r.created_at).toLocaleString('en-US', {
          month: 'short',
          day: 'numeric',
          hour: '2-digit',
          minute: '2-digit'
        });
        drawPill(ds, rtx + 6, y - TRH + 4, reg, 8.5, C.primary, C.lightBg);
        rtx += aCols[0].w;
        pg.drawText(`${r.heart_rate} BPM`, {
          x: rtx + 8,
          y: y - TRH + 8,
          size: 9.5,
          font: bold,
          color: C.critical
        });
        rtx += aCols[1].w;
        drawPill('HIGH RISK', rtx + 8, y - TRH + 4, bold, 7.5, C.white, C.critical, 60);
        pg.drawLine({
          start: {
            x: M,
            y: y - TRH
          },
          end: {
            x: M + CW,
            y: y - TRH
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
            y: y - TRH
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
            y: y - TRH
          },
          thickness: 0.5,
          color: C.border
        });
        let dx = M;
        aCols.forEach((col, j)=>{
          dx += col.w;
          if (j < aCols.length - 1) pg.drawLine({
            start: {
              x: dx,
              y
            },
            end: {
              x: dx,
              y: y - TRH
            },
            thickness: 0.5,
            color: C.border
          });
        });
        y -= TRH;
      });
    }
    y -= 25;
    // Detailed Readings History
    section('Detailed Readings History');
    need(60);
    const dCols = [
      {
        w: CW * 0.42
      },
      {
        w: CW * 0.28
      },
      {
        w: CW * 0.30
      }
    ];
    const dLabels = [
      'Date & Time',
      'Heart Rate',
      'Status'
    ];
    const TH = 27;
    const drawHistoryHeader = ()=>{
      pg.drawRectangle({
        x: M,
        y: y - TH,
        width: CW,
        height: TH,
        color: C.lightBg
      });
      let hx = M;
      dLabels.forEach((l, i)=>{
        pg.drawText(l, {
          x: hx + 8,
          y: y - TH + 9,
          size: 9.5,
          font: bold,
          color: C.primary
        });
        hx += dCols[i].w;
        if (i < dLabels.length - 1) pg.drawLine({
          start: {
            x: hx,
            y
          },
          end: {
            x: hx,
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
    };
    drawHistoryHeader();
    const displayReadings = recentReadings.slice(0, 30);
    const DRH = 26; // Taller row for pills
    if (displayReadings.length === 0) {
      need(DRH);
      pg.drawText('No data available', {
        x: M + 10,
        y: y - 16,
        size: 10,
        font: reg,
        color: C.gray
      });
      y -= DRH;
    } else {
      displayReadings.forEach((r, ri)=>{
        if (y - (DRH + 2) < SAFE_BOTTOM) {
          newPage();
          drawHistoryHeader();
        }
        const rowBg = ri % 2 === 0 ? C.zebra : C.white;
        pg.drawRectangle({
          x: M,
          y: y - DRH,
          width: CW,
          height: DRH,
          color: rowBg
        });
        let rtx = M;
        const isHigh = r.heart_rate > 100;
        const ds = new Date(r.created_at).toLocaleString('en-US', {
          month: 'short',
          day: 'numeric',
          hour: '2-digit',
          minute: '2-digit'
        });
        drawPill(ds, rtx + 6, y - DRH + 4, reg, 8.5, C.primary, C.lightBg);
        rtx += dCols[0].w;
        pg.drawText(`${r.heart_rate} BPM`, {
          x: rtx + 8,
          y: y - DRH + 8,
          size: 9.5,
          font: bold,
          color: isHigh ? C.critical : C.dark
        });
        rtx += dCols[1].w;
        const sL = isHigh ? 'HIGH' : 'NORMAL';
        drawPill(sL, rtx + 8, y - DRH + 4, bold, 8, isHigh ? C.critical : C.stable, isHigh ? C.badgeRed : C.badgeGrn, 60);
        pg.drawLine({
          start: {
            x: M,
            y: y - DRH
          },
          end: {
            x: M + CW,
            y: y - DRH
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
            y: y - DRH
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
            y: y - DRH
          },
          thickness: 0.5,
          color: C.border
        });
        let dx = M;
        dCols.forEach((col, j)=>{
          dx += col.w;
          if (j < dCols.length - 1) pg.drawLine({
            start: {
              x: dx,
              y
            },
            end: {
              x: dx,
              y: y - DRH
            },
            thickness: 0.5,
            color: C.border
          });
        });
        y -= DRH;
      });
    }
    y -= 25;
    // Comments
    need(85);
    pg.drawText('Comments:', {
      x: M,
      y,
      size: 12,
      font: bold,
      color: C.primary
    });
    y -= 14;
    const commentH = 40;
    pg.drawRectangle({
      x: M,
      y: y - commentH,
      width: CW,
      height: commentH,
      color: C.white,
      borderColor: C.lightGray,
      borderWidth: 1
    });
    const cTxt = recentReadings.length > 0 && recentReadings[0].data_quality_notes ? recentReadings[0].data_quality_notes : 'No additional comments for this observation period.';
    pg.drawText(cTxt.slice(0, 100), {
      x: M + 12,
      y: y - 18,
      size: 10,
      font: reg,
      color: C.gray
    });
    y -= commentH + 15;
    // Signature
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
    y -= 15;
    pg.drawText("Doctor's Signature:", {
      x: M,
      y,
      size: 11.5,
      font: bold,
      color: C.primary
    });
    pg.drawText(`Dr. ${doctorName}`, {
      x: M + 110,
      y,
      size: 11.5,
      font: reg,
      color: C.dark
    });
    // ── Footer (Sync with Premium style) ─────────────────────────────────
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
    const fname = `remote-patient-monitoring/${patientId}/report_${Date.now()}.pdf`;
    const { data: uploadData, error: uploadErr } = await supabase.storage.from('system-reports').upload(fname, pdfBytes, {
      contentType: 'application/pdf',
      upsert: true
    });
    if (uploadErr) {
      console.error('Storage upload error:', uploadErr.message);
    } else {
      console.log('Upload success:', fname);
      const { data: publicUrlData } = supabase.storage.from('system-reports').getPublicUrl(fname);
      if (publicUrlData?.publicUrl) {
        const { error: dbError } = await supabase.from('system_reports').upsert({
          file_url: publicUrlData.publicUrl,
          report_type: 'remote_patient_monitoring',
          patient_id: patientId,
          hospital_id: null
        });
        if (dbError) console.error('system_reports insert error:', dbError.message);
        else console.log('Inserted into system_reports successfully.');
      }
    }
    return new Response(pdfBytes, {
      headers: {
        ...CORS,
        'Content-Type': 'application/pdf',
        'Content-Disposition': `inline; filename="Remote_Monitoring_${clean_id}.pdf"`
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
