#!/usr/bin/env bash
# install.sh — install every library the class demos (sections 01–05) need, locally.
#
#   ./install.sh                  # everything: .venv + all sections + agent + console deps
#   ./install.sh --section 03     # only one section's Python libraries (01..05)
#   ./install.sh --no-node        # skip `npm install` for the Ops Console
#   ./install.sh --tools          # also install Playwright + Chromium (screenshot tooling)
#   ./install.sh --no-venv        # install into the current Python instead of ./.venv
#
# Run from Git Bash (Windows) or any bash (macOS/Linux). Nothing leaves your machine
# except package downloads; no keys are read or written.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

SECTION=""; NODE=1; TOOLS=0; VENV=1
while [ $# -gt 0 ]; do
  case "$1" in
    --section) SECTION="${2:?--section needs 01..05}"; shift 2 ;;
    --no-node) NODE=0; shift ;;
    --tools)   TOOLS=1; shift ;;
    --no-venv) VENV=0; shift ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    *) echo "unknown option: $1 (try --help)"; exit 2 ;;
  esac
done

say() { printf '\n==> %s\n' "$*"; }

# --- 1. pick a Python -------------------------------------------------------------
PY=""
for c in python3 python py; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(sys.version_info < (3,11))' 2>/dev/null; then
    PY="$c"; break
  fi
done
[ -n "$PY" ] || { echo "!! Python 3.11+ not found. Install it, then re-run."; exit 1; }
say "python: $("$PY" -V)"

# --- 2. virtual environment ---------------------------------------------------------
if [ "$VENV" = 1 ]; then
  if [ ! -d .venv ]; then
    say "creating .venv"
    "$PY" -m venv .venv
  fi
  if [ -f .venv/Scripts/python.exe ]; then PY="$ROOT/.venv/Scripts/python.exe"   # Windows
  else PY="$ROOT/.venv/bin/python"; fi                                            # macOS/Linux
fi
"$PY" -m pip install --upgrade --quiet pip

# --- 3. Python libraries ------------------------------------------------------------
if [ -n "$SECTION" ]; then
  f=$(ls requirements/"$SECTION"-*.txt 2>/dev/null | head -1)
  [ -n "$f" ] || { echo "!! no requirements file for section '$SECTION' (use 01..05)"; exit 2; }
  say "installing $f"
  "$PY" -m pip install -r "$f"
else
  say "installing requirements.txt (sections 01–05 + notebooks)"
  "$PY" -m pip install -r requirements.txt
fi

# The reference agent, editable, so the notebooks and labs can `import meridian_agent`.
say "installing codebase/agent (meridian-agent, editable, with db extra)"
"$PY" -m pip install -e "codebase/agent[db]"

if [ "$TOOLS" = 1 ]; then
  say "installing optional tooling (Playwright + Chromium)"
  "$PY" -m pip install -r requirements/tools.txt
  "$PY" -m playwright install chromium
fi

# --- 4. the agent's own uv environment (make agent / eval / golden / test use it) ----
if command -v uv >/dev/null 2>&1; then
  say "syncing codebase/agent/.venv with uv (db + dev extras)"
  # --frozen: install exactly what uv.lock says and never rewrite the tracked lockfile.
  ( cd codebase/agent && uv sync --frozen --extra db --extra dev )
else
  echo "!! uv not found: the make targets that use 'uv run' need it (https://docs.astral.sh/uv/)."
fi

# --- 5. Node deps for the Ops Console --------------------------------------------------
if [ "$NODE" = 1 ]; then
  if command -v npm >/dev/null 2>&1; then
    say "npm install in codebase/platform/web (Ops Console)"
    ( cd codebase/platform/web && npm install --silent )
  else
    echo "!! npm not found: skip the console for now, or install Node 20+ and re-run."
  fi
fi

# --- 6. done ------------------------------------------------------------------------
say "install complete"
if [ "$VENV" = 1 ]; then
  if [ -f .venv/Scripts/activate ]; then ACT=".venv/Scripts/activate"; else ACT=".venv/bin/activate"; fi
  echo "Activate it in each new terminal before running demos:"
  echo "    source $ACT"
fi
echo "Then check:   cd codebase && make verify"
