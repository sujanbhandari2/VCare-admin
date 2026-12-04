# Deep linking (cases + tagged notes)

The admin app opens these HTTPS links via Android App Links / iOS Universal Links:

| Link | Behavior |
|------|----------|
| `https://{env}-admin.*/cases/{caseId}` | Opens case detail if found; otherwise stays on Cases with “Case not found” |
| `https://{env}-admin.*/tagged-notes?token=...` | Opens case + highlights the tagged note when the signed-in email matches |
| `https://{env}-admin.*/tagged-notes/admin?token=...` | Same as tagged-notes (audience segment from email links; ignored for routing) |

Hosts are flavor-scoped (vitafyhealth.com **and** vcareadvocacy.com). Extra hosts can be added with `ADMIN_PORTAL_EXTRA_HOSTS` in `.env`.

## Server prerequisites

Each portal host must serve:

- Android: `/.well-known/assetlinks.json` for package IDs  
  `com.vitafy.vcare.admin`, `.dev`, `.qa`, `.uat`
- iOS: `/.well-known/apple-app-site-association` for matching bundle IDs

Without those files, taps open the browser instead of the app.
