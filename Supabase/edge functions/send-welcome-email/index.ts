import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY") ?? "";
const FROM_EMAIL = "MediCloud <onboarding@resend.dev>";
serve(async (req)=>{
  try {
    const { id, email, first_name, last_name, national_id, mother_name, gender, phone_number, birth_date, blood_type, height, weight, has_diabetes, has_hypertension, is_smoker, relative_name, relative_phone, relative_email } = await req.json();
    const html = `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
</head>
<body style="margin:0;padding:0;background:#f0f4f8;font-family:'Segoe UI',Arial,sans-serif">

  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f0f4f8;padding:40px 0">
    <tr>
      <td align="center">
        <table width="600" cellpadding="0" cellspacing="0"
          style="background:#ffffff;border-radius:16px;overflow:hidden;
                 box-shadow:0 4px 24px rgba(0,0,0,0.08)">

          <!-- HEADER -->
          <tr>
            <td style="background:linear-gradient(135deg,#1e40af 0%,#3b82f6 100%);
                        padding:40px 40px 32px;text-align:center">
              <div style="font-size:28px;line-height:64px">🏥</div>
              <h1 style="color:#ffffff;margin:0;font-size:26px;font-weight:700">
                Registration Confirmed
              </h1>
              <p style="color:rgba(255,255,255,0.8);margin:8px 0 0;font-size:15px">
                Your profile has been created successfully
              </p>
            </td>
          </tr>

          <!-- GREETING -->
          <tr>
            <td style="padding:32px 40px 8px">
              <p style="margin:0;font-size:16px;color:#1e293b">
                Hello, <strong>${first_name} ${last_name}</strong> 👋
              </p>
              <p style="margin:10px 0 0;font-size:14px;color:#64748b;line-height:1.6">
                Below is a summary of the information we have on file for you.
              </p>
            </td>
          </tr>

          <!-- PATIENT ID BADGE -->
          <tr>
            <td style="padding:20px 40px 8px">
              <div style="background:#eff6ff;border:1px solid #bfdbfe;
                          border-radius:10px;padding:14px 20px">
                <span style="font-size:13px;color:#1d4ed8;font-weight:600">🪪 &nbsp; Patient ID</span>
                <span style="margin-left:12px;font-size:13px;font-family:monospace;
                             color:#1e40af;font-weight:700;letter-spacing:1px">
                  ${id}
                </span>
              </div>
            </td>
          </tr>

          <!-- SECTION TITLE: Personal Info -->
          <tr>
            <td style="padding:24px 40px 8px">
              <p style="margin:0;font-size:11px;font-weight:700;color:#94a3b8;
                         text-transform:uppercase;letter-spacing:1.5px">
                Personal Information
              </p>
            </td>
          </tr>

          <!-- PERSONAL INFO TABLE -->
          <tr>
            <td style="padding:0 40px">
              <table width="100%" cellpadding="0" cellspacing="0"
                style="border-radius:10px;overflow:hidden;border:1px solid #e2e8f0">

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;width:40%;border-bottom:1px solid #e2e8f0">
                    Full Name
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${first_name} ${last_name}
                  </td>
                </tr>

                <tr style="background:#ffffff">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Email
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${email}
                  </td>
                </tr>

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    National ID
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${national_id}
                  </td>
                </tr>

                <tr style="background:#ffffff">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Mother Name
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${mother_name}
                  </td>
                </tr>

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Gender
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${gender}
                  </td>
                </tr>

                <tr style="background:#ffffff">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Phone
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${phone_number}
                  </td>
                </tr>

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Date of Birth
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${birth_date}
                  </td>
                </tr>

                <tr style="background:#ffffff">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569">
                    Blood Type
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;font-weight:500">
                    <span style="background:#fef2f2;color:#dc2626;
                                 border:1px solid #fecaca;border-radius:6px;
                                 padding:3px 10px;font-weight:700;font-size:13px">
                      🩸 ${blood_type}
                    </span>
                  </td>
                </tr>

              </table>
            </td>
          </tr>

          <!-- SECTION TITLE: Medical Info -->
          <tr>
            <td style="padding:24px 40px 8px">
              <p style="margin:0;font-size:11px;font-weight:700;color:#94a3b8;
                         text-transform:uppercase;letter-spacing:1.5px">
                Medical Information
              </p>
            </td>
          </tr>

          <!-- MEDICAL INFO TABLE -->
          <tr>
            <td style="padding:0 40px">
              <table width="100%" cellpadding="0" cellspacing="0"
                style="border-radius:10px;overflow:hidden;border:1px solid #e2e8f0">

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;width:40%;border-bottom:1px solid #e2e8f0">
                    Height
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${height} cm
                  </td>
                </tr>

                <tr style="background:#ffffff">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Weight
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${weight} kg
                  </td>
                </tr>

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Diabetes
                  </td>
                  <td style="padding:13px 18px;font-size:14px;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${has_diabetes ? `<span style="background:#fef2f2;color:#dc2626;border:1px solid #fecaca;
                                     border-radius:6px;padding:3px 10px;font-weight:700;font-size:12px">Yes</span>` : `<span style="background:#f0fdf4;color:#16a34a;border:1px solid #bbf7d0;
                                     border-radius:6px;padding:3px 10px;font-weight:700;font-size:12px">No</span>`}
                  </td>
                </tr>

                <tr style="background:#ffffff">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Hypertension
                  </td>
                  <td style="padding:13px 18px;font-size:14px;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${has_hypertension ? `<span style="background:#fef2f2;color:#dc2626;border:1px solid #fecaca;
                                     border-radius:6px;padding:3px 10px;font-weight:700;font-size:12px">Yes</span>` : `<span style="background:#f0fdf4;color:#16a34a;border:1px solid #bbf7d0;
                                     border-radius:6px;padding:3px 10px;font-weight:700;font-size:12px">No</span>`}
                  </td>
                </tr>

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;color:#475569">
                    Smoker
                  </td>
                  <td style="padding:13px 18px;font-size:14px;font-weight:500">
                    ${is_smoker ? `<span style="background:#fef2f2;color:#dc2626;border:1px solid #fecaca;
                                     border-radius:6px;padding:3px 10px;font-weight:700;font-size:12px">Yes</span>` : `<span style="background:#f0fdf4;color:#16a34a;border:1px solid #bbf7d0;
                                     border-radius:6px;padding:3px 10px;font-weight:700;font-size:12px">No</span>`}
                  </td>
                </tr>

              </table>
            </td>
          </tr>

          <!-- SECTION TITLE: Emergency Contact -->
          <tr>
            <td style="padding:24px 40px 8px">
              <p style="margin:0;font-size:11px;font-weight:700;color:#94a3b8;
                         text-transform:uppercase;letter-spacing:1.5px">
                Emergency Contact
              </p>
            </td>
          </tr>

          <!-- EMERGENCY CONTACT TABLE -->
          <tr>
            <td style="padding:0 40px">
              <table width="100%" cellpadding="0" cellspacing="0"
                style="border-radius:10px;overflow:hidden;border:1px solid #e2e8f0">

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;width:40%;border-bottom:1px solid #e2e8f0">
                    Name
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${relative_name}
                  </td>
                </tr>

                <tr style="background:#ffffff">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;
                             color:#475569;border-bottom:1px solid #e2e8f0">
                    Phone
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;
                             font-weight:500;border-bottom:1px solid #e2e8f0">
                    ${relative_phone}
                  </td>
                </tr>

                <tr style="background:#f8fafc">
                  <td style="padding:13px 18px;font-size:13px;font-weight:600;color:#475569">
                    Email
                  </td>
                  <td style="padding:13px 18px;font-size:14px;color:#0f172a;font-weight:500">
                    ${relative_email}
                  </td>
                </tr>

              </table>
            </td>
          </tr>

          <!-- FOOTER -->
          <tr>
            <td style="background:#f8fafc;border-top:1px solid #e2e8f0;
                        padding:24px 40px;text-align:center;margin-top:32px">
              <p style="margin:0;font-size:13px;color:#94a3b8;line-height:1.6">
                If you did not register or something looks incorrect,
                please contact us immediately.
              </p>
              <p style="margin:8px 0 0;font-size:12px;color:#cbd5e1">
                © 2025 · MediCloud · All rights reserved
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>

</body>
</html>
`;
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${RESEND_API_KEY}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        from: FROM_EMAIL,
        to: [
          "beshoystyles@gmail.com"
        ],
        subject: `Registration Confirmed — ${first_name} ${last_name}`,
        html
      })
    });
    if (!res.ok) {
      const err = await res.text();
      console.error("Resend error:", err);
      return new Response(JSON.stringify({
        error: err
      }), {
        status: 500
      });
    }
    return new Response(JSON.stringify({
      success: true
    }), {
      status: 200
    });
  } catch (e) {
    console.error("Edge function error:", e);
    return new Response(JSON.stringify({
      error: String(e)
    }), {
      status: 500
    });
  }
});
