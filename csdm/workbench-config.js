// Where the workbench finds the database. Empty until the schedule engine is
// installed on the database (release plan step 7): until then the page says
// it is not connected and does nothing. Filled at deployment
// with the project URL and its public (anon) key — never a service key.
window.TTR_WORKBENCH_CONFIG = Object.freeze({ url: '', anonKey: '', functionsUrl: '' });
