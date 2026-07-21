#!/usr/bin/env python3
"""Build a complete family/source disposition from the generated inventory.

This script uses only the Python standard library and remains runnable after the
temporary FontTools audit dependency is removed.
"""

from __future__ import annotations

import csv
import json
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[3]
INVENTORY = ROOT / "audit" / "font_audit" / "generated" / "inventory" / "font_inventory.json"
OUTPUT = ROOT / "audit" / "font_audit" / "generated" / "inventory" / "rejected_fonts.csv"

TOP = {
    "Spiced Rum Supernova": "TOP 1 DISPLAY",
    "Venite Adoremus": "TOP 2 DISPLAY",
    "Gnaw Hard Italic": "TOP 3 DISPLAY",
    "Inter": "TOP 1 UI",
    "Montserrat": "TOP 2 UI",
    "Roboto Flex": "TOP 3 UI",
    "Grandstander": "TOP 1 ACCENT",
    "Juliett": "TOP 2 ACCENT",
}

RESERVE = {
    "Barking at Stars": "Readable block-display fallback; less forward motion than the top three.",
    "JetBrains Mono": "Excellent optional stats/debug face, but fixed width wastes chat space.",
    "Varela Round": "Readable friendly fallback, but only one Regular weight is supplied.",
    "Tilt Neon": "Coastal-compatible accent reserve; too literally neon for a core brand role.",
    "Source Code Pro": "Optional technical/numeric reserve only; monospaced texture is too terminal-like for the HUD system.",
}

STYLE_REASONS = {
    "Blackletter (13)": "Blackletter construction is illegible at HUD sizes and mismatched to modern Coastal Teal.",
    "Brushstroke (25)": "Brush texture is noisy in motion and unsuitable for chat, stats, or a polished core logo.",
    "Cartoon (96)": "Cartoon exaggeration weakens the mature late-night streamer tone and small-size hierarchy.",
    "Grunge (41)": "Distressed outlines lose counters at gameplay sizes and conflict with the polished modern target.",
    "Handwriting (73)": "Handwritten display texture is too irregular for core UI; stronger licensed accent options were shortlisted.",
    "Horror (35)": "Horror styling overstates menace and harms fast-reading performance.",
    "Outline (11)": "Outline-only faces are display effects rather than reliable type systems; the LIVE outline should be constructed from the reference.",
    "Picture-Like (35)": "Pictorial/novelty glyph construction is ornamental and not dependable language typography.",
    "Pixel (48)": "Pixel-grid texture feels retro/dated against the cinematic loft and is resolution-sensitive.",
    "Serif (35)": "Serif texture is less consistent with the real-time livestream overlay and compact HUD geometry.",
    "Stencil (58)": "Stencil gaps reduce small-size clarity and skew military/industrial rather than cozy-social.",
    "Vintage (51)": "Period styling conflicts with the modern streamer-loft identity and interface density.",
    "Western (14)": "Western genre cues are off-brand and too decorative for the required information density.",
    "World (18)": "Culture/genre mimicry is off-brief and often sacrifices neutral readability.",
}


def disposition(family: str, provenance: str, category: str, members: list[dict]) -> tuple[str, str]:
    if provenance != "project asset":
        return (
            "REJECT - NON-DEPLOYABLE",
            "Generated Unity PackageCache/editor dependency; provenance is not a shippable project asset. Separately source and license it before any use.",
        )
    if family in TOP:
        return TOP[family], "Shortlisted after embedded-metadata review and rendered contact/specimen comparison."
    if family in RESERVE:
        return "RESERVE", RESERVE[family]
    if all(row.get("parse_status") != "ok" for row in members):
        if all(row.get("extension") == ".woff2" and row.get("file_name", "").startswith("Juliett-") for row in members):
            return (
                "REJECT - REDUNDANT FORMAT",
                "WOFF2 audit decoding was unavailable, and matching Juliett TTF/OTF/WOFF faces are supplied and fully parsed; use TTF in Godot.",
            )
        return "REJECT - TECHNICAL", "No face in this family/source group parsed successfully."
    license_text = " | ".join(sorted({str(row.get("license_status", "")) for row in members}))
    if "no local font license identified" in license_text or "not assessed" in license_text:
        return "REJECT - LICENSE", "No sufficiently clear local or embedded font license was identified."
    best_required = max(float(row.get("required_text_coverage_pct") or 0) for row in members)
    if best_required < 100:
        missing = sorted({str(row.get("required_missing_characters", "")) for row in members if row.get("required_missing_characters")})
        return (
            "REJECT - COVERAGE",
            f"Best face covers only {best_required:g}% of required specimen characters; missing set(s): {' | '.join(missing)}.",
        )
    if category in STYLE_REASONS:
        return "REJECT - ART DIRECTION", STYLE_REASONS[category]
    if category in {"Sans - Heavy (126)", "Sans - Light (94)", "Sci-Fi (158)", "Square (207)", "Computer (36)", "Uncategorised (83)"}:
        return (
            "REJECT - SHORTLIST CUT",
            "Rendered contact-sheet review found weaker logo distinction or small-size clarity than the selected faces; most are single-style display fonts and cannot form the UI hierarchy.",
        )
    return (
        "REJECT - SHORTLIST CUT",
        "Technically readable, but less coherent, less versatile, or less clearly licensed/deployable than the shortlisted system.",
    )


def main() -> None:
    rows = json.loads(INVENTORY.read_text(encoding="utf-8"))
    groups: dict[tuple[str, str], list[dict]] = defaultdict(list)
    for row in rows:
        groups[(str(row.get("family", "unknown")), str(row.get("source_provenance", "unknown")))].append(row)
    output = []
    for (family, provenance), members in groups.items():
        category = str(members[0].get("folder_category", ""))
        status, reason = disposition(family, provenance, category, members)
        good = [row for row in members if row.get("parse_status") == "ok"]
        preferred = sorted(
            members,
            key=lambda row: (
                row.get("parse_status") != "ok",
                {".ttf": 0, ".otf": 1, ".woff": 2, ".woff2": 3}.get(str(row.get("extension")), 9),
                str(row.get("path", "")),
            ),
        )[0]
        paths = sorted({str(row.get("path", "")) for row in members})
        styles = sorted({str(row.get("subfamily", "")) for row in members})
        formats = sorted({str(row.get("container_format", row.get("extension", ""))) for row in members})
        hashes = [str(row.get("sha256", "")) for row in members if row.get("sha256")]
        output.append(
            {
                "family": family,
                "source_provenance": provenance,
                "deployable_source": all(bool(row.get("deployable_source")) for row in members),
                "folder_category": category,
                "disposition": status,
                "reason": reason,
                "preferred_or_representative_path": preferred.get("path", ""),
                "file_face_count": len(members),
                "unique_binary_count": len(set(hashes)),
                "exact_duplicate_count": max(0, len(hashes) - len(set(hashes))),
                "styles": "; ".join(styles),
                "formats": "; ".join(formats),
                "has_italic_or_oblique": any(bool(row.get("italic")) for row in good),
                "has_condensed_face": any(bool(row.get("condensed")) for row in good),
                "best_required_text_coverage_pct": max([float(row.get("required_text_coverage_pct") or 0) for row in good] or [0]),
                "best_ascii_printable_coverage_pct": max([float(row.get("ascii_printable_coverage_pct") or 0) for row in good] or [0]),
                "license_statuses": " | ".join(sorted({str(row.get("license_status", "")) for row in members})),
                "license_sources": " | ".join(sorted({str(row.get("license_source", "")) for row in members if row.get("license_source")})),
                "all_paths": " | ".join(paths),
            }
        )
    output.sort(key=lambda row: (row["disposition"].startswith("REJECT"), row["family"].casefold(), row["source_provenance"]))
    with OUTPUT.open("w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(output[0]))
        writer.writeheader()
        writer.writerows(output)
    print(f"wrote {len(output)} family/source dispositions to {OUTPUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
