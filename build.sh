#!/bin/bash
# CData Connect AI Cowork Plugin Builder
# Usage: ./build.sh <reference-id> [output-filename]
#
# Example:
#   ./build.sh OGI0YWFmMjI...
#   ./build.sh OGI0YWFmMjI... my-plugin.zip

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# 引数未指定の場合は .env から読み込む
REFERENCE_ID="${1:-}"
if [ -z "$REFERENCE_ID" ] && [ -f "$SCRIPT_DIR/.env" ]; then
  REFERENCE_ID="$(grep '^REFERENCE_ID=' "$SCRIPT_DIR/.env" | cut -d'=' -f2-)"
fi

OUTPUT="${2:-cdata-connect-ai-plugin.zip}"

if [ -z "$REFERENCE_ID" ]; then
  echo "Error: referenceId が指定されていません。"
  echo "  引数で指定: $0 <reference-id>"
  echo "  または .env ファイルに REFERENCE_ID=... を記載してください。"
  exit 1
fi

TMP_DIR="$(mktemp -d)"

trap 'rm -rf "$TMP_DIR"' EXIT

# manifest.json のプレースホルダーを置換してコピー
sed "s/{{REFERENCE_ID}}/${REFERENCE_ID}/g" "$SCRIPT_DIR/manifest.json" > "$TMP_DIR/manifest.json"

# その他のファイルをコピー
cp "$SCRIPT_DIR/color.png"   "$TMP_DIR/color.png"
cp "$SCRIPT_DIR/outline.png" "$TMP_DIR/outline.png"
cp "$SCRIPT_DIR/README.md"   "$TMP_DIR/README.md"

# zip を生成
(cd "$TMP_DIR" && zip -j "$SCRIPT_DIR/$OUTPUT" manifest.json color.png outline.png README.md)

echo "生成完了: $SCRIPT_DIR/$OUTPUT"
