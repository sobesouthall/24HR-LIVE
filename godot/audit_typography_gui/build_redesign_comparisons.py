"""Build fixed-resolution before/after evidence boards for the UI redesign.

The source screenshots are never modified.  Each row uses the matching 1280x720
capture from the before/ and after/ folders and scales both images identically.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parent
CAPTURE_ROOT = ROOT / "screenshots" / "redesign_comparison"
BEFORE = CAPTURE_ROOT / "before"
AFTER = CAPTURE_ROOT / "after"

NAVY = "#08111D"
PANEL = "#0D1B29"
PANEL_ALT = "#112536"
CYAN = "#00F5FF"
SEAFOAM = "#7EE9D7"
CREAM = "#F4EFE6"
MUTED = "#91A8B5"
WARM = "#F2B66D"

FONT_PATH = ROOT.parent / "assets" / "ui" / "fonts" / "InterVariable.ttf"
FONT_BOLD = ImageFont.truetype(str(FONT_PATH), 30)
FONT_TITLE = ImageFont.truetype(str(FONT_PATH), 38)
FONT_LABEL = ImageFont.truetype(str(FONT_PATH), 23)
FONT_SMALL = ImageFont.truetype(str(FONT_PATH), 18)

SOURCE_SIZE = (1280, 720)
SHOT_SIZE = (860, 484)
BOARD_WIDTH = 1840
MARGIN = 40
GAP = 40
HEADER_HEIGHT = 126
ROW_TITLE_HEIGHT = 46
ROW_FOOTER_HEIGHT = 48
ROW_GAP = 28


BOARDS = [
    (
        "comparison_01_identity.png",
        "IDENTITY + CORE HUD",
        "Recognizable first frame, then a readable overlay that leaves the apartment visible.",
        [
            ("01_opening_menu", "Opening menu", "Logo hierarchy, premise, clear primary action"),
            ("02_normal_gameplay_hud", "Normal gameplay HUD", "Consistent panel language and safe margins"),
        ],
    ),
    (
        "comparison_02_social_feed.png",
        "SOCIAL FEED STATES",
        "Structured chat cards separate conversation, money, and authority without becoming noisy.",
        [
            ("03_busy_chat", "Busy chat", "Newest messages remain visible and scannable"),
            ("04_donation_state", "Donation state", "Warm accent is reserved for money events"),
            ("11_long_chat_message", "Long message", "Body copy wraps inside the panel"),
        ],
    ),
    (
        "comparison_03_decisions.png",
        "DECISIONS + INTERACTION",
        "Consequential choices read immediately while gameplay remains visible.",
        [
            ("05_moderator_alert", "Moderator alert", "Authority and urgency use hierarchy, not blanket glow"),
            ("06_two_choice_decision", "Two-choice decision", "Equal choices with explicit keyboard inputs"),
            ("07_interaction_prompt", "Interaction prompt", "Compact keycap treatment replaces debug-like text"),
        ],
    ),
    (
        "comparison_04_extremes_and_stress.png",
        "STAT EXTREMES + STRESS TEST",
        "Semantic emphasis makes extreme values fast to spot; simultaneous states do not collide.",
        [
            ("08_low_stamina", "Low stamina", "Critical value gains immediate semantic contrast"),
            ("09_high_hype", "High hype", "High-energy value is prominent without flooding the HUD"),
            ("10_high_controversy", "High controversy", "Risk state is distinct from the cyan active state"),
            ("12_multiple_simultaneous_states", "Multiple simultaneous states", "Chat, stats, decision, and shot panel coexist"),
        ],
    ),
]


def load_shot(folder: Path, stem: str, suffix: str) -> Image.Image:
    path = folder / f"{stem}_{suffix}.png"
    shot = Image.open(path).convert("RGB")
    if shot.size != SOURCE_SIZE:
        raise ValueError(f"{path} is {shot.size}; expected {SOURCE_SIZE}")
    return shot.resize(SHOT_SIZE, Image.Resampling.LANCZOS)


def draw_label(draw: ImageDraw.ImageDraw, xy: tuple[int, int], text: str, color: str) -> None:
    x, y = xy
    draw.rounded_rectangle((x, y, x + 116, y + 34), radius=8, fill=color)
    text_color = NAVY if color == CYAN else CREAM
    bbox = draw.textbbox((0, 0), text, font=FONT_SMALL)
    draw.text((x + (116 - (bbox[2] - bbox[0])) / 2, y + 6), text, font=FONT_SMALL, fill=text_color)


def build_board(filename: str, title: str, subtitle: str, rows: list[tuple[str, str, str]]) -> None:
    row_height = ROW_TITLE_HEIGHT + SHOT_SIZE[1] + ROW_FOOTER_HEIGHT
    height = HEADER_HEIGHT + MARGIN + len(rows) * row_height + (len(rows) - 1) * ROW_GAP + MARGIN
    board = Image.new("RGB", (BOARD_WIDTH, height), NAVY)
    draw = ImageDraw.Draw(board)

    draw.rectangle((0, 0, BOARD_WIDTH, HEADER_HEIGHT), fill=PANEL)
    draw.rectangle((0, HEADER_HEIGHT - 4, BOARD_WIDTH, HEADER_HEIGHT), fill=CYAN)
    draw.text((MARGIN, 24), title, font=FONT_TITLE, fill=CREAM)
    draw.text((MARGIN, 74), subtitle, font=FONT_LABEL, fill=MUTED)
    draw.text((BOARD_WIDTH - 370, 38), "24HR LIVE / UI PASS", font=FONT_BOLD, fill=SEAFOAM)

    y = HEADER_HEIGHT + MARGIN
    for stem, state_name, note in rows:
        draw.rounded_rectangle(
            (MARGIN - 12, y - 10, BOARD_WIDTH - MARGIN + 12, y + row_height),
            radius=16,
            fill=PANEL_ALT,
            outline="#1B4252",
            width=2,
        )
        state_text = state_name.upper()
        draw.text((MARGIN, y), state_text, font=FONT_BOLD, fill=CREAM)
        state_bbox = draw.textbbox((0, 0), state_text, font=FONT_BOLD)
        note_x = MARGIN + (state_bbox[2] - state_bbox[0]) + 34
        draw.text((note_x, y + 5), note, font=FONT_SMALL, fill=MUTED)
        image_y = y + ROW_TITLE_HEIGHT
        before = load_shot(BEFORE, stem, "before")
        after = load_shot(AFTER, stem, "after")
        board.paste(before, (MARGIN, image_y))
        board.paste(after, (MARGIN + SHOT_SIZE[0] + GAP, image_y))
        draw.rectangle(
            (MARGIN - 1, image_y - 1, MARGIN + SHOT_SIZE[0], image_y + SHOT_SIZE[1]),
            outline="#4C6270",
            width=2,
        )
        after_x = MARGIN + SHOT_SIZE[0] + GAP
        draw.rectangle(
            (after_x - 1, image_y - 1, after_x + SHOT_SIZE[0], image_y + SHOT_SIZE[1]),
            outline=CYAN,
            width=2,
        )
        draw_label(draw, (MARGIN + 12, image_y + 12), "BEFORE", "#425765")
        draw_label(draw, (after_x + 12, image_y + 12), "AFTER", CYAN)
        footer_y = image_y + SHOT_SIZE[1] + 12
        draw.text((MARGIN, footer_y), "Fixed capture: 1280x720", font=FONT_SMALL, fill=MUTED)
        draw.text((after_x, footer_y), "Fixed capture: 1280x720", font=FONT_SMALL, fill=SEAFOAM)
        y += row_height + ROW_GAP

    board.save(CAPTURE_ROOT / filename, optimize=True)


def main() -> None:
    for filename, title, subtitle, rows in BOARDS:
        build_board(filename, title, subtitle, rows)
        print(filename)


if __name__ == "__main__":
    main()
