# cvxlean-portfolio

A Lean 4 Lake package demonstrating verified Markowitz portfolio optimization
with CvxLean and Clarabel.

The project models a fixed four-asset long-only mean-variance portfolio,
performs CvxLean's proof-producing DCP transformation to conic form, solves the
problem with an open-source Clarabel backend, and exposes both a reusable Lean
library and a runnable CLI.

## Requirements

- Lean through `elan`
- Rust/Cargo, used to build the Clarabel backend
- Optional: MOSEK 10.0.12 BETA and license if `CVXLEAN_SOLVER=mosek`

Clarabel is the default solver. MOSEK remains available as a legacy backend
through `CVXLEAN_SOLVER=mosek`.

## Quickstart

```bash
lake update
scripts/check-solver.sh
lake build
lake exe portfolio
lake test
```

Expected output includes:

```text
status: PRIMAL_AND_DUAL_FEASIBLE
objective: 0.00375005566
expected_return: 0.12
w0: 0.0304267106
w1: 0.615955482
w2: 0.0
w3: 0.353617807
```

Small numerical differences are normal.

## Mathematical Model

The v1 instance uses four assets with expected returns:

```text
mu = [0.18, 0.14, 0.11, 0.08]
rMin = 0.12
```

The optimization problem is:

```text
minimize    0.5 * sum_i ((L * w)_i)^2
subject to  w_i >= 0
            sum_i w_i = 1
            mu^T w >= rMin
```

where `L` is the fixed risk-factor matrix in
`CvxLeanPortfolio/Basic.lean`. The implied covariance matrix is `LᵀL`.

## Library Usage

```lean
import CvxLeanPortfolio

#check CvxLeanPortfolio.markowitzProblem
#check CvxLeanPortfolio.solvedWeights
#eval CvxLeanPortfolio.solvedStatus
```

Core modules:

- `CvxLeanPortfolio.Basic`: sample data and math helpers
- `CvxLeanPortfolio.Markowitz`: CvxLean DSL problem
- `CvxLeanPortfolio.Solve`: generated conic form, status, value, solution
- `CvxLeanPortfolio.CLI`: executable entrypoint

## Troubleshooting

If `scripts/check-solver.sh` fails for the default Clarabel backend, confirm
that Cargo is installed and rerun:

```bash
scripts/check-solver.sh
```

For the optional MOSEK backend, run with `CVXLEAN_SOLVER=mosek` and ensure:

```bash
command -v mosek
test -f "$HOME/mosek/mosek.lic"
```

If `lake update` fails, confirm that `elan` can install the Lean version in
`lean-toolchain`.

On recent macOS versions, Lean 4.8 native executables may be rejected by `dyld`
if they are linked with the toolchain's default deployment-target stamp. This
package sets `-mmacosx-version-min=14.0` for the `portfolio` and `tests`
executables in `lakefile.lean`; keep that link argument unless the project
moves to a Lean toolchain that no longer needs it.

## Verification

Run:

```bash
lake build CvxLeanPortfolio.Basic CvxLeanPortfolio.Markowitz
scripts/check-solver.sh
lake build
lake test
lake exe portfolio
```

The non-solver build command above checks the reusable data/model modules
without invoking the external solver. The remaining commands import
`CvxLeanPortfolio.Solve` and therefore run CvxLean's `solve` command at Lean
elaboration time.
