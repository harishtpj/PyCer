#!/usr/bin/env bash
#
# install.sh — Install PyCer (Python to C++ Compiler) as a CLI command.
#
# After installation, run PyCer from anywhere in the terminal:
#
#     pycer file.py
#     pycer -S file.py      # only generate C++ source
#     pycer --version
#
# No need to prefix the command with `python`. PyCer still requires Python
# (>= 3.6) and a C++ compiler (g++ recommended) at runtime.

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="${PYCER_LIB_DIR:-/usr/local/lib/pycer}"
BIN_DIR="${PYCER_BIN_DIR:-/usr/local/bin}"
BIN_NAME="pycer"
WRAPPER="${BIN_DIR}/${BIN_NAME}"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { printf '%b[INFO]%b  %s\n'   "$GREEN"   "$NC" "$*" >&2; }
warn()  { printf '%b[WARN]%b  %s\n'   "$YELLOW"  "$NC" "$*" >&2; }
error() { printf '%b[ERROR]%b %s\n'   "$RED"     "$NC" "$*" >&2; }

# ---------------------------------------------------------------------------
# Prerequisites
# ---------------------------------------------------------------------------
if ! command -v python3 >/dev/null 2>&1; then
    error "python3 is not installed. PyCer requires Python >= 3.6."
    exit 1
fi

PY_VER=$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')
info "Found Python ${PY_VER}"

if ! command -v g++ >/dev/null 2>&1 && ! command -v c++ >/dev/null 2>&1; then
    warn "No C++ compiler (g++/c++) found. PyCer needs one to compile generated C++ code."
fi

# ---------------------------------------------------------------------------
# Install
# ---------------------------------------------------------------------------
info "Installing PyCer files to ${LIB_DIR}"
mkdir -p "${LIB_DIR}"
mkdir -p "${BIN_DIR}"

cp -r "${SCRIPT_DIR}/pycer.py" "${SCRIPT_DIR}/src" "${SCRIPT_DIR}/utils" "${LIB_DIR}/"

# Create the CLI wrapper. Because pycer.py imports from src/ and utils/
# (siblings of pycer.py), installing the whole package together keeps those
# imports working regardless of the caller's working directory.
cat > "${WRAPPER}" <<EOF
#!/usr/bin/env bash
# PyCer command-line wrapper installed by install.sh.
exec python3 "${LIB_DIR}/pycer.py" "\$@"
EOF

chmod +x "${WRAPPER}"

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
info "Installation complete."
echo
echo "  Command:  ${WRAPPER}"
echo "  Usage:    pycer file.py"
echo "            pycer -S file.py    # only generate C++ source"
echo "            pycer --version"
echo
if [[ ":${PATH}:" != *":${BIN_DIR}:"* ]]; then
    warn "${BIN_DIR} is not in your PATH. Add it, e.g.:"
    echo "    export PATH=\"${BIN_DIR}:\$PATH\""
    echo
fi
echo "Requirements: Python >= 3.6 and a C++ compiler (g++ recommended)."
echo "License:      GPLv3 (see LICENSE)"
