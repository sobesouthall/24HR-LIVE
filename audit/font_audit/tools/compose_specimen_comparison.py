#!/usr/bin/env python3
"""Compose the three pairing specimens into one comparison image."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[3]
SPEC = ROOT / "audit" / "font_audit" / "generated" / "specimens"
FONT = ROOT / "assets" / "third_party" / "gui, icons, and buttons" / "audacious-assets-glassmorphism-project-files" / "GlassmorphimAllFiles" / "Assets" / "Fonts" / "GoogleFonts" / "Normal" / "Inter-VariableFont_opsz,wght.ttf"

PANELS = [
    ("A - RECOMMENDED", "pairing_a_spiced_rum_inter_grandstander.png"),
    ("B - CONDITIONAL", "pairing_b_gnaw_hard_roboto_flex_juliett.png"),
    ("C - READABLE FALLBACK", "pairing_c_barking_stars_montserrat_tilt_neon.png"),
]


def main() -> None:
    panel_size = (640, 720)
    gutter = 28
    top = 86
    width = gutter + len(PANELS) * (panel_size[0] + gutter)
    height = top + panel_size[1] + gutter
    canvas = Image.new("RGB", (width, height), "#0B1320")
    draw = ImageDraw.Draw(canvas)
    label_font = ImageFont.truetype(str(FONT), 28)
    for index, (label, filename) in enumerate(PANELS):
        x = gutter + index * (panel_size[0] + gutter)
        panel = Image.open(SPEC / filename).convert("RGB")
        panel = panel.resize(panel_size, Image.Resampling.LANCZOS)
        draw.text((x, 28), label, fill="#7EE9D7", font=label_font)
        canvas.paste(panel, (x, top))
    canvas.save(SPEC / "pairings_comparison.png", optimize=True)


if __name__ == "__main__":
    main()
