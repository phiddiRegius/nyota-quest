#!/bin/bash
# ── NYOTA Quest — Local Dev Runner ──
# Loads secrets from .env and passes them as --dart-define flags.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ENV_FILE="$SCRIPT_DIR/.env"

if [ ! -f "$ENV_FILE" ]; then
  echo "❌  .env file not found at $ENV_FILE"
  echo "   Create one with:"
  echo "   MAPBOX_TOKEN=pk.your_token_here"
  echo "   MAPBOX_STYLE=mapbox://styles/your/style"
  exit 1
fi

# Read .env and build --dart-define flags
DART_DEFINES=""
while IFS='=' read -r key value; do
  # Skip comments and blank lines
  [[ "$key" =~ ^#.*$ || -z "$key" ]] && continue
  DART_DEFINES="$DART_DEFINES --dart-define=$key=$value"
done < "$ENV_FILE"

echo "🚀  Starting NYOTA Quest (web)..."
echo "   Dart defines loaded from .env"
echo ""

flutter run -d chrome $DART_DEFINES "$@"
