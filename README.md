# TTR Log — Chengdu 2026

1. Upload `index.html` and `app.js` to the root of your GitHub repository.
2. Settings → Pages → Deploy from a branch → main → / (root) → Save.
3. Open the Pages URL and sign in using the Supabase Auth accounts already created.
4. Select day, table and scheduled match. For future days, an administrator must confirm teams and officials in the observation context before observers enter reviews. Refresh data after updating assignments.
5. Test with both accounts in separate browsers: save a clearly marked test record, verify it appears in the shared journal, export, and delete the test record as admin.

The deployed SQL schema is required. No secret key is included. Access is governed by existing RLS policies. The app uses CDN-hosted Supabase and SheetJS libraries and requires network access. Failed saves retain the current form in memory; do not close or reload the page before retrying. No persistent offline queue is implemented. Duplicate detection is advisory, not a database uniqueness guarantee. Existing spreadsheet observations are not imported. XLSX reports reproduce the five result categories, not the exact original workbook formatting.
