#!/bin/bash
# Web sürümünü cikti/web altına derler.
set -e
cd "$(dirname "$0")/.."
mkdir -p cikti/web
godot --headless --import >/dev/null 2>&1 || true
godot --headless --export-release Web cikti/web/index.html 2>&1 | grep -E "ERROR|error" | grep -v "include_filter\|exclude_filter" || true
ls -la cikti/web/index.pck cikti/web/index.wasm
