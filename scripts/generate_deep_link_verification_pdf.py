#!/usr/bin/env python3
"""Generate PDF: App Links / Universal Links verification for all admin flavors."""

from __future__ import annotations

import json
from pathlib import Path

from fpdf import FPDF

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "deep_link_verification_all_flavors.pdf"

SHA1 = "01:55:BA:9C:6B:11:C7:F9:5D:1A:78:6A:D7:0B:01:9E:65:7A:89:6A"
SHA256_COLON = (
    "29:15:2D:6A:44:3C:4E:C6:D2:4B:75:96:D2:8E:76:9A:45:8E:12:17:FE:FA:B2:0E:"
    "90:B9:61:07:66:8F:80:73"
)
SHA256_ASSETLINKS = (
    "29152d6a443c4ec6d24b7596d28e769a458e1217fefab20e90b96107668f8073"
)
# Local debug keystore (release currently uses debug signing in build.gradle.kts)
DEBUG_SHA256_ASSETLINKS = (
    "0fe6f1c9380f5fa11dbe39b2a8dedabd3283fc310c50d095cc755fce9c309d0b"
)
DEBUG_SHA1 = "06:EA:CE:FF:24:EA:71:FA:CF:C3:B7:EB:0B:1B:17:DC:A4:61:0D:D4"

TEAM_ID = "Y6N9FTVPB4"
ADMIN_PATHS = ["/tagged-notes", "/tagged-notes/*", "/cases", "/cases/*"]


class Doc(FPDF):
    def footer(self):
        self.set_y(-15)
        self.set_font("Helvetica", "I", 8)
        self.cell(0, 10, f"Page {self.page_no()}/{{nb}}", align="C")


def _w(pdf: Doc) -> float:
    return pdf.w - pdf.l_margin - pdf.r_margin


def heading(pdf: Doc, text: str, level: int = 1) -> None:
    pdf.set_x(pdf.l_margin)
    size = {1: 16, 2: 13, 3: 11}[level]
    pdf.set_font("Helvetica", "B", size)
    pdf.multi_cell(_w(pdf), 8, text)
    pdf.ln(2)


def body(pdf: Doc, text: str) -> None:
    pdf.set_x(pdf.l_margin)
    pdf.set_font("Helvetica", "", 10)
    pdf.multi_cell(_w(pdf), 5, text)
    pdf.ln(1)


def mono_block(pdf: Doc, text: str, size: int = 6) -> None:
    pdf.set_font("Courier", "", size)
    w = _w(pdf)
    chunk_len = 92
    for line in text.splitlines():
        pdf.set_x(pdf.l_margin)
        if not line:
            pdf.ln(3.2)
            continue
        for offset in range(0, len(line), chunk_len):
            pdf.set_x(pdf.l_margin)
            pdf.multi_cell(w, 3.2, line[offset : offset + chunk_len])
    pdf.ln(2)


def assetlinks(
    package: str,
    extra_packages: list[str] | None = None,
    *,
    include_debug_fingerprint: bool = False,
) -> str:
    fingerprints = [SHA256_ASSETLINKS]
    if include_debug_fingerprint:
        fingerprints.append(DEBUG_SHA256_ASSETLINKS)

    packages = [package] + (extra_packages or [])
    items = []
    for pkg in packages:
        items.append(
            {
                "relation": ["delegate_permission/common.handle_all_urls"],
                "target": {
                    "namespace": "android_app",
                    "package_name": pkg,
                    "sha256_cert_fingerprints": fingerprints,
                },
            }
        )
    return json.dumps(items, indent=2)


def aasa(bundle_id: str) -> str:
    app_id = f"{TEAM_ID}.{bundle_id}"
    return json.dumps(
        {
            "applinks": {
                "apps": [],
                "details": [{"appID": app_id, "paths": ADMIN_PATHS}],
            }
        },
        indent=2,
    )


FLAVORS = [
    {
        "name": "DEV",
        "package": "com.vitafy.vcare.admin.dev",
        "bundle_id": "com.vitafy.vcare.admin.dev",
        "admin_hosts": [
            "dev-admin.vitafyhealth.com",
            "dev-admin.vcareadvocacy.com",
        ],
        "assetlinks_extra": None,
        "include_debug_fp": True,
        "note": (
            "Includes debug SHA-256 until release builds use upload-keystore.jks."
        ),
    },
    {
        "name": "QA",
        "package": "com.vitafy.vcare.admin.qa",
        "bundle_id": "com.vitafy.vcare.admin.qa",
        "admin_hosts": [
            "qa-admin.vitafyhealth.com",
            "qa-admin.vcareadvocacy.com",
        ],
        "assetlinks_extra": None,
        "include_debug_fp": True,
        "note": (
            "iOS: use bundle com.vitafy.vcare.admin.qa in AASA "
            "(match Firebase / README; fix Xcode QA scheme if still .admin)."
        ),
    },
    {
        "name": "UAT",
        "package": "com.vitafy.vcare.admin.uat",
        "bundle_id": "com.vitafy.vcare.admin.uat",
        "admin_hosts": [
            "uat-admin.vitafyhealth.com",
            "uat-admin.vcareadvocacy.com",
        ],
        "assetlinks_extra": None,
        "include_debug_fp": True,
        "note": None,
    },
    {
        "name": "PROD",
        "package": "com.vitafy.vcare.admin",
        "bundle_id": "com.vitafy.vcare.admin",
        "admin_hosts": [
            "admin.vitafyhealth.com",
            "admin.vcareadvocacy.com",
        ],
        "assetlinks_extra": None,
        "include_debug_fp": False,
        "note": "Add Play App signing SHA-256 from Play Console if used.",
    },
]


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)

    pdf = Doc()
    pdf.alias_nb_pages()
    pdf.set_auto_page_break(auto=True, margin=15)
    pdf.add_page()

    heading(pdf, "Vitafy Admin Mobile", 1)
    heading(pdf, "Deep Link Verification Files - All Flavors", 2)
    body(
        pdf,
        "Host these files on each linked domain (server / web team, outside this app repo).",
    )
    body(pdf, "Generated from project: vcare2.0-admin")
    pdf.ln(3)

    heading(pdf, "Shared signing & iOS identity", 2)
    body(pdf, "Keystore: android/upload-keystore.jks")
    body(pdf, "Config: android/key.properties (alias: VCareAdminAlias)")
    body(pdf, f"Release SHA-1: {SHA1}")
    body(pdf, f"Release SHA-256: {SHA256_COLON}")
    body(
        pdf,
        f"assetlinks sha256_cert_fingerprints (no colons): {SHA256_ASSETLINKS}",
    )
    body(pdf, f"Debug SHA-1 (local builds): {DEBUG_SHA1}")
    body(
        pdf,
        "Debug assetlinks fingerprint (no colons): "
        f"{DEBUG_SHA256_ASSETLINKS}",
    )
    body(pdf, f"Apple Team ID: {TEAM_ID}")
    body(
        pdf,
        "iOS Bundle ID: per flavor (.dev / .qa / .uat / prod base package)",
    )
    body(pdf, "AASA appID: Y6N9FTVPB4.<bundle_id> for each flavor")
    pdf.ln(2)

    heading(pdf, "File locations per host", 2)
    body(pdf, "Android: https://<host>/.well-known/assetlinks.json")
    body(pdf, "iOS: https://<host>/.well-known/apple-app-site-association")
    body(pdf, "AASA must be served with Content-Type: application/json")
    pdf.ln(2)

    heading(pdf, "Flavor summary", 2)
    pdf.set_x(pdf.l_margin)
    pdf.set_font("Helvetica", "", 9)
    headers = ["Flavor", "Android package", "iOS bundle ID", "Paths"]
    col_w = [18, 58, 58, 46]
    for i, h in enumerate(headers):
        pdf.cell(col_w[i], 7, h, border=1)
    pdf.ln()
    for f in FLAVORS:
        row = [
            f["name"],
            f["package"],
            f["bundle_id"],
            "/tagged-notes, /cases",
        ]
        pdf.set_x(pdf.l_margin)
        for i, cell in enumerate(row):
            pdf.cell(col_w[i], 7, cell, border=1)
        pdf.ln()
    pdf.ln(4)

    for f in FLAVORS:
        pdf.add_page()
        heading(pdf, f"Flavor: {f['name']}", 1)
        body(pdf, f"Android package_name: {f['package']}")
        body(pdf, f"iOS bundle ID / AASA appID: {TEAM_ID}.{f['bundle_id']}")
        if f["note"]:
            body(pdf, f"Note: {f['note']}")
        pdf.ln(2)

        heading(pdf, "Hosts", 2)
        body(pdf, "Admin: " + ", ".join(f["admin_hosts"]))
        pdf.ln(2)

        heading(pdf, "Admin hosts - assetlinks.json", 3)
        body(pdf, "Deploy the same JSON on both admin hosts for this flavor tier.")
        mono_block(
            pdf,
            assetlinks(
                f["package"],
                f["assetlinks_extra"],
                include_debug_fingerprint=f["include_debug_fp"],
            ),
        )

        heading(pdf, "Admin hosts - apple-app-site-association", 3)
        mono_block(pdf, aasa(f["bundle_id"]))

    pdf.add_page()
    heading(pdf, "Deployment checklist (8 hosts)", 1)
    pdf.set_x(pdf.l_margin)
    pdf.set_font("Helvetica", "", 8)
    pdf.cell(22, 6, "Flavor", border=1)
    pdf.cell(78, 6, "Host", border=1)
    pdf.cell(80, 6, "Files", border=1)
    pdf.ln()
    for f in FLAVORS:
        tier = f["name"].lower()
        for host in f["admin_hosts"]:
            pdf.set_x(pdf.l_margin)
            pdf.cell(22, 6, tier, border=1)
            pdf.cell(78, 6, host, border=1)
            pdf.cell(80, 6, "assetlinks.json + AASA", border=1)
            pdf.ln()

    pdf.ln(4)
    heading(pdf, "Regenerate this PDF", 2)
    body(pdf, "python3 scripts/generate_deep_link_verification_pdf.py")
    body(
        pdf,
        "Fingerprints: keytool -list -v -keystore android/upload-keystore.jks "
        "-alias VCareAdminAlias",
    )

    pdf.output(str(OUT))
    print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()