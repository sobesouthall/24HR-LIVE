# Font license evidence index

This index records the local or embedded evidence found during the audit. It is not legal advice.

## Commercial font pack

- License: `assets/third_party/fonts/License Agreement - All Fonts Pack.pdf`
- Licensor shown in document: Chequered Ink Ltd.
- Document date: July 8, 2026
- Relevant scope: permits commercial use in software, games, broadcasts, graphics, and other visual media subject to the agreement's eligibility and handling conditions
- Release action: retain proof of purchase; verify <=20 employees, <=USD $2M turnover, and <=20 licensed units; include a no-standalone-reuse notice; do not expose the font as a reusable design tool

## Juliett

- License: `assets/third_party/fonts/Juliett_Font_0_7/License.txt`
- Copyright: 2023-2024 GGBotNet
- License: SIL Open Font License 1.1
- Reserved Font Name: Juliett
- Verification: all four WOFF2 faces decoded successfully with FontTools and Brotli and report the expected Juliett family/style metadata
- Preferred game files: the four TTF faces; the WOFF and WOFF2 copies are redundant web formats

## GUI-kit font binaries

The surrounding asset kit license is `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/LICENSE.md`. Each font also contains its own font-specific copyright and OFL statement in the OpenType `name` table.

| Family | Exact asset path | Embedded copyright | Embedded font license | Embedding flag |
|---|---|---|---|---|
| Inter | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Inter-VariableFont_opsz,wght.ttf` | Copyright 2016 The Inter Project Authors | SIL OFL 1.1; `https://openfontlicense.org` | Installable |
| Montserrat | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Montserrat-VariableFont_wght.ttf` | Copyright 2011 The Montserrat Project Authors | SIL OFL 1.1; `https://openfontlicense.org` | Installable |
| Roboto Flex | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/RobotoFlex-VariableFont_GRAD,XOPQ,XTRA,YOPQ,YTAS,YTDE,YTFI,YTLC,YTUC,opsz,slnt,wdth,wght.ttf` | Copyright 2017 The Roboto Flex Project Authors | SIL OFL 1.1; `https://scripts.sil.org/OFL` | Installable |
| Grandstander | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Grandstander-VariableFont_wght.ttf` | Copyright 2020 The Grandstander Project Authors | SIL OFL 1.1; `https://scripts.sil.org/OFL` | Installable |
| Tilt Neon | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/TiltNeon-Regular-VariableFont_XROT,YROT.ttf` | Copyright 2019 The Tilt Project Authors | SIL OFL 1.1; `http://scripts.sil.org/OFL` | Installable |
| Source Code Pro | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Monospace/SourceCodePro-VariableFont_wght.ttf` | Embedded Adobe/Source Code Pro copyright | SIL OFL 1.1 | Installable |

For a shipping build, include a human-readable OFL 1.1 copy and the appropriate copyright notices in the game's third-party notices.

## Embedded fonts elsewhere in assets

- JetBrains Mono Regular/ExtraBold: embedded SIL OFL 1.1; reserve only.
- Varela Round: embedded SIL OFL 1.1; reserve only.
- DejaVu Sans: adjacent `DejaVuSans.txt`; rejected as generic/redundant.
- OpenDyslexic3: adjacent `_OpenDyslexic3-Regular.txt`; retain only as a future accessibility option, not as the core art-direction typeface.
- Aller and Metropolis copies in the Better-EMR phone asset: no sufficiently clear local font license was identified; reject until separately sourced/licensed.

## Non-deployable cache fonts

Fonts under `unity/My project/Library/PackageCache/` are inventory-only. They are generated package/editor dependencies and are not approved production sources. The detailed file list and embedded metadata are in `generated/inventory/font_inventory.csv`; all are marked `deployable_source=false` and rejected in `generated/inventory/rejected_fonts.csv`.
