from __future__ import annotations

import csv
import math
import os
import re
import textwrap
import zipfile
from collections import Counter, defaultdict
from pathlib import Path
from typing import Iterable

from PIL import Image, ImageDraw, ImageFont, ImageOps


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets" / "third_party" / "gui, icons, and buttons"
OUT = ROOT / "audit" / "gui_audit"

RASTER_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".bmp", ".gif"}
VECTOR_EXTS = {".svg", ".eps", ".ai"}
LAYERED_EXTS = {".psd", ".psb"}
GODOT_EXTS = {".tres", ".tscn", ".gd", ".gdshader", ".godot", ".res", ".scn"}
IMAGE_EXTS = RASTER_EXTS | {".psd"}

PALETTE = {
    "navy": (11, 19, 32),
    "navy2": (15, 29, 43),
    "teal": (0, 139, 139),
    "cyan": (0, 245, 255),
    "seafoam": (126, 233, 215),
    "aqua": (179, 242, 230),
    "cream": (244, 239, 230),
    "taupe": (139, 123, 107),
    "green": (46, 125, 50),
    "muted": (139, 158, 173),
    "danger": (255, 108, 112),
    "gold": (255, 195, 95),
}


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = (
        [Path(os.environ.get("WINDIR", "C:/Windows")) / "Fonts" / "arialbd.ttf"]
        if bold
        else [Path(os.environ.get("WINDIR", "C:/Windows")) / "Fonts" / "arial.ttf"]
    )
    candidates += [Path("DejaVuSans-Bold.ttf") if bold else Path("DejaVuSans.ttf")]
    for candidate in candidates:
        try:
            return ImageFont.truetype(str(candidate), size=size)
        except OSError:
            continue
    return ImageFont.load_default()


FONTS = {
    "title": font(34, True),
    "h2": font(23, True),
    "body": font(18),
    "small": font(14),
    "tiny": font(12),
    "score": font(30, True),
}


def top_kit(rel: Path) -> str:
    return rel.parts[0] if rel.parts else "[root]"


def classify_component(rel: Path) -> str:
    parts = list(rel.parts)
    if not parts:
        return "[root]"
    kit = parts[0]
    low = [p.lower() for p in parts]

    if len(parts) == 1:
        return "archive or root file"
    if kit.lower().startswith("128"):
        return "unlabeled 128px icon subset"
    if kit == "Sci Fi Game UI":
        if "hud collection (additioal content)" in low:
            idx = low.index("hud collection (additioal content)")
            return "HUD collection / " + (parts[idx + 1] if len(parts) > idx + 2 else "root")
        if "600 minimal icons" in low:
            idx = low.index("600 minimal icons")
            return "embedded Minimal icons / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 5)])
        if "ui" in low:
            idx = low.index("ui")
            return "UI / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 3)])
        return "source/vector or vendor info"
    if kit == "Sci Fi Game UI FREE":
        return " / ".join(parts[1 : min(len(parts) - 1, 4)]) or "root"
    if kit == "Game UI collection":
        try:
            idx = low.index("png")
            return "PNG / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 4)])
        except ValueError:
            return "editable source / " + (parts[2] if len(parts) > 3 else "root")
    if kit == "Mobile Game UI maker kit":
        if "png files" in low:
            idx = low.index("png files")
            return "PNG / " + (parts[idx + 1] if len(parts) > idx + 2 else "root")
        if "icon collection" in low:
            return "embedded icon collection"
        return "layered screen source"
    if kit in {"Minimal icons", "Icon collectoin outline style"}:
        anchors = ["png light", "png and psd - dark", "png files", "eps - ai - svg", "svg"]
        for anchor in anchors:
            if anchor in low:
                idx = low.index(anchor)
                return anchor + " / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 4)])
        return "editable source or vendor info"
    if kit in {"Icon collectoin FREE VERSION", "FREE"}:
        return "free icon subset / " + " / ".join(parts[1 : min(len(parts) - 1, 5)])
    if kit in {"kenney_game-icons", "kenney_game-icons-expansion", "kenney_ranks-pack"}:
        return " / ".join(parts[1 : min(len(parts) - 1, 5)]) or "root"
    if kit == "audacious-assets-glassmorphism-project-files":
        if ".godot" in low:
            return "generated Godot cache (exclude)"
        if "glassmorphism" in low:
            idx = low.index("glassmorphism")
            return "Glassmorphism / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 4)])
        if "assets" in low:
            idx = low.index("assets")
            return "Assets / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 4)])
        if "scenes" in low:
            idx = low.index("scenes")
            return "Scenes / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 4)])
        return "project source"
    if kit == "dmochas_trivia_template-1.0-pc":
        if "renpy" in low or "lib" in low:
            return "bundled Ren'Py engine/runtime (exclude)"
        if "gui" in low:
            idx = low.index("gui")
            return "template GUI / " + " / ".join(parts[idx + 1 : min(len(parts) - 1, idx + 4)])
        return "template game/runtime"
    return " / ".join(parts[1:-1]) or "root"


def cache_or_runtime(rel: Path) -> str:
    low = [p.lower() for p in rel.parts]
    ext = rel.suffix.lower()
    if ".godot" in low:
        return "generated Godot cache"
    if "renpy" in low or "lib" in low:
        return "bundled Ren'Py runtime"
    if ext in {".pyo", ".pyc", ".rpyc", ".rpymc", ".dll", ".exe", ".so", ".bin", ".cache", ".md5", ".ctex", ".import", ".tmp"}:
        return "generated/binary/runtime"
    if ext == ".zip":
        return "archive duplicate/package"
    return "source asset"


def alpha_declaration(im: Image.Image) -> str:
    if "A" in im.getbands() or "transparency" in im.info:
        return "declared"
    return "none"


def inspect_file(path: Path, rel: Path) -> dict[str, object]:
    stat = path.stat()
    ext = path.suffix.lower() or "[none]"
    row: dict[str, object] = {
        "path": rel.as_posix(),
        "kit": top_kit(rel),
        "component": classify_component(rel),
        "extension": ext,
        "bytes": stat.st_size,
        "kind": (
            "raster"
            if ext in RASTER_EXTS
            else "vector"
            if ext in VECTOR_EXTS
            else "layered"
            if ext in LAYERED_EXTS
            else "godot-native"
            if ext in GODOT_EXTS
            else "archive"
            if ext == ".zip"
            else "other"
        ),
        "width": "",
        "height": "",
        "mode": "",
        "alpha": "",
        "format": ext.lstrip("."),
        "path_length": len(str(path.resolve())),
        "long_path_risk": "yes" if len(str(path.resolve())) >= 260 else "no",
        "source_status": cache_or_runtime(rel),
        "error": "",
    }
    if ext in IMAGE_EXTS:
        try:
            with Image.open(path) as im:
                row["width"], row["height"] = im.size
                row["mode"] = im.mode
                row["alpha"] = alpha_declaration(im)
                row["format"] = im.format or row["format"]
        except Exception as exc:  # damaged/source-format edge cases belong in inventory
            row["error"] = f"{type(exc).__name__}: {exc}"
    elif ext == ".svg":
        try:
            data = path.read_text(encoding="utf-8", errors="replace")[:10000]
            viewbox = re.search(r"viewBox\s*=\s*['\"]([^'\"]+)", data, re.I)
            width = re.search(r"\bwidth\s*=\s*['\"]([0-9.]+)", data, re.I)
            height = re.search(r"\bheight\s*=\s*['\"]([0-9.]+)", data, re.I)
            if width and height:
                row["width"], row["height"] = width.group(1), height.group(1)
            elif viewbox:
                nums = re.findall(r"[-+]?\d*\.?\d+", viewbox.group(1))
                if len(nums) >= 4:
                    row["width"], row["height"] = nums[2], nums[3]
            row["alpha"] = "native/vector"
            row["mode"] = "vector"
        except Exception as exc:
            row["error"] = f"{type(exc).__name__}: {exc}"
    return row


def write_csv(path: Path, rows: Iterable[dict[str, object]], fields: list[str]) -> None:
    with path.open("w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def numeric(value: object) -> int:
    try:
        return int(value)
    except (TypeError, ValueError):
        return 0


def aggregate(rows: list[dict[str, object]]) -> tuple[list[dict[str, object]], list[dict[str, object]]]:
    kits: dict[str, list[dict[str, object]]] = defaultdict(list)
    components: dict[tuple[str, str], list[dict[str, object]]] = defaultdict(list)
    for row in rows:
        kits[str(row["kit"])].append(row)
        components[(str(row["kit"]), str(row["component"]))].append(row)

    kit_rows: list[dict[str, object]] = []
    for kit, items in sorted(kits.items(), key=lambda item: item[0].lower()):
        exts = Counter(str(i["extension"]) for i in items)
        kinds = Counter(str(i["kind"]) for i in items)
        kit_rows.append(
            {
                "kit": kit,
                "files": len(items),
                "components": len({str(i["component"]) for i in items}),
                "mib": round(sum(numeric(i["bytes"]) for i in items) / 1024 / 1024, 2),
                "raster": kinds["raster"],
                "vector": kinds["vector"],
                "layered": kinds["layered"],
                "godot_native": kinds["godot-native"],
                "archives": kinds["archive"],
                "long_paths": sum(i["long_path_risk"] == "yes" for i in items),
                "formats": "; ".join(f"{k}:{v}" for k, v in sorted(exts.items())),
            }
        )

    component_rows: list[dict[str, object]] = []
    for (kit, component), items in sorted(components.items(), key=lambda item: (item[0][0].lower(), item[0][1].lower())):
        exts = Counter(str(i["extension"]) for i in items)
        dims = Counter(
            f"{i['width']}x{i['height']}"
            for i in items
            if i.get("width") not in {"", None} and i.get("height") not in {"", None}
        )
        kinds = Counter(str(i["kind"]) for i in items)
        paths = [Path(str(i["path"])) for i in items]
        try:
            source_path = Path(os.path.commonpath([str(p) for p in paths])).as_posix()
        except ValueError:
            source_path = kit
        component_rows.append(
            {
                "kit": kit,
                "component": component,
                "source_path": source_path,
                "files": len(items),
                "mib": round(sum(numeric(i["bytes"]) for i in items) / 1024 / 1024, 2),
                "raster": kinds["raster"],
                "vector": kinds["vector"],
                "layered": kinds["layered"],
                "godot_native": kinds["godot-native"],
                "declared_alpha": sum(i["alpha"] == "declared" for i in items),
                "long_paths": sum(i["long_path_risk"] == "yes" for i in items),
                "formats": "; ".join(f"{k}:{v}" for k, v in sorted(exts.items())),
                "dimensions": "; ".join(f"{k} ({v})" for k, v in dims.most_common(10)),
            }
        )
    return kit_rows, component_rows


def archive_rows() -> list[dict[str, object]]:
    rows: list[dict[str, object]] = []
    for path in sorted(SOURCE.glob("*.zip"), key=lambda p: p.name.lower()):
        try:
            with zipfile.ZipFile(path) as zf:
                entries = [i for i in zf.infolist() if not i.is_dir()]
                roots = sorted({Path(i.filename.replace("\\", "/")).parts[0] for i in entries if i.filename})
                unpacked_guess = (SOURCE / path.stem).exists()
                rows.append(
                    {
                        "archive": path.name,
                        "entries": len(entries),
                        "compressed_mib": round(path.stat().st_size / 1024 / 1024, 2),
                        "uncompressed_mib": round(sum(i.file_size for i in entries) / 1024 / 1024, 2),
                        "top_roots": "; ".join(roots[:12]),
                        "matching_unpacked_folder": "yes" if unpacked_guess else "no",
                        "status": "packaging duplicate; do not import into Godot",
                    }
                )
        except Exception as exc:
            rows.append(
                {
                    "archive": path.name,
                    "entries": "",
                    "compressed_mib": round(path.stat().st_size / 1024 / 1024, 2),
                    "uncompressed_mib": "",
                    "top_roots": "",
                    "matching_unpacked_folder": "unknown",
                    "status": f"archive read error: {type(exc).__name__}: {exc}",
                }
            )
    return rows


def safe_open(path: Path) -> Image.Image | None:
    try:
        with Image.open(path) as im:
            return im.convert("RGBA")
    except Exception:
        return None


def checker(size: tuple[int, int], dark: tuple[int, int, int] = PALETTE["navy2"]) -> Image.Image:
    w, h = size
    result = Image.new("RGB", size, dark)
    draw = ImageDraw.Draw(result)
    alt = tuple(min(255, c + 10) for c in dark)
    step = 18
    for y in range(0, h, step):
        for x in range(0, w, step):
            if (x // step + y // step) % 2:
                draw.rectangle((x, y, min(w, x + step), min(h, y + step)), fill=alt)
    return result


def wrap_label(text: str, width: int = 42) -> list[str]:
    return textwrap.wrap(text.replace("\\", "/"), width=width, break_long_words=True, max_lines=3, placeholder="…")


def contact_sheet(title: str, entries: list[tuple[str, Path]], output: Path, cols: int = 3, cell: tuple[int, int] = (480, 330)) -> None:
    cw, ch = cell
    rows = math.ceil(len(entries) / cols)
    sheet = Image.new("RGB", (cols * cw + 48, rows * ch + 104), PALETTE["navy"])
    draw = ImageDraw.Draw(sheet)
    draw.text((28, 24), title, font=FONTS["title"], fill=PALETTE["cream"])
    draw.text((30, 66), "Audit preview only — no production assets modified", font=FONTS["small"], fill=PALETTE["muted"])
    for idx, (label, path) in enumerate(entries):
        x = 24 + (idx % cols) * cw
        y = 94 + (idx // cols) * ch
        draw.rounded_rectangle((x + 4, y + 4, x + cw - 10, y + ch - 10), radius=10, fill=PALETTE["navy2"], outline=(39, 72, 88), width=1)
        preview_box = (x + 16, y + 16, x + cw - 22, y + ch - 78)
        pw, ph = preview_box[2] - preview_box[0], preview_box[3] - preview_box[1]
        bg = checker((pw, ph))
        im = safe_open(path)
        if im is not None:
            thumb = ImageOps.contain(im, (pw - 16, ph - 16), method=Image.Resampling.LANCZOS)
            bg.paste(thumb, ((pw - thumb.width) // 2, (ph - thumb.height) // 2), thumb)
        else:
            d = ImageDraw.Draw(bg)
            d.text((18, 18), "Preview unavailable", font=FONTS["body"], fill=PALETTE["danger"])
        sheet.paste(bg, (preview_box[0], preview_box[1]))
        lines = wrap_label(label)
        for line_idx, line in enumerate(lines):
            draw.text((x + 18, y + ch - 68 + line_idx * 17), line, font=FONTS["tiny"], fill=PALETTE["aqua"] if line_idx == 0 else PALETTE["muted"])
    sheet.save(output, optimize=True)


def make_glass_style_reference(output: Path) -> None:
    w, h = 1540, 760
    im = Image.new("RGB", (w, h), PALETTE["navy"])
    draw = ImageDraw.Draw(im)
    draw.text((42, 30), "Glassmorphism source: useful geometry, restrained treatment", font=FONTS["title"], fill=PALETTE["cream"])
    draw.text((44, 75), "Rendered from documented StyleBoxFlat values; Coastal Teal recolor shown as an audit variant.", font=FONTS["body"], fill=PALETTE["muted"])
    variants = [
        ("SOURCE 16% WHITE", (255, 255, 255, 40), (255, 255, 255, 135), 8),
        ("COASTAL PANEL", (11, 19, 32, 230), (126, 233, 215, 125), 8),
        ("ALERT / DONATION", (11, 19, 32, 242), (0, 245, 255, 220), 8),
    ]
    for i, (name, fill, outline, radius) in enumerate(variants):
        x = 40 + i * 500
        y = 130
        panel = Image.new("RGBA", (455, 510), (0, 0, 0, 0))
        pd = ImageDraw.Draw(panel)
        pd.rounded_rectangle((2, 2, 452, 507), radius=radius, fill=fill, outline=outline, width=2)
        if i == 0:
            pd.text((24, 24), "SOURCE STYLE", font=FONTS["h2"], fill=PALETTE["cream"])
            pd.text((24, 70), "White alpha fill\n1 px white border\n8 px corner radius", font=FONTS["body"], fill=PALETTE["cream"], spacing=8)
        elif i == 1:
            pd.rectangle((2, 2, 9, 507), fill=PALETTE["teal"] + (255,))
            pd.text((24, 24), "LIVE CHAT", font=FONTS["h2"], fill=PALETTE["seafoam"])
            for yy, user, msg, color in [
                (86, "pixel_prawn", "Chat is getting weird", PALETTE["cyan"]),
                (146, "cozycryptid", "couch angle is elite", PALETTE["seafoam"]),
                (206, "mod_mara", "Keep it civil, chat.", PALETTE["gold"]),
            ]:
                pd.text((24, yy), user, font=FONTS["small"], fill=color)
                pd.text((24, yy + 22), msg, font=FONTS["body"], fill=PALETTE["cream"])
            pd.rounded_rectangle((24, 382, 420, 468), radius=7, fill=(0, 139, 139, 70), outline=(126, 233, 215, 100), width=1)
            pd.text((42, 399), "VIEWERS 3,609     HYPE 100", font=FONTS["body"], fill=PALETTE["aqua"])
            pd.text((42, 433), "MOOD: FERAL", font=FONTS["small"], fill=PALETTE["gold"])
        else:
            pd.rectangle((2, 2, 9, 507), fill=PALETTE["cyan"] + (255,))
            pd.text((24, 24), "DONATION  +$20", font=FONTS["h2"], fill=PALETTE["cyan"])
            pd.text((24, 75), "ocean_lorekeeper", font=FONTS["small"], fill=PALETTE["seafoam"])
            pd.text((24, 106), "Show us what is behind\nthe locked closet.", font=FONTS["body"], fill=PALETTE["cream"], spacing=8)
            pd.rounded_rectangle((24, 220, 420, 316), radius=7, fill=(244, 239, 230, 15), outline=(244, 239, 230, 60), width=1)
            pd.text((42, 237), "MOD DECISION", font=FONTS["small"], fill=PALETTE["gold"])
            pd.text((42, 271), "ALLOW     DISMISS", font=FONTS["body"], fill=PALETTE["cream"])
            pd.rounded_rectangle((88, 400, 366, 462), radius=20, fill=(255, 255, 255, 22), outline=(255, 255, 255, 80), width=1)
            pd.text((130, 417), "[E] INTERACT", font=FONTS["body"], fill=PALETTE["cream"])
        im.paste(panel, (x, y), panel)
        draw.text((x + 2, 662), name, font=FONTS["h2"], fill=PALETTE["aqua"])
    draw.text((44, 712), "Source: audacious-assets-glassmorphism-project-files/.../CommonStyleBoxes + Theme resources", font=FONTS["small"], fill=PALETTE["muted"])
    im.save(output, optimize=True)


def make_variant_board(output: Path, assets: dict[str, Path]) -> None:
    w, h = 1800, 980
    im = Image.new("RGB", (w, h), PALETTE["navy"])
    draw = ImageDraw.Draw(im)
    draw.text((42, 28), "GUI asset reuse comparison", font=FONTS["title"], fill=PALETTE["cream"])
    draw.text((44, 72), "Same functional content; three asset directions. Audit mockup only.", font=FONTS["body"], fill=PALETTE["muted"])
    cols = [
        ("A — GLASS STYLEBOX", "89/100", "Recommended geometry", PALETTE["seafoam"]),
        ("B — SCI-FI RASTER", "70/100", "Selective fragments only", PALETTE["cyan"]),
        ("C — MOBILE BEVEL", "61/100", "Discard", PALETTE["danger"]),
    ]
    for i, (name, score, verdict, accent) in enumerate(cols):
        x = 36 + i * 590
        y = 120
        draw.rounded_rectangle((x, y, x + 555, 930), radius=12, fill=PALETTE["navy2"], outline=accent, width=2)
        draw.text((x + 24, y + 22), name, font=FONTS["h2"], fill=accent)
        draw.text((x + 24, y + 58), verdict, font=FONTS["small"], fill=PALETTE["muted"])
        draw.text((x + 430, y + 18), score, font=FONTS["score"], fill=accent)
        area = (x + 20, y + 100, x + 535, y + 570)
        if i == 0:
            draw.rounded_rectangle(area, radius=8, fill=(13, 27, 40), outline=(126, 233, 215), width=1)
            draw.rectangle((area[0], area[1], area[0] + 6, area[3]), fill=PALETTE["teal"])
        else:
            source = safe_open(assets["scifi"] if i == 1 else assets["mobile"])
            if source:
                thumb = ImageOps.fit(source, (area[2] - area[0], area[3] - area[1]), method=Image.Resampling.LANCZOS)
                im.paste(thumb.convert("RGB"), (area[0], area[1]))
                veil = Image.new("RGBA", thumb.size, (0, 0, 0, 95 if i == 1 else 70))
                im.paste(veil, (area[0], area[1]), veil)
        draw.text((x + 42, y + 122), "LIVE CHAT", font=FONTS["h2"], fill=accent)
        draw.text((x + 42, y + 174), "pixel_prawn", font=FONTS["small"], fill=PALETTE["seafoam"])
        draw.text((x + 42, y + 200), "Chat is getting weird", font=FONTS["body"], fill=PALETTE["cream"])
        draw.text((x + 42, y + 252), "mod_mara", font=FONTS["small"], fill=PALETTE["gold"])
        draw.text((x + 42, y + 278), "Keep it civil, chat.", font=FONTS["body"], fill=PALETTE["cream"])
        draw.text((x + 42, y + 348), "DONATION +$20", font=FONTS["h2"], fill=accent)
        draw.text((x + 42, y + 398), "VIEWERS 3,609    HYPE 100", font=FONTS["body"], fill=PALETTE["cream"])
        draw.rounded_rectangle((x + 84, y + 606, x + 470, y + 678), radius=20 if i == 0 else 4, fill=(24, 46, 59), outline=accent, width=2)
        draw.text((x + 186, y + 627), "[E] INTERACT", font=FONTS["body"], fill=PALETTE["cream"])
        notes = [
            "Responsive; restrained; typography-led;\nrecolor without raster artifacts.",
            "Strong hierarchy fragments, but fixed-size,\ngeneric sci-fi and glow-heavy if used broadly.",
            "Readable fill, but inset bevel looks dated;\nweak identity and no local license evidence.",
        ][i]
        draw.multiline_text((x + 24, y + 720), notes, font=FONTS["small"], fill=PALETTE["muted"], spacing=7)
    draw.text((44, 947), "Scores use: readability 25, hierarchy 20, brand 15, type 10, effort 10, scale 10, originality 5, readiness 5.", font=FONTS["small"], fill=PALETTE["muted"])
    im.save(output, optimize=True)


def build_contact_sheets() -> None:
    p = SOURCE
    kit_previews = [
        ("Sci Fi Game UI / Blue 1 / Elements 1 / Elements 1 copy.jpg", p / "Sci Fi Game UI" / "UI" / "Blue 1" / "Elements 1" / "Elements 1 copy.jpg"),
        ("Sci Fi Game UI / Blue 1 / Dialog / Untitled-1 copy.jpg", p / "Sci Fi Game UI" / "UI" / "Blue 1" / "Dialog" / "Untitled-1 copy.jpg"),
        ("Sci Fi Game UI / Blue 1 / Pause / pause main copy.jpg", p / "Sci Fi Game UI" / "UI" / "Blue 1" / "Pause" / "pause main copy.jpg"),
        ("Sci Fi Game UI FREE / PAUSE MENU / PAUSE MENU.jpg", p / "Sci Fi Game UI FREE" / "Sci Fi Game UI FREE" / "PAUSE MENU" / "PAUSE MENU.jpg"),
        ("Mobile Game UI maker kit / PNG Files / Log in - Filler / log in - filler.png", p / "Mobile Game UI maker kit" / "Mobile Game UI maker kit" / "PNG Files" / "Log in - Filler" / "log in - filler.png"),
        ("dmochas trivia template / game / gui / main_menu.png", p / "dmochas_trivia_template-1.0-pc" / "dmochas_trivia_template-1.0-pc" / "game" / "gui" / "main_menu.png"),
        ("Game UI collection / PNG / Dialogue / Blue / 1x / Asset 1.png", p / "Game UI collection" / "Game UI collection" / "PNG" / "Dialogue" / "Blue" / "1x" / "Asset 1.png"),
        ("kenney_ranks-pack / Preview.png", p / "kenney_ranks-pack" / "Preview.png"),
        ("kenney_game-icons / preview.png", p / "kenney_game-icons" / "preview.png"),
    ]
    contact_sheet("GUI kit and system previews", kit_previews, OUT / "contact_sheet_01_gui_system_previews.png", cols=3, cell=(500, 350))

    component_entries = [
        ("Game UI collection / button / Blue / 1x / Asset 1.png", p / "Game UI collection" / "Game UI collection" / "PNG" / "button" / "Blue" / "1x" / "Asset 1.png"),
        ("Game UI collection / button / Blue / 1x / Asset 3.png", p / "Game UI collection" / "Game UI collection" / "PNG" / "button" / "Blue" / "1x" / "Asset 3.png"),
        ("Game UI collection / Button with border / Blue / 1x / Asset 1.png", p / "Game UI collection" / "Game UI collection" / "PNG" / "Button with border" / "Blue" / "1x" / "Asset 1.png"),
        ("Game UI collection / Bars / Blue / x1 / Asset 28.png", p / "Game UI collection" / "Game UI collection" / "PNG" / "Bars" / "Blue" / "x1" / "Asset 28.png"),
        ("Game UI collection / Bars / Blue / x1 / Asset 31.png", p / "Game UI collection" / "Game UI collection" / "PNG" / "Bars" / "Blue" / "x1" / "Asset 31.png"),
        ("Game UI collection / Dialogue / Blue / 1x / Asset 2.png", p / "Game UI collection" / "Game UI collection" / "PNG" / "Dialogue" / "Blue" / "1x" / "Asset 2.png"),
        ("Mobile kit / Progress bars / Rectangle 1.png", p / "Mobile Game UI maker kit" / "Mobile Game UI maker kit" / "PNG Files" / "Progress bars" / "Rectangle 1.png"),
        ("Mobile kit / Set 1 / Rectangle 1.png", p / "Mobile Game UI maker kit" / "Mobile Game UI maker kit" / "PNG Files" / "Set 1" / "Rectangle 1.png"),
        ("Sci Fi / HUD collection / Progress bars / Progress bars 1-01.jpg", p / "Sci Fi Game UI" / "HUD collection (Additioal content)" / "Progress bars" / "Progress bars 1-01.jpg"),
    ]
    contact_sheet("Panel, button, and progress geometry", component_entries, OUT / "contact_sheet_02_panels_buttons_bars.png", cols=3, cell=(500, 320))

    minimal = p / "Minimal icons" / "600 Minimal icons" / "PNG Light"
    icon_entries = [
        ("Minimal icons / Icon set 1 / Message", minimal / "Icon set 1" / "1x" / "Message 512 px.png"),
        ("Minimal icons / Icon set 1 / Money", minimal / "Icon set 1" / "1x" / "Money  512 px.png"),
        ("Minimal icons / Icon set 1 / Like", minimal / "Icon set 1" / "1x" / "Like 512 px.png"),
        ("Minimal icons / Icon set 1 / camera 1", minimal / "Icon set 1" / "1x" / "camera 1 512 px.png"),
        ("Minimal icons / Icon set 1 / video cam", minimal / "Icon set 1" / "1x" / "video cam 512 px.png"),
        ("Minimal icons / Icon set 1 / Network", minimal / "Icon set 1" / "1x" / "Network  512 px.png"),
        ("Minimal icons / Icon set 1 / Danger sign 1", minimal / "Icon set 1" / "1x" / "Danger sign 1 512 px.png"),
        ("Minimal icons / Icon set 1 / Gift", minimal / "Icon set 1" / "1x" / "Gift 512 px.png"),
        ("Minimal icons / Icon set 2 / Heart Full", minimal / "Icon set 2" / "1x" / "Heart Full 512 px.png"),
        ("Minimal icons / Icon set 3 / Coin money", minimal / "Icon set 3" / "1x" / "Coin money 512 px.png"),
        ("Minimal icons / Icon set 3 / Headphone", minimal / "Icon set 3" / "1x" / "Headphone 512 px.png"),
        ("Minimal icons / Set 4 / Avatar 128", minimal / "Set 4 (New Update)" / "128 px" / "Avatar 128 px.png"),
        ("Minimal icons / Set 4 / Message 2", minimal / "Set 4 (New Update)" / "128 px" / "Message 2 128 px.png"),
        ("Minimal icons / Set 4 / Mug", minimal / "Set 4 (New Update)" / "128 px" / "Mug 128 px.png"),
        ("Kenney / warning", p / "kenney_game-icons" / "PNG" / "White" / "2x" / "warning.png"),
        ("Kenney / signal3", p / "kenney_game-icons" / "PNG" / "White" / "2x" / "signal3.png"),
        ("Kenney / movie", p / "kenney_game-icons" / "PNG" / "White" / "2x" / "movie.png"),
        ("Kenney / multiplayer", p / "kenney_game-icons" / "PNG" / "White" / "2x" / "multiplayer.png"),
    ]
    contact_sheet("Social, stream, status, and alert icons", icon_entries, OUT / "contact_sheet_03_social_stream_icons.png", cols=6, cell=(250, 250))

    outline = p / "Icon collectoin outline style" / "Icon collectoin outline style" / "PNG Files"
    outline_entries = [
        ("Outline / Set 1 / Message", outline / "Set 1" / "1x" / "Message 512 px.png"),
        ("Outline / Set 1 / Dollar sign", outline / "Set 1" / "1x" / "Dollar sign 512 px.png"),
        ("Outline / Set 1 / Like", outline / "Set 1" / "1x" / "Like  512 px.png"),
        ("Outline / Set 1 / Camera", outline / "Set 1" / "1x" / "Camera 512 px.png"),
        ("Outline / Set 1 / Network", outline / "Set 1" / "1x" / "Network 512 px.png"),
        ("Outline / Set 1 / Danger", outline / "Set 1" / "1x" / "Danger 512 px.png"),
        ("Outline / Set 1 / Gift", outline / "Set 1" / "1x" / "Gift 512 px.png"),
        ("Outline / Set 2 / heart full", outline / "Set 2" / "1x" / "heart full 512 px.png"),
        ("Outline / Set 3 / Coin", outline / "Set 3" / "1x" / "Coin x512.png"),
        ("Outline / Set 3 / Headphone", outline / "Set 3" / "1x" / "Headphone  x512.png"),
        ("Outline / Set 3 / Human", outline / "Set 3" / "1x" / "Human x512.png"),
        ("Outline / Set 3 / Info", outline / "Set 3" / "1x" / "Info x512.png"),
    ]
    contact_sheet("Outline icon family — cleaner but thin at HUD scale", outline_entries, OUT / "contact_sheet_03b_outline_icons.png", cols=6, cell=(250, 250))

    input_entries = [
        ("Minimal / Keyboard / E", minimal / "Keyboard" / "1x" / "E 512 px.png"),
        ("Minimal / Keyboard / enter", minimal / "Keyboard" / "1x" / "enter 512 px.png"),
        ("Minimal / Keyboard / esc", minimal / "Keyboard" / "1x" / "esc 512 px.png"),
        ("Minimal / Controller / A", minimal / "Controller" / "1x" / "A 512 px.png"),
        ("Minimal / Controller / X", minimal / "Controller" / "1x" / "X 512 px.png"),
        ("Kenney / gamepad", p / "kenney_game-icons" / "PNG" / "White" / "2x" / "gamepad.png"),
        ("Kenney / buttonA", p / "kenney_game-icons" / "PNG" / "White" / "2x" / "buttonA.png"),
        ("Kenney expansion / mouseLeft", p / "kenney_game-icons-expansion" / "PNG" / "White" / "2x" / "mouseLeft.png"),
        ("128px controller subset / icon 1", p / "128 px-20260718T231407Z-1-001" / "128 px" / "Controller Icon 128px (1).png"),
        ("128px controller subset / icon 10", p / "128 px-20260718T231407Z-1-001" / "128 px" / "Controller Icon 128px (10).png"),
        ("128px emoji subset / Cry", p / "128 px-20260718T231442Z-1-001" / "128 px" / "Cry_.png"),
        ("Minimal / Set 4 / Checkbox", minimal / "Set 4 (New Update)" / "128 px" / "Checkbox  128 px.png"),
    ]
    contact_sheet("Input, controller, and reaction icon options", input_entries, OUT / "contact_sheet_04_input_and_reactions.png", cols=4, cell=(360, 270))

    make_glass_style_reference(OUT / "contact_sheet_05_glass_stylebox_reference.png")
    make_variant_board(
        OUT / "variant_comparison_board.png",
        {
            "scifi": p / "Game UI collection" / "Game UI collection" / "PNG" / "Dialogue" / "Blue" / "1x" / "Asset 1.png",
            "mobile": p / "Mobile Game UI maker kit" / "Mobile Game UI maker kit" / "PNG Files" / "Log in - Filler" / "log in - filler.png",
        },
    )


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    rows: list[dict[str, object]] = []
    for root, dirs, files in os.walk(SOURCE):
        dirs.sort(key=str.lower)
        files.sort(key=str.lower)
        base = Path(root)
        for filename in files:
            path = base / filename
            rel = path.relative_to(SOURCE)
            try:
                rows.append(inspect_file(path, rel))
            except Exception as exc:
                rows.append(
                    {
                        "path": rel.as_posix(),
                        "kit": top_kit(rel),
                        "component": classify_component(rel),
                        "extension": path.suffix.lower() or "[none]",
                        "bytes": "",
                        "kind": "unknown",
                        "width": "",
                        "height": "",
                        "mode": "",
                        "alpha": "",
                        "format": "",
                        "path_length": len(str(path.resolve())),
                        "long_path_risk": "yes" if len(str(path.resolve())) >= 260 else "no",
                        "source_status": cache_or_runtime(rel),
                        "error": f"{type(exc).__name__}: {exc}",
                    }
                )

    fields = [
        "path",
        "kit",
        "component",
        "extension",
        "bytes",
        "kind",
        "width",
        "height",
        "mode",
        "alpha",
        "format",
        "path_length",
        "long_path_risk",
        "source_status",
        "error",
    ]
    write_csv(OUT / "all_files_inventory.csv", rows, fields)
    kits, components = aggregate(rows)
    write_csv(
        OUT / "kit_inventory.csv",
        kits,
        ["kit", "files", "components", "mib", "raster", "vector", "layered", "godot_native", "archives", "long_paths", "formats"],
    )
    write_csv(
        OUT / "component_inventory.csv",
        components,
        ["kit", "component", "source_path", "files", "mib", "raster", "vector", "layered", "godot_native", "declared_alpha", "long_paths", "formats", "dimensions"],
    )
    write_csv(
        OUT / "archive_inventory.csv",
        archive_rows(),
        ["archive", "entries", "compressed_mib", "uncompressed_mib", "top_roots", "matching_unpacked_folder", "status"],
    )
    build_contact_sheets()
    print(f"Scanned {len(rows)} files across {len(kits)} top-level kits/files.")
    print(f"Wrote {len(components)} component groups to {OUT}")


if __name__ == "__main__":
    main()
