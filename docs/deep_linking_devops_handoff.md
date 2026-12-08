# Vitafy Admin — Deep Link Server Configuration (DevOps Handoff)

**Project:** vcare2.0-admin (Flutter)  
**Date:** 2026-11-26  
**Purpose:** Host `assetlinks.json` (Android App Links) and `apple-app-site-association` (iOS Universal Links) for all flavors.

---

## 1. Summary

Each admin portal hostname must serve verification files at:

| Platform | URL path | Content-Type |
|----------|----------|--------------|
| Android | `https://<host>/.well-known/assetlinks.json` | `application/json` |
| iOS | `https://<host>/.well-known/apple-app-site-association` | `application/json` (no `.json` extension) |

Supported link paths in the app:

- `https://<host>/cases/<caseId>`
- `https://<host>/tagged-notes?token=...`
- `https://<host>/account-setup?token=...&email=...&fullName=...` (admin invitation activation; opens without a session)

---

## 2. Hostnames by flavor

Each flavor uses **two** portal hosts (vitafyhealth + vcareadvocacy):

| Flavor | Vitafy Health host | VCare Advocacy host |
|--------|-------------------|---------------------|
| **dev** | `dev-admin.vitafyhealth.com` | `dev-admin.vcareadvocacy.com` |
| **qa** | `qa-admin.vitafyhealth.com` | `qa-admin.vcareadvocacy.com` |
| **uat** | `uat-admin.vitafyhealth.com` | `uat-admin.vcareadvocacy.com` |
| **prod** | `admin.vitafyhealth.com` | `admin.vcareadvocacy.com` |

Deploy the **same** verification JSON on **both** hosts in each flavor row.

---

## 3. Application identifiers

| Flavor | Android `applicationId` / package | iOS bundle ID (intended) |
|--------|-----------------------------------|---------------------------|
| dev | `com.vitafy.vcare.admin.dev` | `com.vitafy.vcare.admin.dev` |
| qa | `com.vitafy.vcare.admin.qa` | `com.vitafy.vcare.admin.qa` |
| uat | `com.vitafy.vcare.admin.uat` | `com.vitafy.vcare.admin.uat` |
| prod | `com.vitafy.vcare.admin` | `com.vitafy.vcare.admin` |

**iOS Apple Team ID:** `Y6N9FTVPB4`  
**Universal Link `appID` format:** `Y6N9FTVPB4.<bundle_id>`

### iOS configuration note (QA)

Firebase and project README expect QA bundle ID `com.vitafy.vcare.admin.qa`. Some Xcode **Release-qa** / **Debug-qa** build settings in `ios/Runner.xcodeproj` still use `com.vitafy.vcare.admin`. DevOps should publish AASA for **`com.vitafy.vcare.admin.qa`** on QA hosts once iOS QA archive uses that bundle ID. Until then, QA universal links may not verify for QA builds still signed as prod bundle ID.

---

## 4. Android signing certificates

Keystore (local path, not committed): `android/upload-keystore.jks`  
Configured via `android/key.properties`:

- **Alias:** `VCareAdminAlias`
- **Store file:** `upload-keystore.jks`

### Upload / release keystore (use for Play Store & production App Links)

| Fingerprint | Value |
|-------------|--------|
| **SHA-256** | `29:15:2D:6A:44:3C:4E:C6:D2:4B:75:96:D2:8E:76:9A:45:8E:12:17:FE:FA:B2:0E:90:B9:61:07:66:8F:80:73` |
| **SHA-1** | `01:55:BA:9C:6B:11:C7:F9:5D:1A:78:6A:D7:0B:01:9E:65:7A:89:6A` |

**Regenerate fingerprints (no password in command history):**

```bash
cd android
keytool -list -v -keystore upload-keystore.jks -alias VCareAdminAlias
```

### Debug keystore (local development only)

`android/app/build.gradle.kts` currently sets **release** `signingConfig` to **debug**. Until release signing uses `upload-keystore.jks`, debug-built APKs/AABs need the **debug** fingerprint in `assetlinks.json` for link verification to succeed on device.

| Fingerprint | Value |
|-------------|--------|
| **SHA-256** | `0F:E6:F1:C9:38:0F:5F:A1:1D:BE:39:B2:A8:DE:DA:BD:32:83:FC:31:0C:50:D0:95:CC:75:5F:CE:9C:30:9D:0B` |
| **SHA-1** | `06:EA:CE:FF:24:EA:71:FA:CF:C3:B7:EB:0B:1B:17:DC:A4:61:0D:D4` |

**Recommendation:** For each environment host, include **both** upload and debug SHA-256 entries while CI still ships debug-signed release builds; remove debug fingerprints after Play/App Store release signing is enforced.

If Google Play App Signing is enabled, also add the **Play App Signing certificate** SHA-256 from Play Console → App integrity.

---

## 5. Android — `assetlinks.json` templates

Use **one package name per flavor host** (do not mix dev/qa/uat/prod packages on the same host).

Replace `REPLACE_WITH_UPLOAD_SHA256` and optionally add debug SHA-256 in the array.

### 5.1 DEV hosts (`dev-admin.vitafyhealth.com`, `dev-admin.vcareadvocacy.com`)

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.vitafy.vcare.admin.dev",
      "sha256_cert_fingerprints": [
        "29:15:2D:6A:44:3C:4E:C6:D2:4B:75:96:D2:8E:76:9A:45:8E:12:17:FE:FA:B2:0E:90:B9:61:07:66:8F:80:73",
        "0F:E6:F1:C9:38:0F:5F:A1:1D:BE:39:B2:A8:DE:DA:BD:32:83:FC:31:0C:50:D0:95:CC:75:5F:CE:9C:30:9D:0B"
      ]
    }
  }
]
```

### 5.2 QA hosts (`qa-admin.vitafyhealth.com`, `qa-admin.vcareadvocacy.com`)

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.vitafy.vcare.admin.qa",
      "sha256_cert_fingerprints": [
        "29:15:2D:6A:44:3C:4E:C6:D2:4B:75:96:D2:8E:76:9A:45:8E:12:17:FE:FA:B2:0E:90:B9:61:07:66:8F:80:73",
        "0F:E6:F1:C9:38:0F:5F:A1:1D:BE:39:B2:A8:DE:DA:BD:32:83:FC:31:0C:50:D0:95:CC:75:5F:CE:9C:30:9D:0B"
      ]
    }
  }
]
```

### 5.3 UAT hosts (`uat-admin.vitafyhealth.com`, `uat-admin.vcareadvocacy.com`)

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.vitafy.vcare.admin.uat",
      "sha256_cert_fingerprints": [
        "29:15:2D:6A:44:3C:4E:C6:D2:4B:75:96:D2:8E:76:9A:45:8E:12:17:FE:FA:B2:0E:90:B9:61:07:66:8F:80:73",
        "0F:E6:F1:C9:38:0F:5F:A1:1D:BE:39:B2:A8:DE:DA:BD:32:83:FC:31:0C:50:D0:95:CC:75:5F:CE:9C:30:9D:0B"
      ]
    }
  }
]
```

### 5.4 PROD hosts (`admin.vitafyhealth.com`, `admin.vcareadvocacy.com`)

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.vitafy.vcare.admin",
      "sha256_cert_fingerprints": [
        "29:15:2D:6A:44:3C:4E:C6:D2:4B:75:96:D2:8E:76:9A:45:8E:12:17:FE:FA:B2:0E:90:B9:61:07:66:8F:80:73"
      ]
    }
  }
]
```

*(Prod should use upload / Play signing SHA-256 only after release pipeline is finalized.)*

---

## 6. iOS — `apple-app-site-association` templates

Serve at: `https://<host>/.well-known/apple-app-site-association`  
No file extension. Prefer HTTPS without redirects that strip the path.

Paths must cover case detail, tagged notes and account setup (aligned with Android intent filters).

### 6.1 DEV hosts

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appIDs": ["Y6N9FTVPB4.com.vitafy.vcare.admin.dev"],
        "paths": ["/cases/*", "/tagged-notes", "/tagged-notes/*", "/account-setup"]
      }
    ]
  }
}
```

### 6.2 QA hosts

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appIDs": ["Y6N9FTVPB4.com.vitafy.vcare.admin.qa"],
        "paths": ["/cases/*", "/tagged-notes", "/tagged-notes/*", "/account-setup"]
      }
    ]
  }
}
```

### 6.3 UAT hosts

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appIDs": ["Y6N9FTVPB4.com.vitafy.vcare.admin.uat"],
        "paths": ["/cases/*", "/tagged-notes", "/tagged-notes/*", "/account-setup"]
      }
    ]
  }
}
```

### 6.4 PROD hosts

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appIDs": ["Y6N9FTVPB4.com.vitafy.vcare.admin"],
        "paths": ["/cases/*", "/tagged-notes", "/tagged-notes/*", "/account-setup"]
      }
    ]
  }
}
```

**Alternative (single file per host with multiple apps):** iOS also accepts `details` with one object per `appID` if needed.

Associated domains already declared in the app: `ios/Runner/Runner.entitlements` (`applinks:<host>` for all eight hosts above).

---

## 7. Deployment checklist

- [ ] HTTPS valid certificate on all eight hosts (no auth on `/.well-known/*`)
- [ ] `assetlinks.json` returns HTTP 200, `Content-Type: application/json`
- [ ] `apple-app-site-association` returns HTTP 200, `Content-Type: application/json`
- [ ] No trailing-slash redirect that breaks `/.well-known/...` paths
- [ ] Android: verify with [Statement List Generator and Tester](https://developers.google.com/digital-asset-links/tools/generator)
- [ ] iOS: verify AASA with Apple CDN / [App Search Validation Tool](https://search.developer.apple.com/appsearch-validation-tool)
- [ ] After deploy: install flavor build, tap sample links from Notes/Slack (not in-app WebView)

---

## 8. Sample test URLs

| Flavor | Case link example |
|--------|-------------------|
| dev | `https://dev-admin.vitafyhealth.com/cases/00000000-0000-0000-0000-000000000001` |
| qa | `https://qa-admin.vcareadvocacy.com/cases/00000000-0000-0000-0000-000000000001` |
| uat | `https://uat-admin.vitafyhealth.com/tagged-notes?token=sample.token.here` |
| prod | `https://admin.vitafyhealth.com/cases/00000000-0000-0000-0000-000000000001` |

Account setup (invitation activation) example:

| Flavor | Account setup link example |
|--------|----------------------------|
| qa | `https://qa-admin.vitafyhealth.com/account-setup?token=sample.token&email=user%40example.com&fullName=Sample+User` |

---

## 9. References in repo

- `docs/deep_linking.md` — product behavior
- `android/app/src/<flavor>/AndroidManifest.xml` — `android:autoVerify` intent filters
- `ios/Runner/Runner.entitlements` — associated domains
- `android/key.properties` + `android/upload-keystore.jks` — release signing material (local)

---

*Generated for DevOps — Vitafy Admin mobile deep linking.*