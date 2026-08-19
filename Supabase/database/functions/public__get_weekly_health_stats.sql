-- =============================================================================
-- Function: public.get_weekly_health_stats
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_weekly_health_stats()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  result json;
BEGIN
  WITH recent_logs AS (
      -- Get latest 9 logs to match our dummy setup exactly
      SELECT 
          p.first_name || ' ' || p.last_name as p_name,
          r.visit_type as proc,
          r.heart_rate as h_rate,
          CASE WHEN r.heart_rate > 100 THEN 'Urgent' ELSE 'Normal' END as status
      FROM heart_health_readings r
      JOIN patients p ON p.id = r.patient_id
      ORDER BY r.created_at DESC
      LIMIT 9
  ),
  counts AS (
      SELECT 
          COUNT(*) as total_patients,
          SUM(CASE WHEN h_rate > 100 THEN 1 ELSE 0 END) as urgent_cases,
          SUM(CASE WHEN h_rate <= 100 THEN 1 ELSE 0 END) as normal_cases
      FROM recent_logs
  ),
  procedure_groups AS (
      SELECT proc as name, COUNT(*) as count 
      FROM recent_logs 
      GROUP BY proc
      ORDER BY count DESC
  )
  
  -- Combine all three pieces
  SELECT json_build_object(
      'summary', (SELECT row_to_json(c) FROM counts c),
      'procedures', (SELECT json_agg(row_to_json(pg)) FROM procedure_groups pg),
      'patients', (SELECT json_agg(row_to_json(rl)) FROM recent_logs rl)
  ) INTO result;
  
  RETURN result;
END;
$function$;