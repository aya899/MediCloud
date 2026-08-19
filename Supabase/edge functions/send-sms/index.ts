import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
const INFOBIP_API_KEY = Deno.env.get("INFOBIP_API_KEY");
const INFOBIP_BASE_URL = Deno.env.get("INFOBIP_BASE_URL") ?? "4k2wxm.api.infobip.com";
const FROM = "ServiceSMS";
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type"
};
// Hard safety net: no outgoing message exceeds 160 chars, so it always sends
// as a single SMS segment instead of being split into 2+ by Infobip.
function truncate(text, maxLen = 160) {
  if (text.length <= maxLen) return text;
  return text.slice(0, maxLen - 3) + "...";
}
serve(async (req)=>{
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: corsHeaders
    });
  }
  try {
    // Security: only allow service role or valid JWT
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({
        error: "Unauthorized"
      }), {
        status: 401,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        }
      });
    }
    const { to, message, type } = await req.json();
    if (!to || !message) {
      return new Response(JSON.stringify({
        error: "'to' and 'message' are required"
      }), {
        status: 400,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        }
      });
    }
    // Normalize Egyptian numbers (0xxxxxxxxx → 2xxxxxxxxx)
    const finalNumber = to.startsWith("0") ? "2" + to : to;
    const finalMessage = truncate(message, 160);
    if (message.length > 160) {
      console.warn(`Message [${type}] to ${finalNumber} was ${message.length} chars, truncated to ${finalMessage.length} to stay within 1 SMS segment.`);
    }
    console.log(`Sending SMS [${type}] to ${finalNumber}: ${finalMessage}`);
    // Call Infobip SMS API v3
    const response = await fetch(`https://${INFOBIP_BASE_URL}/sms/3/messages`, {
      method: "POST",
      headers: {
        "Authorization": `App ${INFOBIP_API_KEY}`,
        "Content-Type": "application/json",
        "Accept": "application/json"
      },
      body: JSON.stringify({
        messages: [
          {
            sender: FROM,
            destinations: [
              {
                to: finalNumber
              }
            ],
            content: {
              text: finalMessage
            }
          }
        ]
      })
    });
    const data = await response.json();
    // Infobip returns HTTP 4xx/5xx on failure; also check per-message status
    if (!response.ok) {
      const errMsg = data?.requestError?.serviceException?.text ?? data?.requestError?.policyException?.text ?? "Infobip error";
      console.error(`SMS request failed to ${finalNumber} [${type}]:`, errMsg);
      return new Response(JSON.stringify({
        success: false,
        error: errMsg
      }), {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        }
      });
    }
    const msgResult = data?.messages?.[0];
    const groupName = msgResult?.status?.groupName; // "PENDING" | "DELIVERED" | "REJECTED" | etc.
    if (groupName === "REJECTED" || groupName === "UNDELIVERABLE") {
      const errMsg = msgResult?.status?.description ?? "Message rejected by Infobip";
      console.error(`SMS failed to ${finalNumber} [${type}]:`, errMsg);
      return new Response(JSON.stringify({
        success: false,
        error: errMsg
      }), {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        }
      });
    }
    console.log(`SMS sent successfully to ${finalNumber} [${type}]`);
    return new Response(JSON.stringify({
      success: true,
      messageId: msgResult?.messageId
    }), {
      status: 200,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json"
      }
    });
  } catch (err) {
    console.error("Unexpected error:", err.message);
    return new Response(JSON.stringify({
      error: err.message
    }), {
      status: 500,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json"
      }
    });
  }
});
