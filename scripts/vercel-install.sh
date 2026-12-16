#!/usr/bin/env bash
set -euo pipefail

flutter_version="3.47.5"
flutter_home="$HOME/flutter"

if [[ ! -x "$flutter_home/bin/flutter" ]]; then
  archive="/tmp/flutter_linux_${flutter_version}-stable.tar.xz"
  curl --fail --location --retry 3 \
    "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${flutter_version}-stable.tar.xz" \
    --output "$archive"
  tar -xf "$archive" -C "$HOME"
  rm "$archive"
fi

installed_version="$("$flutter_home/bin/flutter" --version | sed -n '1s/Flutter \([^ ]*\).*/\1/p')"
if [[ "$installed_version" != "$flutter_version" ]]; then
  echo "Expected Flutter $flutter_version, found ${installed_version:-unknown}." >&2
  exit 1
fi

"$flutter_home/bin/flutter" config --enable-web
"$flutter_home/bin/flutter" pub get
