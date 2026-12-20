import { createClient } from
  "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm";

const SUPABASE_URL = "https://bpmaysumfqkogdywtooi.supabase.co/rest/v1/";
const SUPABASE_KEY = "sb_publishable_LCzK8y2_Wf6b3lLcfsAnTw_UcHEvNMQ";

export const supabase = createClient(
  SUPABASE_URL,
  SUPABASE_KEY
);
