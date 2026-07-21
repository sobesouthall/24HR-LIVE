#!/usr/bin/env python3
"""Inventory and render the 24HR LIVE project's font collection.

The script deliberately writes only below audit/font_audit/generated. It uses
fontTools for real SFNT metadata and Pillow for isolated audit specimens.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import math
import os
import subprocess
import sys
import textwrap
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any, Iterable

try:
    from fontTools.ttLib import TTCollection, TTFont
except ImportError as exc:  # pragma: no cover - dependency guidance
    raise SystemExit(
        "fontTools and Brotli are required. Install them in a temporary "
        "environment with: python -m pip install fonttools brotli"
    ) from exc

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError as exc:  # pragma: no cover
    raise SystemExit("Pillow is required for specimen rendering") from exc


ROOT = Path(__file__).resolve().parents[3]
AUDIT_ROOT = ROOT / "audit" / "font_audit"
OUT = AUDIT_ROOT / "generated"
INVENTORY_DIR = OUT / "inventory"
CONTACT_DIR = OUT / "contact_sheets"
SPECIMEN_DIR = OUT / "specimens"

FONT_EXTENSIONS = {".ttf", ".otf", ".woff", ".woff2", ".ttc", ".otc"}
REQUIRED_LINES = [
    "24HR LIVE",
    "FOCUS. CREATE. CONNECT.",
    "LIVE CHAT",
    "MOOD: FERAL",
    "VIEWERS 3,609",
    "HYPE 100",
    "DONATION +$20",
    "Chat is getting weird",
    "[E] INTERACT",
    "Ocean Teal Hero Couch",
]
REQUIRED_CODEPOINTS = sorted({ord(ch) for line in REQUIRED_LINES for ch in line})
ASCII_PRINTABLE = set(range(0x20, 0x7F))
LATIN_1 = set(range(0x20, 0x100))
GREEK = set(range(0x370, 0x400))
CYRILLIC = set(range(0x400, 0x500))
UI_PUNCT = {ord(ch) for ch in "€£¥•–—‘’“”©®™…°%#@&/\\_<>|!?;:(){}"}


def normalize_path(path: Path) -> str:
    return path.resolve().relative_to(ROOT.resolve()).as_posix()


def io_path(path: Path) -> Path:
    """Return a Windows extended-length path for unusually long asset names."""
    resolved = path.resolve()
    if os.name == "nt" and not str(resolved).startswith("\\\\?\\"):
        return Path("\\\\?\\" + str(resolved))
    return resolved


def discover_fonts() -> list[Path]:
    """Use rg for speed and to avoid problematic unrelated long directories."""
    args = ["rg", "--files"]
    for ext in sorted(FONT_EXTENSIONS):
        args.extend(["-g", f"*{ext}", "-g", f"*{ext.upper()}"])
    proc = subprocess.run(args, cwd=ROOT, capture_output=True, text=True, check=True)
    paths = []
    seen = set()
    for raw in proc.stdout.splitlines():
        path = ROOT / raw.strip()
        if path.suffix.lower() in FONT_EXTENSIONS and io_path(path).exists():
            key = str(path.resolve()).casefold()
            if key not in seen:
                seen.add(key)
                paths.append(path)
    return sorted(paths, key=lambda p: normalize_path(p).casefold())


def source_category(path: Path) -> tuple[str, str, bool]:
    rel = path.resolve().relative_to(ROOT.resolve())
    parts = rel.parts
    if parts and parts[0].casefold() == "assets":
        if len(parts) > 3 and parts[1].casefold() == "third_party":
            category = parts[3]
        else:
            category = parts[1] if len(parts) > 1 else "assets root"
        return category, "project asset", True
    low_parts = [part.casefold() for part in parts]
    if "packagecache" in low_parts or "library" in low_parts:
        return "Unity PackageCache (non-deployable)", "generated package cache", False
    return (parts[0] if parts else "project root", "project file outside assets", False)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with io_path(path).open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def name_value(font: TTFont, *ids: int) -> str:
    if "name" not in font:
        return ""
    records = font["name"].names
    for wanted_id in ids:
        candidates = [r for r in records if r.nameID == wanted_id]
        candidates.sort(
            key=lambda r: (
                0 if r.platformID == 3 and r.langID in (0x409, 0) else 1,
                0 if r.platformID == 0 else 1,
                r.platformID,
            )
        )
        for record in candidates:
            try:
                value = record.toUnicode(errors="replace").strip().replace("\x00", "")
            except Exception:
                continue
            if value:
                return " ".join(value.split())
    return ""


def percentage(found: set[int], wanted: set[int]) -> float:
    if not wanted:
        return 0.0
    return round(100.0 * len(found & wanted) / len(wanted), 1)


def fs_type_description(value: int | None) -> tuple[str, bool]:
    if value is None:
        return "not declared", False
    if value == 0:
        return "installable embedding", False
    labels = []
    restricted = bool(value & 0x0002)
    if restricted:
        labels.append("restricted license embedding")
    if value & 0x0004:
        labels.append("preview & print embedding")
    if value & 0x0008:
        labels.append("editable embedding")
    if value & 0x0100:
        labels.append("no subsetting")
    if value & 0x0200:
        labels.append("bitmap embedding only")
    unknown = value & ~0x030E
    if unknown:
        labels.append(f"unknown bits 0x{unknown:04X}")
    return "; ".join(labels) or f"fsType=0x{value:04X}", restricted


def local_license(path: Path, embedded_license: str, embedded_url: str) -> tuple[str, str]:
    rel = normalize_path(path)
    lower = rel.casefold()
    if lower.startswith("assets/third_party/fonts/juliett_font_0_7/"):
        return (
            "SIL Open Font License 1.1 (Reserved Font Name Juliett)",
            "assets/third_party/fonts/Juliett_Font_0_7/License.txt",
        )
    if lower.startswith("assets/third_party/fonts/"):
        return (
            "Chequered Ink All Fonts Pack commercial license (purchase/eligibility conditional)",
            "assets/third_party/fonts/License Agreement - All Fonts Pack.pdf",
        )
    exact_txt = path.with_suffix(".txt")
    prefixed_txt = path.with_name("_" + path.stem + ".txt")
    for candidate in (exact_txt, prefixed_txt):
        if candidate.exists():
            return ("adjacent font license/readme", normalize_path(candidate))
    if embedded_license or embedded_url:
        short = embedded_license[:180] + ("..." if len(embedded_license) > 180 else "")
        return (short or embedded_url, "embedded OpenType name table")
    # Find the nearest supplied license, but do not infer that it covers the font.
    current = path.parent
    for _ in range(6):
        if not current.exists() or ROOT not in current.parents and current != ROOT:
            break
        candidates = []
        try:
            candidates = [
                p
                for p in current.iterdir()
                if p.is_file()
                and any(token in p.name.casefold() for token in ("license", "licence", "ofl"))
            ]
        except OSError:
            pass
        if candidates:
            return (
                "nearby package license; font coverage not verified",
                normalize_path(sorted(candidates)[0]),
            )
        current = current.parent
    return ("no local font license identified", "")


def style_flags(font: TTFont, subfamily: str) -> tuple[bool, bool, bool]:
    low = subfamily.casefold()
    italic = any(token in low for token in ("italic", "oblique", "slanted"))
    bold = any(token in low for token in ("bold", "heavy", "black", "extrabold", "semibold"))
    condensed = any(token in low for token in ("condensed", "narrow", "compressed"))
    if "head" in font:
        italic = italic or bool(font["head"].macStyle & 0x0002)
        bold = bold or bool(font["head"].macStyle & 0x0001)
    if "OS/2" in font:
        condensed = condensed or getattr(font["OS/2"], "usWidthClass", 5) <= 3
    return italic, bold, condensed


def format_description(font: TTFont, path: Path) -> tuple[str, str]:
    flavor = getattr(font, "flavor", None)
    if flavor:
        container = flavor.upper()
    else:
        container = path.suffix.lstrip(".").upper()
    if "glyf" in font:
        outline = "TrueType glyf"
    elif "CFF2" in font:
        outline = "OpenType CFF2"
    elif "CFF " in font:
        outline = "OpenType CFF"
    else:
        outline = "unknown/bitmap"
    return container, outline


def opentype_features(font: TTFont) -> list[str]:
    tags = set()
    for table_tag in ("GSUB", "GPOS"):
        try:
            feature_list = font[table_tag].table.FeatureList
            if feature_list:
                tags.update(record.FeatureTag for record in feature_list.FeatureRecord)
        except Exception:
            continue
    return sorted(tags)


def font_row(path: Path, font: TTFont, face_index: int = 0) -> dict[str, Any]:
    family = name_value(font, 16, 1) or path.stem
    subfamily = name_value(font, 17, 2) or "Regular"
    full_name = name_value(font, 4) or f"{family} {subfamily}".strip()
    postscript = name_value(font, 6)
    manufacturer = name_value(font, 8)
    designer = name_value(font, 9)
    version = name_value(font, 5)
    copyright_text = name_value(font, 0)
    embedded_license = name_value(font, 13)
    embedded_url = name_value(font, 14)
    italic, bold, condensed = style_flags(font, subfamily)
    cmap = font.getBestCmap() or {}
    codepoints = set(cmap)
    os2 = font.get("OS/2")
    head = font.get("head")
    post = font.get("post")
    fs_type = getattr(os2, "fsType", None)
    fs_desc, restricted_embedding = fs_type_description(fs_type)
    license_status, license_source = local_license(path, embedded_license, embedded_url)
    container, outline = format_description(font, path)
    axes = []
    if "fvar" in font:
        for axis in font["fvar"].axes:
            axes.append(
                f"{axis.axisTag}:{axis.minValue:g}-{axis.defaultValue:g}-{axis.maxValue:g}"
            )
    color_tables = [tag for tag in ("COLR", "CPAL", "CBDT", "CBLC", "sbix", "SVG ") if tag in font]
    feature_tags = opentype_features(font)
    required_missing = "".join(chr(cp) for cp in REQUIRED_CODEPOINTS if cp not in codepoints)
    technical_notes = []
    category, provenance, deployable = source_category(path)
    if path.suffix.lower() in {".ttf", ".otf"}:
        technical_notes.append("direct Godot FontFile candidate")
    elif path.suffix.lower() in {".woff", ".woff2"}:
        technical_notes.append("web container; prefer supplied TTF/OTF sibling for Godot")
    else:
        technical_notes.append("collection container; extract/test individual face")
    if axes:
        technical_notes.append("variable font; requires axis/import QA")
    if color_tables:
        technical_notes.append("color font tables require render QA")
    if required_missing:
        technical_notes.append("missing required specimen characters")
    if restricted_embedding:
        technical_notes.append("OS/2 embedding restriction flag")
    if not deployable:
        technical_notes.append("non-deployable provenance; separately source/license into assets before use")
    return {
        "path": normalize_path(path),
        "folder_category": category,
        "source_provenance": provenance,
        "deployable_source": deployable,
        "file_name": path.name,
        "extension": path.suffix.lower(),
        "file_size_bytes": io_path(path).stat().st_size,
        "sha256": sha256(path),
        "face_index": face_index,
        "container_format": container,
        "outline_format": outline,
        "family": family,
        "subfamily": subfamily,
        "full_name": full_name,
        "postscript_name": postscript,
        "manufacturer": manufacturer,
        "designer": designer,
        "version": version,
        "copyright": copyright_text,
        "weight_class": getattr(os2, "usWeightClass", None),
        "width_class": getattr(os2, "usWidthClass", None),
        "italic": italic,
        "bold": bold,
        "condensed": condensed,
        "italic_angle": getattr(post, "italicAngle", None),
        "units_per_em": getattr(head, "unitsPerEm", None),
        "glyph_count": getattr(font.get("maxp"), "numGlyphs", None),
        "unicode_codepoint_count": len(codepoints),
        "required_text_coverage_pct": percentage(codepoints, set(REQUIRED_CODEPOINTS)),
        "required_missing_characters": required_missing,
        "ascii_printable_coverage_pct": percentage(codepoints, ASCII_PRINTABLE),
        "latin_1_coverage_pct": percentage(codepoints, LATIN_1),
        "greek_coverage_pct": percentage(codepoints, GREEK),
        "cyrillic_coverage_pct": percentage(codepoints, CYRILLIC),
        "ui_punctuation_coverage_pct": percentage(codepoints, UI_PUNCT),
        "variable_axes": "; ".join(axes),
        "color_font_tables": "; ".join(color_tables),
        "opentype_features": "; ".join(feature_tags),
        "has_tabular_numerals_tnum": "tnum" in feature_tags,
        "has_slashed_zero_zero": "zero" in feature_tags,
        "fs_type": fs_type,
        "embedding_permissions": fs_desc,
        "embedded_license": embedded_license,
        "embedded_license_url": embedded_url,
        "license_status": license_status,
        "license_source": license_source,
        "godot_readiness": "; ".join(technical_notes),
        "parse_status": "ok",
        "parse_error": "",
    }


def error_row(path: Path, error: Exception) -> dict[str, Any]:
    category, provenance, deployable = source_category(path)
    license_status, license_source = local_license(path, "", "")
    return {
        "path": normalize_path(path),
        "folder_category": category,
        "source_provenance": provenance,
        "deployable_source": deployable,
        "file_name": path.name,
        "extension": path.suffix.lower(),
        "file_size_bytes": io_path(path).stat().st_size if io_path(path).exists() else None,
        "sha256": sha256(path) if io_path(path).exists() else "",
        "face_index": 0,
        "family": path.stem,
        "subfamily": "unknown",
        "full_name": path.stem,
        "license_status": license_status,
        "license_source": license_source,
        "godot_readiness": "reject until repaired/replaced",
        "parse_status": "error",
        "parse_error": f"{type(error).__name__}: {error}",
    }


def inspect_file(path: Path) -> list[dict[str, Any]]:
    rows = []
    try:
        if path.suffix.lower() in {".ttc", ".otc"}:
            collection = TTCollection(str(io_path(path)), lazy=False)
            for index, font in enumerate(collection.fonts):
                rows.append(font_row(path, font, index))
                font.close()
        else:
            font = TTFont(str(io_path(path)), lazy=False, recalcBBoxes=False, recalcTimestamp=False)
            rows.append(font_row(path, font, 0))
            font.close()
    except Exception as exc:
        rows.append(error_row(path, exc))
    return rows


def write_csv(path: Path, rows: list[dict[str, Any]]) -> None:
    all_fields = []
    seen = set()
    for row in rows:
        for key in row:
            if key not in seen:
                seen.add(key)
                all_fields.append(key)
    with path.open("w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=all_fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def family_rows(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    grouped: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        grouped[row.get("family", "unknown")].append(row)
    output = []
    for family, members in grouped.items():
        good = [row for row in members if row.get("parse_status") == "ok"]
        styles = sorted({str(row.get("subfamily", "")) for row in members})
        paths = sorted({str(row.get("path", "")) for row in members})
        output.append(
            {
                "family": family,
                "faces": len(members),
                "styles": "; ".join(styles),
                "weights": "; ".join(
                    str(v) for v in sorted({r.get("weight_class") for r in good if r.get("weight_class")})
                ),
                "has_italic_or_oblique": any(r.get("italic") for r in good),
                "has_condensed_face": any(r.get("condensed") for r in good),
                "best_required_coverage_pct": max(
                    [float(r.get("required_text_coverage_pct", 0)) for r in good] or [0]
                ),
                "best_ascii_coverage_pct": max(
                    [float(r.get("ascii_printable_coverage_pct", 0)) for r in good] or [0]
                ),
                "license_statuses": " | ".join(sorted({str(r.get("license_status", "")) for r in members})),
                "formats": "; ".join(sorted({str(r.get("container_format", "")) for r in good})),
                "paths": " | ".join(paths),
                "parse_failures": sum(r.get("parse_status") != "ok" for r in members),
            }
        )
    return sorted(output, key=lambda r: r["family"].casefold())


def write_summary(rows: list[dict[str, Any]], families: list[dict[str, Any]]) -> None:
    good = [row for row in rows if row.get("parse_status") == "ok"]
    bad = [row for row in rows if row.get("parse_status") != "ok"]
    hashes = Counter(row.get("sha256", "") for row in rows)
    exact_duplicate_files = sum(count - 1 for count in hashes.values() if count > 1)
    formats = Counter(row.get("container_format", row.get("extension", "")) for row in rows)
    categories = Counter(row.get("folder_category", "") for row in rows)
    license_counts = Counter(row.get("license_status", "") for row in rows)
    missing_required = [r for r in good if float(r.get("required_text_coverage_pct", 0)) < 100]
    restricted = [r for r in good if "restricted license" in str(r.get("embedding_permissions", ""))]
    variable = [r for r in good if r.get("variable_axes")]
    content = [
        "# Automated font inventory summary",
        "",
        f"- Font files/faces indexed: **{len(rows)}**",
        f"- Successfully parsed: **{len(good)}**",
        f"- Parse failures: **{len(bad)}**",
        f"- Internal family names: **{len(families)}**",
        f"- Exact duplicate files beyond first copy: **{exact_duplicate_files}**",
        f"- Faces missing at least one required specimen character: **{len(missing_required)}**",
        f"- Variable-font faces: **{len(variable)}**",
        f"- Faces with OS/2 restricted-embedding bit: **{len(restricted)}**",
        "",
        "## Formats",
        "",
    ]
    content.extend(f"- {key or '(unknown)'}: {value}" for key, value in sorted(formats.items()))
    content.extend(["", "## Source categories", ""])
    content.extend(f"- {key or '(unknown)'}: {value}" for key, value in sorted(categories.items()))
    content.extend(["", "## License signals", ""])
    content.extend(f"- {key or '(unknown)'}: {value}" for key, value in license_counts.most_common())
    if bad:
        content.extend(["", "## Parse failures", ""])
        content.extend(f"- `{row['path']}` - {row['parse_error']}" for row in bad)
    (INVENTORY_DIR / "inventory_summary.md").write_text("\n".join(content) + "\n", encoding="utf-8")


def inventory() -> list[dict[str, Any]]:
    INVENTORY_DIR.mkdir(parents=True, exist_ok=True)
    paths = discover_fonts()
    rows = []
    for index, path in enumerate(paths, 1):
        if index % 100 == 0:
            print(f"inspected {index}/{len(paths)}", file=sys.stderr)
        rows.extend(inspect_file(path))
    families = family_rows(rows)
    write_csv(INVENTORY_DIR / "font_inventory.csv", rows)
    write_csv(INVENTORY_DIR / "family_inventory.csv", families)
    (INVENTORY_DIR / "font_inventory.json").write_text(
        json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    write_summary(rows, families)
    return rows


def load_inventory() -> list[dict[str, Any]]:
    path = INVENTORY_DIR / "font_inventory.json"
    if not path.exists():
        return inventory()
    return json.loads(path.read_text(encoding="utf-8"))


def font_for_render(
    path: Path, size: int, variation_axes: list[float] | None = None
) -> ImageFont.FreeTypeFont:
    font = ImageFont.truetype(str(io_path(path)), size=size, layout_engine=ImageFont.Layout.BASIC)
    if variation_axes:
        font.set_variation_by_axes(variation_axes)
    return font


def fit_font(
    path: Path,
    text: str,
    max_size: int,
    max_width: int,
    min_size: int = 10,
    variation_axes: list[float] | None = None,
):
    for size in range(max_size, min_size - 1, -1):
        font = font_for_render(path, size, variation_axes)
        box = font.getbbox(text)
        if box[2] - box[0] <= max_width:
            return font
    return font_for_render(path, min_size, variation_axes)


def render_contact_sheets(rows: list[dict[str, Any]], page_size: int = 24) -> None:
    CONTACT_DIR.mkdir(parents=True, exist_ok=True)
    # One representative directly renderable TTF/OTF face per family+subfamily.
    representatives = {}
    for row in rows:
        if row.get("parse_status") != "ok" or row.get("extension") not in {".ttf", ".otf"}:
            continue
        key = (row.get("folder_category", ""), row.get("family", ""), row.get("subfamily", ""))
        representatives.setdefault(key, row)
    by_category: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in representatives.values():
        by_category[row.get("folder_category", "unknown")].append(row)
    bg = "#0B1320"
    panel = "#111F2F"
    cyan = "#00F5FF"
    aqua = "#B3F2E6"
    cream = "#F4EFE6"
    taupe = "#8B7B6B"
    fallback = ImageFont.load_default()
    for category, items in sorted(by_category.items()):
        items.sort(key=lambda r: (r.get("family", "").casefold(), r.get("subfamily", "").casefold()))
        safe_category = "".join(ch if ch.isalnum() else "_" for ch in category).strip("_") or "unknown"
        for page_index in range(0, len(items), page_size):
            page = items[page_index : page_index + page_size]
            width, row_height = 1800, 138
            height = 88 + row_height * len(page) + 28
            image = Image.new("RGB", (width, height), bg)
            draw = ImageDraw.Draw(image)
            draw.text((36, 24), f"24HR LIVE FONT AUDIT - {category}", fill=cyan, font=fallback)
            draw.text((36, 48), f"Representative faces {page_index + 1}-{page_index + len(page)} of {len(items)}", fill=aqua, font=fallback)
            for local_index, row in enumerate(page):
                y = 82 + local_index * row_height
                draw.rounded_rectangle((24, y, width - 24, y + row_height - 10), radius=8, fill=panel)
                path = ROOT / row["path"]
                label = f"{page_index + local_index + 1:03d}  {row['family']} / {row['subfamily']}  [{row['extension']}]"
                draw.text((42, y + 10), label, fill=taupe, font=fallback)
                try:
                    logo_font = fit_font(path, "24HR LIVE", 48, 520)
                    ui_font = fit_font(path, "VIEWERS 3,609  |  Chat is getting weird", 27, 960)
                    draw.text((42, y + 40), "24HR LIVE", fill=cyan, font=logo_font)
                    draw.text((690, y + 45), "VIEWERS 3,609  |  Chat is getting weird", fill=cream, font=ui_font)
                    draw.text((690, y + 87), "[E] INTERACT  •  DONATION +$20", fill=aqua, font=ui_font)
                except Exception as exc:
                    draw.text((42, y + 56), f"RENDER ERROR: {type(exc).__name__}: {exc}", fill="#FF7A8A", font=fallback)
            number = page_index // page_size + 1
            image.save(CONTACT_DIR / f"{safe_category}_{number:02d}.png", optimize=True)


def render_specimen(
    filename: str,
    display_path: Path,
    ui_path: Path,
    accent_path: Path | None,
    title: str,
    display_axes: list[float] | None = None,
    ui_axes: list[float] | None = None,
    accent_axes: list[float] | None = None,
    hollow_logo: bool = False,
) -> None:
    SPECIMEN_DIR.mkdir(parents=True, exist_ok=True)
    width, height = 1600, 1800
    image = Image.new("RGB", (width, height), "#0B1320")
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((48, 42, width - 48, height - 48), radius=28, fill="#0E1B2A", outline="#008B8B", width=3)
    draw.text((82, 70), title, fill="#7EE9D7", font=font_for_render(ui_path, 24, ui_axes))
    logo = fit_font(display_path, REQUIRED_LINES[0], 170, width - 180, 40, display_axes)
    if hollow_logo:
        draw.text(
            (82, 132),
            REQUIRED_LINES[0],
            fill="#0E1B2A",
            font=logo,
            stroke_width=5,
            stroke_fill="#00F5FF",
        )
    else:
        draw.text((82, 132), REQUIRED_LINES[0], fill="#00F5FF", font=logo, stroke_width=1, stroke_fill="#00F5FF")
    subtitle = fit_font(ui_path, REQUIRED_LINES[1], 46, width - 180, 18, ui_axes)
    draw.text((88, 338), REQUIRED_LINES[1], fill="#F4EFE6", font=subtitle)
    draw.line((82, 412, width - 82, 412), fill="#008B8B", width=2)
    y = 458
    for index, line in enumerate(REQUIRED_LINES[2:]):
        if index in (0, 1, 2, 3, 4, 6):
            font_path = ui_path
        else:
            font_path = accent_path or ui_path
        size = 64 if index in (0, 2, 3, 4) else 52
        axes = accent_axes if font_path == accent_path else ui_axes
        font = fit_font(font_path, line, size, width - 230, 22, axes)
        if line == "LIVE CHAT":
            draw.rounded_rectangle((82, y - 14, width - 82, y + 90), radius=18, fill="#132838", outline="#008B8B", width=2)
        if line == "DONATION +$20":
            draw.rounded_rectangle((82, y - 14, width - 82, y + 90), radius=18, fill="#17312D", outline="#7EE9D7", width=2)
        color = "#00F5FF" if line in ("LIVE CHAT", "[E] INTERACT") else "#F4EFE6"
        if line == "DONATION +$20":
            color = "#7EE9D7"
        draw.text((116, y), line, fill=color, font=font)
        y += 128
    footer = f"DISPLAY: {display_path.stem}   UI: {ui_path.stem}"
    if accent_path:
        footer += f"   ACCENT: {accent_path.stem}"
    footer_font = fit_font(ui_path, footer, 22, width - 164, 11, ui_axes)
    draw.text((82, height - 108), footer, fill="#8B7B6B", font=footer_font)
    image.save(SPECIMEN_DIR / filename, optimize=True)


def render_named_specimens(spec_path: Path) -> None:
    specs = json.loads(spec_path.read_text(encoding="utf-8"))
    for item in specs:
        render_specimen(
            item["filename"],
            ROOT / item["display_path"],
            ROOT / item["ui_path"],
            ROOT / item["accent_path"] if item.get("accent_path") else None,
            item["title"],
            item.get("display_axes"),
            item.get("ui_axes"),
            item.get("accent_axes"),
            bool(item.get("hollow_logo", False)),
        )


def list_category(rows: list[dict[str, Any]], category: str) -> None:
    representatives = {}
    for row in rows:
        if row.get("parse_status") != "ok" or row.get("extension") not in {".ttf", ".otf"}:
            continue
        key = (row.get("folder_category", ""), row.get("family", ""), row.get("subfamily", ""))
        representatives.setdefault(key, row)
    items = [row for key, row in representatives.items() if key[0] == category]
    items.sort(key=lambda row: (row.get("family", "").casefold(), row.get("subfamily", "").casefold()))
    for index, row in enumerate(items, 1):
        print(f"{index:03d} | {row['family']} | {row['subfamily']} | {row['file_name']}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("command", choices=("inventory", "contacts", "specimens", "list", "all"))
    parser.add_argument("--spec-file", type=Path)
    parser.add_argument("--page-size", type=int, default=24)
    parser.add_argument("--category")
    args = parser.parse_args()
    if args.command in ("inventory", "all"):
        rows = inventory()
    else:
        rows = load_inventory()
    if args.command in ("contacts", "all"):
        render_contact_sheets(rows, page_size=args.page_size)
    if args.command == "list":
        if not args.category:
            raise SystemExit("--category is required for list")
        list_category(rows, args.category)
    if args.command == "specimens" or (args.command == "all" and args.spec_file):
        if not args.spec_file:
            raise SystemExit("--spec-file is required for specimens")
        render_named_specimens(args.spec_file)


if __name__ == "__main__":
    main()
