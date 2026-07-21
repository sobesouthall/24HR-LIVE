from pathlib import Path

from PIL import Image


WORKSPACE = Path(__file__).resolve().parents[2]
SOURCE = WORKSPACE / "godot" / "assets" / "ui" / "icons" / "kenney"
OUTPUT = SOURCE / "20px"
NAMES = ("video.png", "gear.png", "exit.png")


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for name in NAMES:
        with Image.open(SOURCE / name) as image:
            runtime_icon = image.convert("RGBA").resize((20, 20), Image.Resampling.LANCZOS)
            runtime_icon.save(OUTPUT / name, optimize=True)
            print(f"RUNTIME_ICON | {name} | {runtime_icon.size[0]}x{runtime_icon.size[1]}")


if __name__ == "__main__":
    main()
