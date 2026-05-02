#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKEND="$ROOT/.lake/packages/CvxLean/clarabel-backend/utils/cvxlean-clarabel"
MANIFEST="$ROOT/.lake/packages/CvxLean/clarabel-backend/Cargo.toml"

if [ "${CVXLEAN_SOLVER:-clarabel}" = "mosek" ]; then
  if ! command -v mosek >/dev/null 2>&1; then
    echo "mosek binary was not found on PATH." >&2
    echo "Install MOSEK 10.0.12 BETA and ensure the directory containing mosek is on PATH." >&2
    exit 1
  fi
  if [ ! -f "$HOME/mosek/mosek.lic" ]; then
    echo "MOSEK license was not found at $HOME/mosek/mosek.lic." >&2
    echo "Place your MOSEK license at the documented CvxLean path: \$HOME/mosek/mosek.lic." >&2
    exit 1
  fi
  echo "MOSEK binary and license look present."
  exit 0
fi

if [ ! -x "$BACKEND" ]; then
  if [ ! -f "$MANIFEST" ]; then
    echo "Clarabel backend manifest was not found at $MANIFEST." >&2
    echo "Run lake update, then rebuild the CvxLean Clarabel backend." >&2
    exit 1
  fi
  echo "Clarabel backend binary was not found; building it with cargo..." >&2
  cargo build --release --manifest-path "$MANIFEST"
  mkdir -p "$(dirname "$BACKEND")"
  cp "$ROOT/.lake/packages/CvxLean/clarabel-backend/target/release/cvxlean-clarabel" "$BACKEND"
fi

echo '{"total_dim":1,"objective":{"a":[1.0],"b":0.0},"scalar_constraints":[{"cone":"PosOrth","affine":{"n":0,"m":1,"A":[],"a":[1.0],"b":0.0}}],"matrix_constraints":[],"sections":[1]}' \
  | "$BACKEND" \
  | grep -q '"status":"PRIMAL_AND_DUAL_FEASIBLE"'

echo "Clarabel backend looks present and runnable."
