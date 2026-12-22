#!/usr/bin/env bash
set -euo pipefail
PKG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PKG_DIR"
mkdir -p build

LITORCH_ROOT="${LITORCH_ROOT:-$(cd "$PKG_DIR/../.." && pwd)}"
LITORCH_INCLUDE_DIR="${LITORCH_INCLUDE_DIR:-$LITORCH_ROOT/include}"
LITORCH_SRC_DIR="${LITORCH_SRC_DIR:-$LITORCH_ROOT/src}"
LITORCH_TORCH_PREFIX="${LITORCH_TORCH_PREFIX:-}"
LITORCH_CXX_STD="${LITORCH_CXX_STD:-c++20}"
LITORCH_CXX11_ABI="${LITORCH_CXX11_ABI:-1}"

UNAME_S="$(uname -s)"
CXX="${CXX:-$([ "$UNAME_S" = "Darwin" ] && echo clang++ || echo g++)}"
if [ "$UNAME_S" = "Darwin" ]; then
    SHARED_FLAGS="-dynamiclib -undefined dynamic_lookup"
    TORCH_RPATH="-Wl,-rpath,$LITORCH_TORCH_PREFIX/lib"
else
    SHARED_FLAGS="-shared"
    TORCH_RPATH="-Wl,-rpath,$LITORCH_TORCH_PREFIX/lib"
fi

CXXFLAGS="-std=${LITORCH_CXX_STD} -O3 -fPIC -D_GLIBCXX_USE_CXX11_ABI=${LITORCH_CXX11_ABI}"
CORE_INC="-I${LITORCH_SRC_DIR} -I${LITORCH_INCLUDE_DIR}"
TORCH_INC=""
TORCH_LD=""
TORCH_LIBS=""
if [ -n "$LITORCH_TORCH_PREFIX" ] && [ -d "$LITORCH_TORCH_PREFIX/include" ]; then
    TORCH_INC="-isystem ${LITORCH_TORCH_PREFIX}/include -isystem ${LITORCH_TORCH_PREFIX}/include/torch/csrc/api/include"
    TORCH_LD="-L${LITORCH_TORCH_PREFIX}/lib ${TORCH_RPATH}"
    TORCH_LIBS="-ltorch -ltorch_cpu -lc10"
fi

DEST="${PKG_DIR}/.opt/faiss"
FAISS_PREFIX=""
for d in "$DEST" /opt/homebrew /usr/local /usr; do
    [ -f "$d/include/faiss/Index.h" ] && FAISS_PREFIX="$d" && break
done
if [ -z "$FAISS_PREFIX" ]; then
    if command -v conda >/dev/null 2>&1; then
        echo "[faiss] Installing libfaiss CPU via conda-forge into $DEST..."
        conda create -y -p "$DEST" -c conda-forge --override-channels "libfaiss=*=*_cpu"
        FAISS_PREFIX="$DEST"
    else
        echo "Error: FAISS headers not found. Run './lipip install faiss --sys-deps' or install libfaiss-dev." >&2
        exit 1
    fi
fi
FAISS_INC=""
FAISS_LD=""
if [ "$FAISS_PREFIX" != "/usr" ] && [ "$FAISS_PREFIX" != "/usr/local" ]; then
    FAISS_INC="-isystem ${FAISS_PREFIX}/include"
    FAISS_LD="-L${FAISS_PREFIX}/lib -Wl,-rpath,${FAISS_PREFIX}/lib"
fi
OMP_FLAGS=$([ "$UNAME_S" = "Darwin" ] && echo "" || echo "-fopenmp")
echo "[faiss] Compiling build/liblitorch_faiss.so..."
# shellcheck disable=SC2086
"$CXX" $CXXFLAGS $OMP_FLAGS $SHARED_FLAGS $CORE_INC $TORCH_INC $FAISS_INC native/faiss_ext.cpp $TORCH_LD $FAISS_LD $TORCH_LIBS -lfaiss $OMP_FLAGS -o build/liblitorch_faiss.so
