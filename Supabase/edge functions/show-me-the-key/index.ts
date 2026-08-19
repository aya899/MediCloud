import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
serve(async (req)=>{
  const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  return new Response(JSON.stringify({
    key: key
  }), {
    headers: {
      'Content-Type': 'application/json'
    }
  });
});
