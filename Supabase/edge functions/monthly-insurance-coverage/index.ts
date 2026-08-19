// @ts-nocheck
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";
import { PDFDocument, rgb, StandardFonts, LineCapStyle } from "https://esm.sh/pdf-lib@1.17.1";
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
const f = (n)=>parseFloat(n.toFixed(3));
Deno.serve(async (req)=>{
  if (req.method === 'OPTIONS') return new Response('ok', {
    headers: corsHeaders
  });
  try {
    const supabase = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '');
    const now = new Date();
    const monthStart = new Date(now.getFullYear(), now.getMonth(), 1).toISOString();
    const monthEnd = new Date(now.getFullYear(), now.getMonth() + 1, 0, 23, 59, 59).toISOString();
    const monthName = now.toLocaleString('en-US', {
      month: 'long',
      year: 'numeric'
    });
    const timestampStr = now.toLocaleString('en-US', {
      month: 'numeric',
      day: 'numeric',
      year: 'numeric',
      hour: 'numeric',
      minute: '2-digit',
      second: '2-digit',
      hour12: true
    });
    const { data: claims, error } = await supabase.from('insurance_claims').select(`claim_id, claim_number, procedure_name, estimated_cost, approval_status, submission_date, created_at, patient_id, patients (first_name, last_name)`).gte('created_at', monthStart).lte('created_at', monthEnd).order('created_at', {
      ascending: false
    });
    if (error) throw error;
    const allClaims = claims || [];
    const totalClaims = allClaims.length;
    const approvedCount = allClaims.filter((c)=>(c.approval_status || '').toLowerCase() === 'approved').length;
    const pendingCount = allClaims.filter((c)=>(c.approval_status || '').toLowerCase() === 'pending').length;
    const rejectedCount = allClaims.filter((c)=>(c.approval_status || '').toLowerCase() === 'rejected').length;
    const totalCost = allClaims.reduce((s, c)=>s + (c.estimated_cost || 0), 0);
    // ── Colors ──────────────────────────────────────────────────────────────
    const C = {
      blue: rgb(0.118, 0.376, 0.569),
      gray: rgb(0.392, 0.455, 0.545),
      dark: rgb(0.059, 0.090, 0.137),
      white: rgb(1, 1, 1),
      border: rgb(0.886, 0.910, 0.941),
      lightBg: rgb(0.937, 0.961, 0.984),
      rowAlt: rgb(0.973, 0.980, 0.988),
      green: rgb(0.086, 0.639, 0.204),
      greenBg: rgb(0.863, 0.988, 0.910),
      greenTxt: rgb(0.086, 0.396, 0.204),
      red: rgb(0.863, 0.196, 0.196),
      redBg: rgb(0.996, 0.886, 0.886),
      redTxt: rgb(0.600, 0.106, 0.106),
      amber: rgb(0.792, 0.541, 0.016),
      amberBg: rgb(0.996, 0.950, 0.714),
      amberTxt: rgb(0.533, 0.302, 0.008)
    };
    // ── PDF Setup ────────────────────────────────────────────────────────────
    const pdfDoc = await PDFDocument.create();
    const boldFont = await pdfDoc.embedFont(StandardFonts.HelveticaBold);
    const regFont = await pdfDoc.embedFont(StandardFonts.Helvetica);
    const italFont = await pdfDoc.embedFont(StandardFonts.HelveticaOblique);
    const PW = 595, PH = 842;
    const ML = 40, MR = 40, MB = 50;
    const CW = PW - ML - MR; // 515
    const pages = [];
    let page = pdfDoc.addPage([
      PW,
      PH
    ]);
    pages.push(page);
    // ── Image helper ─────────────────────────────────────────────────────────
    const embedImg = async (url)=>{
      try {
        const res = await fetch(url);
        if (!res.ok) return null;
        const buf = await res.arrayBuffer();
        try {
          return await pdfDoc.embedJpg(buf);
        } catch  {
          try {
            return await pdfDoc.embedPng(buf);
          } catch  {
            return null;
          }
        }
      } catch  {
        return null;
      }
    };
    const [mtiImg, projImg, facImg] = await Promise.all([
      embedImg("https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/uni.jpeg"),
      embedImg("https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/project.jpeg"),
      embedImg("https://bbqgvoxvrojhcykbrvcn.supabase.co/storage/v1/object/public/assets/faculty.jpeg")
    ]);
    // ── Draw page header ─────────────────────────────────────────────────────
    const drawPageHeader = (pg, isFirst)=>{
      let hy = PH - 30;
      if (isFirst) {
        const logoH = 45;
        if (mtiImg) {
          const d = mtiImg.scaleToFit(70, logoH);
          pg.drawImage(mtiImg, {
            x: ML,
            y: hy - d.height,
            ...d
          });
        }
        if (projImg) {
          const d = projImg.scaleToFit(60, logoH);
          pg.drawImage(projImg, {
            x: PW / 2 - d.width / 2,
            y: hy - d.height,
            ...d
          });
        }
        if (facImg) {
          const d = facImg.scaleToFit(70, logoH);
          pg.drawImage(facImg, {
            x: PW - MR - d.width,
            y: hy - d.height,
            ...d
          });
        }
        hy -= logoH + 40; // Increased space between logos and title
        const title = "Monthly Insurance Coverage Confirmation";
        pg.drawText(title, {
          x: PW / 2 - boldFont.widthOfTextAtSize(title, 18) / 2,
          y: hy,
          size: 18,
          font: boldFont,
          color: C.blue
        });
        hy -= 30; // Increased space between title and generated time
        const sub = `Report Generated: ${timestampStr}`;
        pg.drawText(sub, {
          x: PW / 2 - regFont.widthOfTextAtSize(sub, 11) / 2,
          y: hy,
          size: 11,
          font: regFont,
          color: C.gray
        });
        hy -= 14;
        pg.drawLine({
          start: {
            x: ML,
            y: hy
          },
          end: {
            x: PW - MR,
            y: hy
          },
          thickness: 1.5,
          color: rgb(0, 0, 0)
        });
        hy -= 20;
      } else {
        hy -= 20;
      }
      return hy;
    };
    // ── Draw footer ──────────────────────────────────────────────────────────
    const drawFooter = (pg, pageNum, totalPages)=>{
      const fy = MB - 20;
      pg.drawLine({
        start: {
          x: ML,
          y: fy + 14
        },
        end: {
          x: PW - MR,
          y: fy + 14
        },
        thickness: 0.5,
        color: C.border
      });
      pg.drawText("MediCloud System - Confidential Report", {
        x: ML,
        y: fy,
        size: 9,
        font: regFont,
        color: C.gray
      });
      const pt = `Page ${pageNum} of ${totalPages}`;
      pg.drawText(pt, {
        x: PW - MR - regFont.widthOfTextAtSize(pt, 9),
        y: fy,
        size: 9,
        font: regFont,
        color: C.gray
      });
    };
    // ── Section heading with blue left bar ───────────────────────────────────
    const drawSectionTitle = (pg, text, ty)=>{
      pg.drawLine({
        start: {
          x: ML + 1.5,
          y: ty
        },
        end: {
          x: ML + 1.5,
          y: ty + 9
        },
        thickness: 3,
        color: C.blue,
        lineCap: LineCapStyle.Round
      });
      pg.drawText(text, {
        x: ML + 8,
        y: ty,
        size: 13,
        font: boldFont,
        color: C.blue
      });
      return ty - 28;
    };
    // ── Doughnut chart (SVG arc paths) ───────────────────────────────────────
    // pdf-lib drawSvgPath: x,y = top-left of bounding box in PDF coords (Y axis up)
    // SVG coords inside path: Y axis DOWN from that top-left corner
    const drawDonutSegment = (pg, cx, cy, outerR, innerR, startDeg, endDeg, color)=>{
      const diff = endDeg - startDeg;
      if (diff <= 0.1) return;
      // Full circle special case
      if (diff >= 359.9) {
        pg.drawCircle({
          x: cx,
          y: cy,
          size: outerR,
          color
        });
        return;
      }
      const sRad = startDeg * Math.PI / 180;
      const eRad = endDeg * Math.PI / 180;
      const sc = outerR; // SVG centre x
      const sr = outerR; // SVG centre y
      // Outer arc points (clockwise from 12-o'clock in SVG coords)
      const ox1 = f(sc + outerR * Math.sin(sRad));
      const oy1 = f(sr - outerR * Math.cos(sRad));
      const ox2 = f(sc + outerR * Math.sin(eRad));
      const oy2 = f(sr - outerR * Math.cos(eRad));
      // Inner arc points
      const ix1 = f(sc + innerR * Math.sin(sRad));
      const iy1 = f(sr - innerR * Math.cos(sRad));
      const ix2 = f(sc + innerR * Math.sin(eRad));
      const iy2 = f(sr - innerR * Math.cos(eRad));
      const lg = diff > 180 ? 1 : 0;
      // Outer arc clockwise (sweep=1), inner arc counterclockwise (sweep=0)
      const path = `M ${ox1} ${oy1} A ${outerR} ${outerR} 0 ${lg} 1 ${ox2} ${oy2} L ${ix2} ${iy2} A ${innerR} ${innerR} 0 ${lg} 0 ${ix1} ${iy1} Z`;
      pg.drawSvgPath(path, {
        x: cx - outerR,
        y: cy + outerR,
        color
      });
    };
    const drawDonut = (pg, cx, cy, outerR, innerR, segments)=>{
      const total = segments.reduce((s, sg)=>s + sg.value, 0);
      if (total === 0) {
        pg.drawCircle({
          x: cx,
          y: cy,
          size: outerR,
          color: C.border
        });
        pg.drawCircle({
          x: cx,
          y: cy,
          size: innerR,
          color: C.white
        });
        return;
      }
      let angle = 0;
      for (const seg of segments){
        if (seg.value === 0) continue;
        const slice = seg.value / total * 360;
        drawDonutSegment(pg, cx, cy, outerR, innerR, angle, angle + slice, seg.color);
        angle += slice;
      }
      // Draw separator lines if there are multiple parts
      const activeSegments = segments.filter((s)=>s.value > 0);
      if (activeSegments.length > 1) {
        let sepAngle = 0;
        for (const seg of segments){
          if (seg.value === 0) continue;
          sepAngle += seg.value / total * 360;
          const aRad = sepAngle * Math.PI / 180;
          const lx1 = cx + (innerR - 1) * Math.sin(aRad);
          const ly1 = cy + (innerR - 1) * Math.cos(aRad);
          const lx2 = cx + (outerR + 1) * Math.sin(aRad);
          const ly2 = cy + (outerR + 1) * Math.cos(aRad);
          pg.drawLine({
            start: {
              x: lx1,
              y: ly1
            },
            end: {
              x: lx2,
              y: ly2
            },
            thickness: 2,
            color: C.white
          });
        }
      }
      // White cutout for doughnut hole
      pg.drawCircle({
        x: cx,
        y: cy,
        size: innerR,
        color: C.white
      });
    };
    // ── Table helpers ────────────────────────────────────────────────────────
    const COLS = [
      80,
      95,
      145,
      68,
      62,
      65
    ]; // total = 515 = CW
    const HDRS = [
      "Claim #",
      "Patient Name",
      "Procedure",
      "Est. Cost",
      "Date",
      "Status"
    ];
    const ROW_H = 27;
    const drawTableHeader = (pg, sy)=>{
      pg.drawRectangle({
        x: ML,
        y: sy - ROW_H,
        width: CW,
        height: ROW_H,
        color: C.lightBg
      });
      let cx2 = ML;
      HDRS.forEach((h, i)=>{
        pg.drawText(h, {
          x: cx2 + 6,
          y: sy - ROW_H + 9,
          size: 10,
          font: boldFont,
          color: C.blue
        });
        cx2 += COLS[i];
      });
      // Border around header row
      pg.drawRectangle({
        x: ML,
        y: sy - ROW_H,
        width: CW,
        height: ROW_H,
        borderColor: C.border,
        borderWidth: 0.75
      });
      // Column dividers
      let dx = ML;
      COLS.forEach((w, i)=>{
        dx += w;
        if (i < COLS.length - 1) pg.drawLine({
          start: {
            x: dx,
            y: sy
          },
          end: {
            x: dx,
            y: sy - ROW_H
          },
          thickness: 0.5,
          color: C.border
        });
      });
      return sy - ROW_H;
    };
    const ensureSpace = (neededH)=>{
      if (y - neededH < MB + 10) {
        const np = pdfDoc.addPage([
          PW,
          PH
        ]);
        pages.push(np);
        page = np;
        y = drawPageHeader(np, false);
        return true; // new page created
      }
      return false;
    };
    // ════════════════════════════════════════════════════════════════════════
    // PAGE 1 START
    // ════════════════════════════════════════════════════════════════════════
    let y = drawPageHeader(page, true);
    y -= 15; // Extra space below header
    // ── Coverage Summary (5 stat boxes) ─────────────────────────────────────
    y = drawSectionTitle(page, "Coverage Summary", y);
    const SW = (CW - 4 * 4) / 5; // box width with 4px gaps
    const SH = 58;
    const statItems = [
      {
        label: "Total Claims",
        value: String(totalClaims),
        color: C.blue,
        size: 20
      },
      {
        label: "Approved",
        value: String(approvedCount),
        color: C.green,
        size: 20
      },
      {
        label: "Pending",
        value: String(pendingCount),
        color: C.amber,
        size: 20
      },
      {
        label: "Rejected",
        value: String(rejectedCount),
        color: C.red,
        size: 20
      },
      {
        label: "Total Est. Cost",
        value: `${totalCost.toLocaleString()} EGP`,
        color: C.blue,
        size: 11
      }
    ];
    statItems.forEach((s, i)=>{
      const bx = ML + i * (SW + 4);
      const by = y - SH;
      page.drawRectangle({
        x: bx,
        y: by,
        width: SW,
        height: SH,
        color: C.white,
        borderColor: C.border,
        borderWidth: 1
      });
      const vw = boldFont.widthOfTextAtSize(s.value, s.size);
      page.drawText(s.value, {
        x: bx + SW / 2 - vw / 2,
        y: by + SH - 28,
        size: s.size,
        font: boldFont,
        color: s.color
      });
      const lw = regFont.widthOfTextAtSize(s.label, 8);
      page.drawText(s.label, {
        x: bx + SW / 2 - lw / 2,
        y: by + 9,
        size: 8,
        font: regFont,
        color: C.gray
      });
    });
    y -= SH + 32;
    // ── Claim Status (Doughnut) ──────────────────────────────────────────────
    y = drawSectionTitle(page, "Claim Status", y);
    const DR = 55, DH = 32; // donut outer radius, hole radius
    const DCX = ML + 100;
    const DCY = y - DR - 8;
    drawDonut(page, DCX, DCY, DR, DH, [
      {
        value: approvedCount,
        color: C.green
      },
      {
        value: pendingCount,
        color: C.amber
      },
      {
        value: rejectedCount,
        color: C.red
      }
    ]);
    // Legend to the right of doughnut
    const LX = DCX + DR + 30;
    let LY = DCY + 22;
    [
      {
        label: "Approved",
        color: C.green
      },
      {
        label: "Pending",
        color: C.amber
      },
      {
        label: "Rejected",
        color: C.red
      }
    ].forEach((item)=>{
      page.drawCircle({
        x: LX + 5,
        y: LY + 4,
        size: 5,
        color: item.color
      });
      page.drawText(item.label, {
        x: LX + 16,
        y: LY,
        size: 12,
        font: boldFont,
        color: C.dark
      });
      LY -= 22;
    });
    y = DCY - DR - 30;
    // ── Insurance Claims Registry (Table) ────────────────────────────────────
    y = drawSectionTitle(page, "Insurance Claims Registry", y);
    y = drawTableHeader(page, y);
    let rowAlt = false;
    if (allClaims.length === 0) {
      ensureSpace(ROW_H);
      page.drawRectangle({
        x: ML,
        y: y - ROW_H,
        width: CW,
        height: ROW_H,
        color: C.white,
        borderColor: C.border,
        borderWidth: 0.5
      });
      const nd = "No insurance claims found for this period.";
      page.drawText(nd, {
        x: PW / 2 - italFont.widthOfTextAtSize(nd, 11) / 2,
        y: y - ROW_H + 8,
        size: 11,
        font: italFont,
        color: C.gray
      });
      y -= ROW_H;
    }
    for (const c of allClaims){
      const newPg = ensureSpace(ROW_H + 2);
      if (newPg) {
        y = drawTableHeader(page, y);
        rowAlt = false;
      }
      const s = (c.approval_status || 'pending').toLowerCase();
      const badgeBg = s === 'approved' ? C.greenBg : s === 'rejected' ? C.redBg : C.amberBg;
      const badgeTxt = s === 'approved' ? C.greenTxt : s === 'rejected' ? C.redTxt : C.amberTxt;
      const badgeLbl = s.charAt(0).toUpperCase() + s.slice(1);
      const pName = c.patients ? `${c.patients.first_name || ''} ${c.patients.last_name || ''}`.trim() : `Patient #${(c.patient_id || '').substring(0, 8)}`;
      const cNum = c.claim_number ? `#${c.claim_number}` : `#${(c.claim_id || '').substring(0, 8)}`;
      const dateStr = c.submission_date ? new Date(c.submission_date).toLocaleDateString('en-GB') : new Date(c.created_at).toLocaleDateString('en-GB');
      const costStr = `${(c.estimated_cost || 0).toLocaleString()} EGP`;
      // Row background
      page.drawRectangle({
        x: ML,
        y: y - ROW_H,
        width: CW,
        height: ROW_H,
        color: rowAlt ? C.rowAlt : C.white
      });
      const ty = y - ROW_H + 9;
      let cx2 = ML;
      // Claim # pill badge (rounded like photo 3)
      const cnTxtW = boldFont.widthOfTextAtSize(cNum, 9);
      const cnW = cnTxtW + 16, cnH = 16, cnR = cnH / 2;
      const cnX = cx2 + 4, cnY = y - ROW_H + 6;
      // stroke
      page.drawCircle({
        x: cnX + cnR,
        y: cnY + cnR,
        size: cnR,
        borderColor: C.border,
        borderWidth: 0.5
      });
      page.drawCircle({
        x: cnX + cnW - cnR,
        y: cnY + cnR,
        size: cnR,
        borderColor: C.border,
        borderWidth: 0.5
      });
      page.drawLine({
        start: {
          x: cnX + cnR,
          y: cnY
        },
        end: {
          x: cnX + cnW - cnR,
          y: cnY
        },
        thickness: 0.5,
        color: C.border
      });
      page.drawLine({
        start: {
          x: cnX + cnR,
          y: cnY + cnH
        },
        end: {
          x: cnX + cnW - cnR,
          y: cnY + cnH
        },
        thickness: 0.5,
        color: C.border
      });
      // fill
      page.drawCircle({
        x: cnX + cnR,
        y: cnY + cnR,
        size: cnR - 0.25,
        color: C.lightBg
      });
      page.drawCircle({
        x: cnX + cnW - cnR,
        y: cnY + cnR,
        size: cnR - 0.25,
        color: C.lightBg
      });
      page.drawRectangle({
        x: cnX + cnR,
        y: cnY + 0.25,
        width: cnW - cnH,
        height: cnH - 0.5,
        color: C.lightBg
      });
      page.drawText(cNum, {
        x: cnX + 8,
        y: ty,
        size: 9,
        font: boldFont,
        color: C.blue
      });
      cx2 += COLS[0];
      // Patient name
      const pnTrunc = pName.length > 16 ? pName.substring(0, 15) + '…' : pName;
      page.drawText(pnTrunc, {
        x: cx2 + 6,
        y: ty,
        size: 10,
        font: boldFont,
        color: C.dark
      });
      cx2 += COLS[1];
      // Procedure
      const prTrunc = (c.procedure_name || 'N/A').length > 28 ? (c.procedure_name || 'N/A').substring(0, 27) + '…' : c.procedure_name || 'N/A';
      page.drawText(prTrunc, {
        x: cx2 + 6,
        y: ty,
        size: 10,
        font: regFont,
        color: C.gray
      });
      cx2 += COLS[2];
      // Cost
      page.drawText(costStr, {
        x: cx2 + 6,
        y: ty,
        size: 10,
        font: boldFont,
        color: C.green
      });
      cx2 += COLS[3];
      // Date
      page.drawText(dateStr, {
        x: cx2 + 6,
        y: ty,
        size: 10,
        font: regFont,
        color: C.gray
      });
      cx2 += COLS[4];
      // Status pill badge
      const bTxtW = boldFont.widthOfTextAtSize(badgeLbl, 9);
      const bW = bTxtW + 14, bH = 16, bR = bH / 2;
      const bX = cx2 + 4, bY = y - ROW_H + 6;
      page.drawCircle({
        x: bX + bR,
        y: bY + bR,
        size: bR,
        color: badgeBg
      });
      page.drawCircle({
        x: bX + bW - bR,
        y: bY + bR,
        size: bR,
        color: badgeBg
      });
      page.drawRectangle({
        x: bX + bR,
        y: bY,
        width: bW - bH,
        height: bH,
        color: badgeBg
      });
      page.drawText(badgeLbl, {
        x: bX + bW / 2 - bTxtW / 2,
        y: bY + 4,
        size: 9,
        font: boldFont,
        color: badgeTxt
      });
      // Row borders (bottom line + left/right outer + column dividers)
      page.drawLine({
        start: {
          x: ML,
          y: y - ROW_H
        },
        end: {
          x: ML + CW,
          y: y - ROW_H
        },
        thickness: 0.5,
        color: C.border
      });
      page.drawLine({
        start: {
          x: ML,
          y
        },
        end: {
          x: ML,
          y: y - ROW_H
        },
        thickness: 0.5,
        color: C.border
      });
      page.drawLine({
        start: {
          x: ML + CW,
          y
        },
        end: {
          x: ML + CW,
          y: y - ROW_H
        },
        thickness: 0.5,
        color: C.border
      });
      let dx = ML;
      COLS.forEach((w, i)=>{
        dx += w;
        if (i < COLS.length - 1) page.drawLine({
          start: {
            x: dx,
            y
          },
          end: {
            x: dx,
            y: y - ROW_H
          },
          thickness: 0.5,
          color: C.border
        });
      });
      y -= ROW_H;
      rowAlt = !rowAlt;
    }
    y -= 32;
    // ── Comments + Signature ─────────────────────────────────────────────────
    const FOOTER_NEEDED = 150;
    if (y < MB + FOOTER_NEEDED) {
      const np = pdfDoc.addPage([
        PW,
        PH
      ]);
      pages.push(np);
      page = np;
      y = drawPageHeader(np, false);
      y -= 10;
    }
    page.drawText("Comments:", {
      x: ML,
      y,
      size: 12,
      font: boldFont,
      color: C.blue
    });
    y -= 14;
    const commH = 50;
    page.drawRectangle({
      x: ML,
      y: y - commH,
      width: CW,
      height: commH,
      color: C.white,
      borderColor: C.border,
      borderWidth: 1
    });
    page.drawText("No additional comments for this coverage period.", {
      x: ML + 12,
      y: y - 22,
      size: 10,
      font: italFont,
      color: C.gray
    });
    y -= commH + 30;
    page.drawLine({
      start: {
        x: ML,
        y
      },
      end: {
        x: PW - MR,
        y
      },
      thickness: 0.5,
      color: C.border
    });
    y -= 30;
    // Signature
    page.drawText("Signature:", {
      x: ML,
      y,
      size: 12,
      font: boldFont,
      color: C.blue
    });
    page.drawText("........................................................", {
      x: ML + 74,
      y: y,
      size: 12,
      font: boldFont,
      color: C.blue
    });
    // ── Apply footers to all pages ───────────────────────────────────────────
    pages.forEach((pg, i)=>drawFooter(pg, i + 1, pages.length));
    // ── Save + upload + return ───────────────────────────────────────────────
    const pdfBytes = await pdfDoc.save();
    const fileName = `Monthly_Insurance_${now.getFullYear()}_${String(now.getMonth() + 1).padStart(2, '0')}.pdf`;
    await supabase.storage.from('medical-reports').upload(`monthly-insurance-coverage/${fileName}`, pdfBytes, {
      contentType: 'application/pdf',
      upsert: true
    });
    return new Response(pdfBytes, {
      status: 200,
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/pdf',
        'Content-Disposition': `inline; filename="${fileName}"`
      }
    });
  } catch (err) {
    console.error(err);
    return new Response(JSON.stringify({
      error: err?.message || String(err)
    }), {
      status: 500,
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      }
    });
  }
});
