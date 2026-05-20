#!/usr/bin/env bash
# scripts/build-mobile-docs.sh
#
# Bundle all the markdown in ~/.agents/skills/watsonx-data-fabric/ into
# iPhone-friendly outputs:
#   - mobile/watsonx-data-fabric.html  (single file, mobile CSS, dark mode, offline-friendly)
#   - mobile/watsonx-data-fabric.epub  (Apple Books native)
#   - mobile/watsonx-data-fabric.pdf   (universal fallback)
#   - mobile/watsonx-data-fabric.md    (combined source, useful for any MD viewer)

set -euo pipefail
cd "$(dirname "$0")/.."
SKILL="$HOME/.agents/skills/watsonx-data-fabric"
OUT="mobile"
mkdir -p "$OUT"

# Reading order: sales SME prep first, technical reference second.
ORDER=(
  "$SKILL/SKILL.md"
  "$SKILL/sales-enablement/README.md"
  "$SKILL/sales-enablement/01-lakehouse.md"
  "$SKILL/sales-enablement/02-intelligence.md"
  "$SKILL/sales-enablement/03-integration.md"
  "$SKILL/sales-enablement/04-streaming.md"
  "$SKILL/sales-enablement/cross-portfolio-story.md"
  "$SKILL/sales-enablement/competitive.md"
  "$SKILL/sales-enablement/value-assessment.md"
  "$SKILL/sales-enablement/personas.md"
  "$SKILL/sales-enablement/southeast-territory.md"
  "$SKILL/sales-enablement/certifications.md"
  "$SKILL/sales-enablement/interview-prep.md"
  "$SKILL/watsonx-data/watsonx-data.md"
  "$SKILL/knowledge-catalog/knowledge-catalog.md"
  "$SKILL/watsonx-ai/watsonx-ai.md"
  "$SKILL/datastage-dv/datastage-dv.md"
  "$SKILL/auth/auth.md"
  "$SKILL/recipes.md"
  "$SKILL/v3-api/v3-api.md"
  "$SKILL/lessons-learned.md"
)

friendly_title() {
  local f="$1"
  local rel="${f#$SKILL/}"
  case "$rel" in
    SKILL.md)                                echo "0 · Skill Overview" ;;
    sales-enablement/README.md)              echo "Sales SME — Start Here" ;;
    sales-enablement/01-lakehouse.md)        echo "Pillar 1 — Data Lakehouse" ;;
    sales-enablement/02-intelligence.md)     echo "Pillar 2 — Data Intelligence" ;;
    sales-enablement/03-integration.md)      echo "Pillar 3 — Data Integration" ;;
    sales-enablement/04-streaming.md)        echo "Pillar 4 — Real-Time Streaming" ;;
    sales-enablement/cross-portfolio-story.md) echo "Cross-Portfolio Story" ;;
    sales-enablement/competitive.md)         echo "Competitive Battlecards" ;;
    sales-enablement/value-assessment.md)    echo "Value Assessment" ;;
    sales-enablement/personas.md)            echo "Personas & Talk Tracks" ;;
    sales-enablement/southeast-territory.md) echo "Southeast Territory Plan" ;;
    sales-enablement/certifications.md)      echo "Certifications" ;;
    sales-enablement/interview-prep.md)      echo "Interview Prep" ;;
    watsonx-data/watsonx-data.md)            echo "Tech · watsonx.data" ;;
    knowledge-catalog/knowledge-catalog.md)  echo "Tech · IKC / Intelligence" ;;
    watsonx-ai/watsonx-ai.md)                echo "Tech · watsonx.ai" ;;
    datastage-dv/datastage-dv.md)            echo "Tech · DataStage / DV / MDM" ;;
    auth/auth.md)                            echo "Tech · CLI Authentication" ;;
    recipes.md)                              echo "Tech · End-to-End Recipes" ;;
    v3-api/v3-api.md)                        echo "Tech · v3 REST API" ;;
    lessons-learned.md)                      echo "Lessons Learned" ;;
    *)                                       echo "$rel" ;;
  esac
}

echo "▸ Building combined markdown..."
{
  cat <<'PREAMBLE'
---
title: "watsonx Data Fabric — Field Notebook"
author: "slysik"
description: "Complete watsonx data fabric skill — sales enablement + technical reference"
---

# watsonx Data Fabric — Field Notebook

Generated from `~/.agents/skills/watsonx-data-fabric/` on $(date "+%Y-%m-%d %H:%M %Z").
Optimized for iPhone reading: clickable TOC, dark-mode aware, big touch targets.

PREAMBLE
  for f in "${ORDER[@]}"; do
    if [[ ! -f "$f" ]]; then
      echo "  ✗ missing: $f" >&2
      continue
    fi
    title=$(friendly_title "$f")
    anchor=$(echo "$title" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9' '-' | sed 's/--*/-/g;s/^-//;s/-$//')
    {
      echo ""
      echo ""
      echo "<!-- ============================================================ -->"
      echo "# $title"
      echo ""
      echo "<small>Source: \`${f#$HOME/}\`</small>"
      echo ""
      # Demote all headings by 1 level so each file's H1 becomes H2 under our chapter H1
      sed -E 's/^(#+) /\1# /' "$f" \
        | sed -E 's/^####### /###### /'   # cap at H6
      echo ""
    }
  done
} > "$OUT/watsonx-data-fabric.md"

echo "▸ Generating mobile HTML..."

# Pandoc → HTML5, standalone, with our mobile CSS injected.
# gfm doesn't enable TeX math by default; commonmark_x does. Use gfm only.
PANDOC_FROM='gfm'

pandoc "$OUT/watsonx-data-fabric.md" \
  --from "$PANDOC_FROM" \
  --to html5 \
  --standalone \
  --toc \
  --toc-depth=2 \
  --metadata title="watsonx Data Fabric — Field Notebook" \
  --section-divs \
  --syntax-highlighting=tango \
  -H scripts/mobile-head.html \
  -o "$OUT/watsonx-data-fabric.html"

echo "▸ Generating EPUB (Apple Books)..."
pandoc "$OUT/watsonx-data-fabric.md" \
  --from "$PANDOC_FROM" \
  --to epub3 \
  --toc \
  --toc-depth=2 \
  --metadata title="watsonx Data Fabric — Field Notebook" \
  --metadata author="slysik" \
  --metadata lang=en \
  --syntax-highlighting=tango \
  -o "$OUT/watsonx-data-fabric.epub"

echo "▸ Generating PDF (fallback)..."
if pandoc "$OUT/watsonx-data-fabric.md" \
    --from gfm \
    --to pdf \
    --pdf-engine=weasyprint \
    --toc --toc-depth=2 \
    -V geometry:margin=0.5in \
    -V fontsize=11pt \
    -V mainfont="-apple-system" \
    -o "$OUT/watsonx-data-fabric.pdf" 2>/dev/null; then
  echo "  ✓ PDF via weasyprint"
elif command -v wkhtmltopdf >/dev/null 2>&1; then
  wkhtmltopdf --enable-local-file-access \
    "$OUT/watsonx-data-fabric.html" "$OUT/watsonx-data-fabric.pdf"
  echo "  ✓ PDF via wkhtmltopdf"
else
  echo "  ⚠ PDF skipped (install weasyprint or wkhtmltopdf for PDF output)"
fi

echo ""
echo "=========================================================="
echo "Done. Outputs:"
ls -lh "$OUT/" | awk 'NR>1 {printf "  %-10s %s\n", $5, $NF}'
echo ""
echo "Open the HTML on your Mac:"
echo "  open $OUT/watsonx-data-fabric.html"
echo ""
echo "To get it on your iPhone:"
echo "  • AirDrop: right-click the file in Finder → Share → AirDrop"
echo "  • iCloud:  cp $OUT/watsonx-data-fabric.* ~/Library/Mobile\\ Documents/com~apple~CloudDocs/"
echo "  • Email:   attach the EPUB to yourself, tap to open in Apple Books"
echo "=========================================================="
