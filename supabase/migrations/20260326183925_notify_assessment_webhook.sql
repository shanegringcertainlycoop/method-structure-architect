-- Enable the pg_net extension for making HTTP requests from triggers
create extension if not exists pg_net with schema extensions;

-- Create the trigger function that calls the edge function
create or replace function public.notify_assessment_insert()
returns trigger
language plpgsql
security definer
as $$
begin
  perform net.http_post(
    url := 'https://hhghlcrfjvjnrhhhpysq.supabase.co/functions/v1/notify-assessment',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer <ANON_KEY>' -- key removed 2026-11-26; the live function is set in the Supabase SQL editor, not here
    ),
    body := jsonb_build_object(
      'type', 'INSERT',
      'table', 'assessment_requests',
      'schema', 'public',
      'record', jsonb_build_object(
        'id', NEW.id,
        'name', NEW.name,
        'email', NEW.email,
        'company', NEW.company,
        'description', NEW.description,
        'created_at', NEW.created_at
      )
    )
  );
  return NEW;
end;
$$;

-- Create the trigger
create trigger on_assessment_request_insert
  after insert on public.assessment_requests
  for each row
  execute function public.notify_assessment_insert();
