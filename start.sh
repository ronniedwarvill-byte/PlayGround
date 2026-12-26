#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must be set}"
: "${RUNTIME_DIR:?RUNTIME_DIR must be set}"
PORT="${PORT:-3000}"
OUTPUT_DIR="$PROJECT_DIR/dist"

run_timed() {
  /usr/bin/time -p "$@"
}

# Install the project dependencies from the lockfile when available.
if [[ -f package-lock.json ]]; then
  run_timed npm ci --no-audit --no-fund
elif [[ -f package.json ]]; then
  run_timed npm install --no-audit --no-fund
fi

# This is a static HTML/CSS/JS project; its build step stages the site in dist/.
run_timed mkdir -p "$OUTPUT_DIR"
run_timed cp index.html style.css app.js "$OUTPUT_DIR/"
run_timed node -e 'const fs=require("node:fs");const path=require("node:path");const project=process.cwd();const directory=path.resolve(project,"dist");fs.mkdirSync(process.env.OPENCODE_WEB_DIR,{recursive:true});fs.writeFileSync(path.join(process.env.OPENCODE_WEB_DIR,"deployment-output.json"),JSON.stringify({project,directory}));'

# Keep the server in the foreground so the controller can monitor its lifecycle.
run_timed python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$OUTPUT_DIR"
