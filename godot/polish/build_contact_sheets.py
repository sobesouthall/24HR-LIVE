from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps


POLISH_ROOT = Path(__file__).resolve().parent
SCREENSHOT_ROOT = POLISH_ROOT / "screenshots"
OUTPUT_ROOT = POLISH_ROOT / "contact_sheets"

PASSES = [
    ("pass_00_baseline", "00  BASELINE"),
    ("pass_01_lighting", "01  LIGHTING"),
    ("pass_02_materials", "02  MATERIALS"),
    ("pass_03_dressing", "03  DRESSING"),
    ("pass_04_composition", "04  COMPOSITION"),
    ("pass_05_final", "05  FINAL"),
]

VIEWS = [
    ("streamer_corner", "STREAMER CORNER"),
    ("lounge", "LOUNGE"),
    ("kitchen", "KITCHEN"),
    ("entryway", "ENTRYWAY"),
    ("apartment_wide", "APARTMENT WIDE"),
]

MIDNIGHT = "#0B1320"
PANEL = "#132733"
CYAN = "#00F5FF"
CREAM = "#F4EFE6"
MUTED = "#8AA6AC"


def font(size: int, bold: bool = False) -> ImageFont.ImageFont:
    filename = "segoeuib.ttf" if bold else "segoeui.ttf"
    candidate = Path("C:/Windows/Fonts") / filename
    if candidate.exists():
        return ImageFont.truetype(str(candidate), size=size)
    return ImageFont.load_default()


def load_shot(pass_id: str, view_id: str, size: tuple[int, int]) -> Image.Image:
    path = SCREENSHOT_ROOT / pass_id / f"{view_id}.png"
    if not path.exists():
        raise FileNotFoundError(f"Missing required comparison screenshot: {path}")
    with Image.open(path) as source:
        return ImageOps.fit(source.convert("RGB"), size, method=Image.Resampling.LANCZOS)


def centered_text(
    draw: ImageDraw.ImageDraw,
    box: tuple[int, int, int, int],
    text: str,
    text_font: ImageFont.ImageFont,
    fill: str,
) -> None:
    left, top, right, bottom = box
    text_box = draw.textbbox((0, 0), text, font=text_font)
    width = text_box[2] - text_box[0]
    height = text_box[3] - text_box[1]
    draw.text(
        (left + (right - left - width) / 2, top + (bottom - top - height) / 2 - 1),
        text,
        font=text_font,
        fill=fill,
    )


def build_baseline_vs_final() -> Path:
    cell_width, image_height, label_height = 640, 360, 34
    title_height = 66
    column_header_height = 44
    header_height = title_height + column_header_height
    width = cell_width * 2
    height = header_height + len(VIEWS) * (image_height + label_height)
    sheet = Image.new("RGB", (width, height), MIDNIGHT)
    draw = ImageDraw.Draw(sheet)

    draw.text((24, 10), "24HR LIVE — COASTAL TEAL POLISH", font=font(25, True), fill=CREAM)
    draw.text((24, 39), "Fixed cameras • same exposure • direct visual comparison", font=font(15), fill=MUTED)
    draw.rectangle((0, title_height, width, header_height), fill=PANEL)
    centered_text(
        draw, (0, title_height, cell_width, header_height),
        "BASELINE  56 / 100", font(18, True), CREAM)
    centered_text(
        draw, (cell_width, title_height, width, header_height),
        "FINAL  84 / 100", font(18, True), CYAN)

    for row, (view_id, view_label) in enumerate(VIEWS):
        y = header_height + row * (image_height + label_height)
        baseline = load_shot("pass_00_baseline", view_id, (cell_width, image_height))
        final = load_shot("pass_05_final", view_id, (cell_width, image_height))
        sheet.paste(baseline, (0, y))
        sheet.paste(final, (cell_width, y))
        label_y = y + image_height
        draw.rectangle((0, label_y, width, label_y + label_height), fill=PANEL)
        centered_text(draw, (0, label_y, width, label_y + label_height), view_label, font(15, True), CREAM)
        draw.line((cell_width, y, cell_width, label_y), fill=CYAN, width=2)

    OUTPUT_ROOT.mkdir(parents=True, exist_ok=True)
    output = OUTPUT_ROOT / "baseline_vs_final.png"
    sheet.save(output, optimize=True)
    return output


def build_all_passes() -> Path:
    label_width = 160
    cell_width, image_height = 320, 180
    top_height = 52
    row_gap = 2
    width = label_width + len(VIEWS) * cell_width
    height = top_height + len(PASSES) * (image_height + row_gap)
    sheet = Image.new("RGB", (width, height), MIDNIGHT)
    draw = ImageDraw.Draw(sheet)

    draw.text((18, 15), "PASS", font=font(17, True), fill=CYAN)
    for column, (_, view_label) in enumerate(VIEWS):
        x = label_width + column * cell_width
        centered_text(draw, (x, 0, x + cell_width, top_height), view_label, font(14, True), CREAM)

    for row, (pass_id, pass_label) in enumerate(PASSES):
        y = top_height + row * (image_height + row_gap)
        draw.rectangle((0, y, label_width, y + image_height), fill=PANEL)
        draw.text((16, y + 66), pass_label, font=font(15, True), fill=CYAN if row == len(PASSES) - 1 else CREAM)
        if row == 0:
            draw.text((16, y + 94), "56 / 100", font=font(13), fill=MUTED)
        elif row == len(PASSES) - 1:
            draw.text((16, y + 94), "84 / 100", font=font(13), fill=MUTED)
        for column, (view_id, _) in enumerate(VIEWS):
            shot = load_shot(pass_id, view_id, (cell_width, image_height))
            x = label_width + column * cell_width
            sheet.paste(shot, (x, y))
            draw.rectangle((x, y, x + cell_width - 1, y + image_height - 1), outline="#294957", width=1)

    OUTPUT_ROOT.mkdir(parents=True, exist_ok=True)
    output = OUTPUT_ROOT / "all_passes.png"
    sheet.save(output, optimize=True)
    return output


if __name__ == "__main__":
    for generated in (build_baseline_vs_final(), build_all_passes()):
        print(generated)
