import { createClient } from '@supabase/supabase-js';

export default async () => {
  const supabaseUrl = process.env.SUPABASE_URL;
  const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!supabaseUrl || !serviceRoleKey) {
    return new Response(JSON.stringify({
      ok: false,
      service: 'GameZone API',
      error: 'Missing server environment variables'
    }), {
      status: 503,
      headers: { 'content-type': 'application/json' }
    });
  }

  try {
    const supabase = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false }
    });
    const { error } = await supabase.from('games').select('id').limit(1);
    if (error) throw error;

    return new Response(JSON.stringify({
      ok: true,
      service: 'GameZone API',
      database: 'connected'
    }), {
      status: 200,
      headers: { 'content-type': 'application/json' }
    });
  } catch (error) {
    return new Response(JSON.stringify({
      ok: false,
      service: 'GameZone API',
      database: 'unavailable',
      error: 'Database check failed'
    }), {
      status: 503,
      headers: { 'content-type': 'application/json' }
    });
  }
};
