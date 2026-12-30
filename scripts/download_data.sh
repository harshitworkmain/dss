#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/data/raw/vital" "$ROOT/data/raw/lam"

echo "Downloading VITAL Vietnam..."
curl -sL -o "$ROOT/data/raw/vital/OUCRU_dengue_shock.xlsx" \
  "https://ora.ox.ac.uk/objects/uuid:ff48c317-eefd-428c-9290-5f72e9d0630b/files/rd217qp97z"

echo "Downloading Lam S2 Appendix..."
curl -sL -o "$ROOT/data/raw/lam/S2_Appendix.xlsx" \
  "https://journals.plos.org/plosntds/article/file?type=supplementary&id=10.1371/journal.pntd.0005498.s003"

cd "$ROOT/data/raw/lam"
unzip -o S2_Appendix.xlsx baseline.csv plt.csv baseline_description.txt plt_description.txt

echo "Done. See data/DATA_SOURCES.md for checksums."
