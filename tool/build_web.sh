#!/usr/bin/env bash
# Builds the web preview (GitHub Pages, /wosafe/) of the real app.
# vosk_flutter_service's web plugin doesn't compile and TFLite needs dart:ffi,
# so they're dropped from a temporary copy; scream.dart then gets the AI stubs
# (lib/ai/on_device_stub.dart). The ~46 MB of models are left out too.
# Usage: tool/build_web.sh [out_dir]   (default: build/web-preview)
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
out=$(realpath -m "${1:-$root/build/web-preview}")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
rsync -a --exclude build --exclude .dart_tool --exclude .git \
  --exclude assets/models --exclude assets/ai "$root/" "$tmp/"
sed -i -E '/^\s+(tflite_flutter|vosk_flutter_service):/d; /^\s+- assets\/(ai|models)\/$/d' "$tmp/pubspec.yaml"
cd "$tmp"
flutter pub get >/dev/null
flutter build web --release --base-href /wosafe/ -o "$out"
echo "Web preview in $out"
