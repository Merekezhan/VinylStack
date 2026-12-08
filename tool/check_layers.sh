#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

violations=$(grep -rl "package:http/" lib/ \
  | grep -vE '^lib/core/api/|_repository\.dart$' \
  || true)

if [ -n "$violations" ]; then
  echo "Layer violations:"
  echo "$violations"
  exit 1
fi