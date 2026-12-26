#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR for capture evidence}"
: "${RUNTIME_DIR:?RUNTIME_DIR must be set}"
export CAPTURE_URL CAPTURE_DIR

run_timed() {
  /usr/bin/time -p "$@"
}

mkdir_status=0
run_timed mkdir -p "$CAPTURE_DIR" || mkdir_status=$?
if (( mkdir_status != 0)); then
  echo "Capture evidence directory is unavailable: $CAPTURE_DIR" >&2
  exit 75
fi

# The runtime wrapper owns browser launch, desktop/mobile views, and cleanup.
# Its exit code 75 denotes transient infrastructure/navigation failures.
set +e
run_timed node "$RUNTIME_DIR/scripts/default-capture.mjs"
status=$?
set -e

if [[ $status -eq 75 ]]; then
  echo "Temporary browser/navigation infrastructure failure (exit 75)" >&2
elif [[ $status -ne 0 ]]; then
  echo "Capture or rendering defect (exit 1)" >&2
  status=1
fi

exit "$status"
