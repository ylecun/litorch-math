#!/usr/bin/env bash
set -euo pipefail
PKG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PKG_DIR"
mkdir -p build

ELAN_DIR="${PKG_DIR}/.opt/elan"
TOOLCHAIN="${LEAN_TOOLCHAIN:-stable}"
if command -v lean >/dev/null 2>&1 && command -v lake >/dev/null 2>&1; then
    echo "[lean] Using system Lean: $(lean --version)"
elif [ -x "${HOME}/.elan/bin/lean" ]; then
    export PATH="${HOME}/.elan/bin:${PATH}"
else
    export ELAN_HOME="${ELAN_DIR}"
    export PATH="${ELAN_DIR}/bin:${PATH}"
    if [ ! -x "${ELAN_DIR}/bin/elan" ]; then
        echo "[lean] Installing elan + Lean 4 (${TOOLCHAIN}) into ${ELAN_DIR}..."
        curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh \
            | sh -s -- -y --no-modify-path --default-toolchain "${TOOLCHAIN}"
    fi
fi

SRV_DIR="${PKG_DIR}/.opt/lean_server_proj"
mkdir -p "${SRV_DIR}"
cp "${PKG_DIR}/native/lean_tactic_server.lean" "${SRV_DIR}/Main.lean"
cat > "${SRV_DIR}/lakefile.toml" <<'EOF'
name = "lean_tactic_server"
version = "0.1.0"
defaultTargets = ["lean_tactic_server"]

[[lean_exe]]
name = "lean_tactic_server"
root = "Main"
EOF
lean --version | awk '{for(i=1;i<=NF;i++) if($i ~ /^[0-9]+\.[0-9]+/) {gsub(/,.*/,"",$i); print "leanprover/lean4:v" $i; exit}}' > "${SRV_DIR}/lean-toolchain"
echo "[lean] Building native Lean 4 tactic JSON-RPC server..."
(cd "${SRV_DIR}" && lake build)
cp "${SRV_DIR}/.lake/build/bin/lean_tactic_server" "${PKG_DIR}/build/lean_tactic_server"
echo "[lean] Built: ${PKG_DIR}/build/lean_tactic_server"
