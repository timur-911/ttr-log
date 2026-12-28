// Where the workbench finds the database: the project URL and its publishable
// key (the same public key app.js uses), never a secret key. The schedule
// engine answers only while it is switched on (db/csdm/release/gate.sql).
window.TTR_WORKBENCH_CONFIG = Object.freeze({
  url: 'https://nsxtbsmcmwmjyelhfyum.supabase.co',
  anonKey: 'sb_publishable_EHJLLPzOLtj_kOMVio5MVw_MZLSggp-',
  functionsUrl: 'https://nsxtbsmcmwmjyelhfyum.supabase.co/functions/v1',
});
