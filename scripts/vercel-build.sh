#!/usr/bin/env bash
set -euo pipefail

flutter="$HOME/flutter/bin/flutter"
if [[ ! -x "$flutter" ]]; then
  echo "Flutter SDK is missing. Run scripts/vercel-install.sh first." >&2
  exit 1
fi

"$flutter" build web --release --no-pub
