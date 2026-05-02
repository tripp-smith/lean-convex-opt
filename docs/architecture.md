# Architecture

`cvxlean-portfolio` is a small Lean 4 package demonstrating a verified
convex optimization workflow with CvxLean.

```text
Basic.lean sample data
  -> Markowitz.lean CvxLean optimization DSL
  -> Solve.lean proof-producing DCP/conic transformation plus Clarabel solve
  -> CLI.lean printable executable output
```

The risk model uses a factor matrix `L` and minimizes

```text
0.5 * sum_i ((L * w)_i)^2
```

which is equivalent to `0.5 * wᵀ(LᵀL)w`. This representation keeps the model
close to CvxLean's DCP examples while still documenting the implied covariance
matrix for finance users.

The executable path imports `CvxLeanPortfolio.Solve`, so running
`lake exe portfolio` requires the Clarabel backend binary. Run
`scripts/check-solver.sh` to build and smoke-test it.

The Lake executable targets include `-mmacosx-version-min=14.0` as a link
argument. This keeps native Lean executables launchable on recent macOS
versions that reject Lean 4.8's default `99.0` deployment-target stamp.

The Clarabel backend is an open-source Rust executable under the CvxLean
dependency. It receives CvxLean's floating-point conic `ProblemData` as JSON and
returns the generic solution data consumed by the existing `solve` command.
MOSEK remains available as an optional legacy backend with
`CVXLEAN_SOLVER=mosek`.
