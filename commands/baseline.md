---
description: Run the engineering baseline (audit, fix or new) on the current project
argument-hint: "[audit|fix|new] [path]"
---

Use the `engineering-baseline` skill on ${2:-the current project} in **${1:-audit}** mode.

Follow its stages in order. Run `scripts/scan.sh` for Stage 1, then load only the reference file for each stage. Finish with the filled `templates/REPORT.md`. In `fix` mode, show the report first and fix on a branch in priority order, with one commit per fix.
