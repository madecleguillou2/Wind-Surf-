#!/usr/bin/env bash
set -euo pipefail

echo "========================================================"
echo "  WIND 3D - Compilation C++17 / OpenGL 3.3 (Linux/macOS)"
echo "========================================================"

if ! command -v cmake >/dev/null 2>&1; then
  echo "[ERREUR] cmake est introuvable. Installez cmake (>= 3.16)."
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "[ERREUR] git est introuvable. Requis pour recuperer GLFW/GLM/ImGui/miniaudio."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/build"

echo "[1/2] Configuration CMake..."
cmake -S "$SCRIPT_DIR" -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE=Release

echo "[2/2] Compilation Release..."
JOBS="$(getconf _NPROCESSORS_ONLN 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)"
cmake --build "$BUILD_DIR" --config Release -j "$JOBS"

echo ""
echo "========================================================"
echo "  SUCCES ! Lancez le jeu avec :"
echo "  $BUILD_DIR/wind3d"
echo "========================================================"
