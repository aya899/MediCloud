-- =============================================================================
-- Function: public.notify_doctors_guideline_update
-- =============================================================================

CREATE OR REPLACE FUNCTION public.notify_doctors_guideline_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE 
  v_doctor RECORD;
  v_notification_type TEXT;
  v_title TEXT;
  v_message TEXT ;
  v_org TEXT ;
BEGIN 
--format org name 
  CASE NEW.organization
    WHEN 'who' THEN v_org := 'WHO';
    WHEN 'ministery_of_health' THEN v_org := 'Minisery of Health';
    WHEN 'doctors_syndicate' THEN v_org := 'Doctors Syndicate';
    ELSE v_org := NEW.organization;
  END CASE ;

  --check if it's an insert to a new guideline or an update(TG_OP --> WHY THE TRIGGER GOT FIRED)
  IF TG_OP = 'INSERT' THEN
    v_notification_type := 'new guideline' ;
    v_title:='New Clinical Guideline';
    v_message :=v_org ||' published: ' || NEW.title|| '(' || NEW.category || ')';

  ELSIF TG_OP ='UPDATE' THEN 
      IF OLD.title = NEW.title AND OLD.content_url = NEW.content_url AND OLD.version = NEW.version THEN
      RETURN NEW;
    END IF;
  v_notification_type := 'guideline updated';
  v_title ='Guideline Updated';
  v_message := v_org_name || ' updated: ' || NEW.title || '(v' || NEW.version || ')';
    
    IF NEW.update_summary IS NOT NULL THEN
      v_message := v_message || ' - ' || NEW.update_summary;
    END IF;
  END IF;

--notify all doctors 
  FOR v_doctor IN SELECT doctor_id FROM doctors 
  LOOP INSERT INTO doctor_notifications (doctor_id,notification_type,title,message,reference_id,reference_url)
   VALUES (v_doctor.doctor_id, v_notification_type, v_title, v_message, NEW.guideline_id, NEW.content_url);
  END LOOP;
RETURN NEW;
END;
$function$;