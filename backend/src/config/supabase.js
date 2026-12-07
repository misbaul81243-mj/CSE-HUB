import { createClient } from '@supabase/supabase-js';
import { env, hasSupabaseConfig } from './env.js';

let supabaseClient = null;

if (hasSupabaseConfig) {
  supabaseClient = createClient(env.supabaseUrl, env.supabaseServiceRoleKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}

export function getSupabaseClient() {
  return supabaseClient;
}

export function isSupabaseEnabled() {
  return Boolean(supabaseClient);
}
