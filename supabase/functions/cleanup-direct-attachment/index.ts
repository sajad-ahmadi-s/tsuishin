import { createCleanupHandler } from "./handler.ts";

const url = Deno.env.get("SUPABASE_URL");
const publishableKey = Deno.env.get("SUPABASE_ANON_KEY");
const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
if (!url || !publishableKey || !serviceKey) {
  throw new Error("Missing Supabase configuration");
}
Deno.serve(createCleanupHandler({ url, publishableKey, serviceKey }));
