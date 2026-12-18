import { createClient } from "@supabase/supabase-js";
import type { Database } from "./types";

const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_PUBLISHABLE_KEY = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

// True when both Supabase keys are set in .env.
export const isSupabaseConfigured = Boolean(SUPABASE_URL && SUPABASE_PUBLISHABLE_KEY);

if (!isSupabaseConfigured) {
  console.warn(
    "Supabase keys are missing. Copy .env.example to .env and add your keys. " +
      "The site will still load, but sign-in and saving will not work.",
  );
}

// Import the client like this:
// import { supabase } from "@/integrations/supabase/client";
// Placeholder values keep the site from crashing when keys are missing.
export const supabase = createClient<Database>(
  SUPABASE_URL || "http://127.0.0.1:54321",
  SUPABASE_PUBLISHABLE_KEY || "missing-key",
  {
    auth: {
      storage: localStorage,
      persistSession: true,
      autoRefreshToken: true,
    },
  },
);
