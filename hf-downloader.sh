#!/usr/bin/env bash
set -euo pipefail

# ------------------------------------------------------------------
# 1.  Model id – first (and only) command‑line argument
# ------------------------------------------------------------------
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <model_id>"
  echo "  e.g. $0 user/model"
  exit 1
fi
model_id="$1"

# ------------------------------------------------------------------
# 2.  Common curl options (error messages + diagnostics string)
# ------------------------------------------------------------------
CURL_OPTS=("-L" "-S" "-w" "HTTP code: %{http_code}\n")

# ------------------------------------------------------------------
# 3.  Download the model’s JSON into a variable
# ------------------------------------------------------------------
json_url="https://huggingface.co/api/models/$model_id"
json="$(curl "${CURL_OPTS[@]}" "$json_url")"

# ------------------------------------------------------------------
# 4.  Base URL for the sibling files
# ------------------------------------------------------------------
base_url="https://huggingface.co/${model_id}/resolve/main/"

# ------------------------------------------------------------------
# 5.  Extract the `rfilename` list (one per line)
# ------------------------------------------------------------------
rfilenames="$(printf '%s' "$json" | jq -r '.siblings[].rfilename')"

# ------------------------------------------------------------------
# 6.  Download each sibling – preserving the directory structure
# ------------------------------------------------------------------
for rfile in $rfilenames; do
  dir_path=$(dirname "$rfile")
  mkdir -p "$dir_path"
  echo "Downloading $base_url$rfile"
  dest="$dir_path/$(basename "$rfile")"
  curl "${CURL_OPTS[@]}" "$base_url$rfile" -o "$dest"
done
