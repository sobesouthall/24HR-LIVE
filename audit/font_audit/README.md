# 24HR LIVE - Phase 1 font audit

This directory contains additive audit artifacts only. Nothing in the production
Godot scenes, themes, scripts, or UI resources is modified by this audit.

Generated inventory and specimen files are produced by
`tools/audit_fonts.py`. The script reads the embedded OpenType metadata and
character maps rather than trusting filenames.

## Deliverables

- `FONT_AUDIT_REPORT.md` - findings, shortlist, role map, pairings, and recommendation
- `LICENSE_EVIDENCE.md` - local and embedded license evidence index
- `candidate_scores.csv` - exact weighted 100-point rubric scores
- `generated/inventory/` - complete file/family inventory and disposition list
- `generated/contact_sheets/` - isolated category contact sheets
- `generated/specimens/` - actual-game-text pairing specimens

## Re-running the audit

`tools/audit_fonts.py` requires Python 3.10+, Pillow, FontTools, and Brotli for
WOFF2 decoding. Install those in a temporary environment rather than vendoring
them into this audit directory. Example:

```text
python -m pip install pillow fonttools brotli
python audit/font_audit/tools/audit_fonts.py inventory
python audit/font_audit/tools/audit_fonts.py contacts --page-size 30
python audit/font_audit/tools/audit_fonts.py specimens --spec-file audit/font_audit/specimen_specs.json
python audit/font_audit/tools/build_rejections.py
python audit/font_audit/tools/compose_specimen_comparison.py
```

The four WOFF2 files were decoded successfully and are redundant Juliett web
copies; for Godot, use the supplied TTF faces.
