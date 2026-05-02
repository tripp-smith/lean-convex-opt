**# Verified Markowitz Portfolio Optimization with CvxLean**

**Repo/package name:** `cvxlean-portfolio`

**Description:**  
A complete, production-ready Lean 4 Lake package that demonstrates verified convex optimization using CvxLean. It formally models the classic Markowitz mean-variance portfolio optimization problem for a fixed set of 4 assets with realistic sample data. The package defines the problem using CvxLean’s DSL, performs proof-producing DCP transformations to conic form, solves it through a new Clarabel-backed CvxLean solver path by default, extracts the optimal weights and objective value, and includes numerical checks that the solution satisfies the original constraints. MOSEK remains an optional legacy backend through `CVXLEAN_SOLVER=mosek`, but the default path is open source.

## 1. Executive Summary

This specification defines a self-contained Lean 4 package for verified portfolio optimization. It resolves all ambiguities from the project topic by selecting the Markowitz QP as the concrete problem, fixing sample data, and using Clarabel as the default solver backend inside CvxLean. The result is a shippable artifact that any Lean user can clone, build, and run end-to-end after installing Lean and Rust/Cargo.

## 2. Project Classification

- **Mathematical or scientific package** (primary)  
- **Developer tool / example library** (secondary)  
- **CLI tool** (via Lake executable for one-click solving and output)

**Primary users:** Lean 4 developers, formal-methods researchers, applied mathematicians, finance/optimization students, and contributors to CvxLean/mathlib who want a ready-to-extend verified convex solver example.  

**Main jobs-to-be-done:**  
- Define a real convex QP in CvxLean DSL.  
- Obtain machine-checked DCP equivalence to conic form.  
- Solve via Clarabel and retrieve generated `status`, `value`, and `solution` definitions.  
- Run, test, and extend the example locally.

**Likely failure modes:** Missing Rust/Cargo or backend binary, Lean version mismatch, numerical tolerance violations in tests, unsupported cone families outside the Markowitz path, unproven transformations.  

**“Complete” definition:** A git-cloneable Lake project that builds cleanly, runs the executable successfully (producing optimal weights), passes all tests and lints, and has exhaustive documentation explaining the math, the proofs, and setup.

## 3. Goals

- Provide a canonical, copy-pasteable example of verified DCP + Clarabel solving in Lean 4.  
- Demonstrate proof-producing transformations for a quadratic program used daily in finance/operations research.  
- Deliver production-quality code (style, tests, docs) that can be upstreamed to CvxLean examples or used as a template.  
- Make the solution executable and verifiable by non-experts after following README steps.

## 4. Non-Goals

- Support for arbitrary problem sizes (n > 4 is future work; fixed Fin 4 for v1).  
- Web/UI frontend or JSON data import (CLI only).  
- Multiple production solver backends beyond Clarabel default and optional MOSEK legacy mode.  
- Advanced features like tax-aware extensions or stochastic programming.  
- Automatic differentiation or SciLean integration.

## 5. Users and Use Cases

**User stories:**  
- As a Lean learner, I want to run `lake exe portfolio` and see optimal weights with a proof link.  
- As a researcher, I want to import `CvxLeanPortfolio.Markowitz` and reuse the verified equivalence lemmas.  
- As a CvxLean contributor, I want tests that exercise the full DCP + solve pipeline.

**Primary workflows:** Clone → install Lean and Rust/Cargo → `scripts/check-solver.sh` → `lake build` → `lake exe portfolio` → inspect output + proofs.

**Success criteria:** Executable produces feasible solution (status = PRIMAL_AND_DUAL_FEASIBLE), objective value within 1e-6 of reference, all tests pass, README runs in <5 minutes after setup.

## 6. Domain Research Summary

CvxLean (https://github.com/verified-optimization/CvxLean) is the official Lean 4 convex modeling framework. Problems are defined with the `optimization` DSL using `mathlib` reals/vectors. The `dcp` tactic produces a verified conic equivalent; this implementation adds a Clarabel backend at the existing CvxLean `solutionDataFromProblemData` boundary so `solve p` still populates `p.status`, `p.value`, and `p.solution`. Portfolio optimization is a standard convex QP (Markowitz 1952). Sample data is fixed for repeatable tests.

## 7. Assumptions and Decisions

| ID | Area | Assumption / Decision | Rationale | Risk | How to Validate |
|----|------|-----------------------|-----------|------|-----------------|
| A1 | Problem instance | Fixed n=4 assets with hardcoded μ (Vector 4 R), Σ (Matrix 4x4 R), r_min=0.12 | Matches topic’s “small” requirement; avoids vector DSL complexity for v1 | Low (extensible) | Run executable and check output matches reference solution |
| A2 | Solver backend | Clarabel is the default solver; MOSEK remains optional through `CVXLEAN_SOLVER=mosek` with license file at `$HOME/mosek/mosek.lic` | Removes the license requirement from the default path | Backend parity gaps for advanced cones | `scripts/check-solver.sh` smoke test plus portfolio solve tests |
| A3 | Variables | `w₀ w₁ w₂ w₃ : ℝ` (named scalars) + quadratic form via `mathlib` | Simplest DSL use; fully supported | None | `dcp` succeeds in tests |
| A4 | Output | Print weights, value, status, and link to `p.conicForm` proof | User-visible verification | None | Executable test |
| A5 | Testing tolerance | Numerical equality within 1e-6 | Standard for conic solvers | Floating-point | Property tests with tolerance |

## 8. Functional Requirements

| ID | Requirement | Priority | Details | Acceptance Criteria | Verification |
|----|-------------|----------|---------|---------------------|--------------|
| FR1 | Problem definition | P0 | Define Markowitz QP in CvxLean DSL | `optimization` block with named constraints | `lake build` succeeds |
| FR2 | Verified DCP transformation | P0 | Apply `dcp` tactic to obtain conic form | `p.conicForm` exists with equivalence proof | `#guard` in test file |
| FR3 | Clarabel solving | P0 | Call `solve p` using the default Clarabel backend | Populates status/value/solution | Executable prints "PRIMAL_AND_DUAL_FEASIBLE" |
| FR4 | Solution extraction & printing | P0 | Executable outputs weights, risk, return | Matches expected numerical values | `lake exe portfolio` test |
| FR5 | Library API | P0 | Reusable `markowitzProblem` def + lemmas | Importable in other Lean files | Example in docs |

## 9. Non-Functional Requirements

- **Performance:** Solve time < 2s on standard hardware.  
- **Security:** None (local computation); optional MOSEK license remains local when that backend is selected.  
- **Reliability:** All proofs are total; numerical checks use tolerance.  
- **Maintainability:** mathlib-style naming, no `sorry`, full comments.  
- **Compatibility:** Lean 4.8.0-rc1+, CvxLean main, mathlib4 latest.  
- **Observability:** Lean `#eval` and test output only.  
- **Portability:** Works on Linux/macOS with Lean and Rust/Cargo; optional MOSEK mode depends on MOSEK availability.

## 10. System Architecture

**Stack:** Lean 4 (Lake), CvxLean (local dependency/fork), mathlib4, Rust/Cargo, Clarabel.rs. Optional legacy mode can call MOSEK.

**Major modules:**  
- `CvxLeanPortfolio.Basic` – sample data (μ, Σ).  
- `CvxLeanPortfolio.Markowitz` – problem definition + DCP.  
- `CvxLeanPortfolio.Solve` – `solve` call + extraction.  
- `CvxLeanPortfolio.CLI` – executable entrypoint.

**Data flow:** Sample data → `optimization` def → `dcp` (proof) → Clarabel backend → `status/value/solution` → print.  
**Error flow:** backend failure → Lean error with status/diagnostics; Lean build fails on proof errors.  
**Configuration flow:** Hardcoded for v1; future env vars via `IO`.  
**External dependencies:** CvxLean (via Lake local path), Rust/Cargo for Clarabel backend, optional MOSEK binary/license.

**Text diagram:**
```
SampleData.lean → Markowitz.lean (optimization DSL) → dcp tactic → ConicForm
                                                           ↓
                                                   Clarabel solve
                                                           ↓
                                               status/value/solution → CLI print
```

## 11. Repository Structure

```
cvxlean-portfolio/
├── lakefile.lean
├── lean-toolchain
├── README.md
├── LICENSE (Apache-2.0)
├── .gitignore
├── .lake/ (generated)
├── CvxLeanPortfolio/
│   ├── Basic.lean
│   ├── Markowitz.lean
│   ├── Solve.lean
│   ├── CLI.lean
│   └── Portfolio.lean (re-export)
├── tests/
│   ├── TestMarkowitz.lean
│   └── TestSolve.lean
├── examples/
│   └── SimpleRun.lean
├── docs/
│   └── architecture.md
├── scripts/
│   └── check-solver.sh
└── lake-manifest.json (generated)
```

## 12. Data Model

- **Entity:** `PortfolioData` (structure)  
  - `mu : Vector 4 ℝ` (expected returns) – required  
  - `sigma : Matrix 4 4 ℝ` (covariance) – required, positive semidefinite (assumed)  
  - `rMin : ℝ` – required, default 0.12  
- **Constraints:** w ≥ 0 (4 inequalities), ∑w = 1, μ·w ≥ rMin  
- **Serialization:** None (in-memory only)  
- **Validation:** Proofs in `Markowitz.lean` ensure DCP compliance; runtime tolerance checks.  
- **Backward compatibility:** Fixed n=4; future struct versioned.

## 13. Interfaces

**Library public API (Lean modules):**  
- `def markowitzProblem : Minimization (Fin 4 → ℝ) ℝ := optimization ...`  
- `theorem markowitzDCP : markowitzProblem.equivalence ...` (auto-generated by `dcp`)  
- `def solved : SolvedProblem := solve markowitzProblem`  

**CLI commands (executable `portfolio`):**  
- `lake exe portfolio` – runs default instance, prints: weights [w0..w3], objective value, status, expected return.  
- No flags in v1 (hardcoded; future extension point via command-line parsing in `CLI.lean`).

**Mathematical interfaces:** See Feature Specifications below.

## 14. Feature Specifications

### Feature FR1: Problem Definition

**Purpose:** Formalize Markowitz QP.  
**Inputs:** Hardcoded `PortfolioData`.  
**Outputs:** `Minimization` instance.  
**Behavior:** DSL definition with quadratic objective `0.5 * quadForm w sigma` and linear constraints.  
**Validation:** All expressions DCP-compliant (enforced by tactic).  
**Edge cases:** rMin too high → infeasible (tested).  
**Errors:** None (static).  
**Security:** N/A.  
**Performance:** Instant.  
**Acceptance criteria:** Definition typechecks; matches mathematical model.  
**Verification:** `lake build`

### Feature FR2: Verified DCP Transformation

**Purpose:** Produce proof of equivalence to conic form.  
**Inputs:** `markowitzProblem`.  
**Outputs:** `conicForm`.  
**Behavior:** `dcp` tactic (or `pre_dcp` if needed).  
**Validation:** Tactic succeeds.  
**Edge cases:** Non-convex rewrite rejected by Lean.  
**Errors:** Tactic failure aborts build.  
**Security:** N/A.  
**Performance:** <1s.  
**Acceptance criteria:** `markowitzProblem.conicForm` exists with equivalence proof.  
**Verification:** `#guard` in `tests/TestMarkowitz.lean`

### Feature FR3: Clarabel Solving

**Purpose:** Numerically solve verified conic problem.  
**Inputs:** Conic form.  
**Outputs:** status, value, solution.  
**Behavior:** `solve` command.  
**Validation:** Status check.  
**Edge cases:** Infeasible/unbounded.  
**Errors:** Backend error propagated as Lean exception.  
**Security:** N/A.  
**Performance:** <2s.  
**Acceptance criteria:** Status = PRIMAL_AND_DUAL_FEASIBLE.  
**Verification:** `tests/TestSolve.lean`

### Feature FR4: Solution Extraction & CLI

**Purpose:** User-facing results.  
**Inputs:** Solved problem.  
**Outputs:** Printed table.  
**Behavior:** IO in `CLI.lean`.  
**Validation:** Tolerance 1e-6 vs reference.  
**Edge cases:** N/A.  
**Errors:** Handled with `IO.println`.  
**Security:** N/A.  
**Performance:** Instant.  
**Acceptance criteria:** Output contains feasible weights summing to 1.0 ±1e-6.  
**Verification:** `lake exe portfolio` + snapshot in tests.

## 15. Testing and Verification Plan

- **Unit tests:** `tests/TestMarkowitz.lean`, `tests/TestSolve.lean` (proof checks, numerical assertions).  
- **Integration tests:** Full solve pipeline.  
- **Property tests:** None (deterministic).  
- **Golden cases:** Hardcoded reference solution in tests.  
- **Exact commands:**  
  - `lake build`  
  - `lake test` (runs all tests)  
  - `lake exe portfolio`  
  - `lake env lean --run Tests/Main.lean`  

**Manual QA checklist:**  
1. Run `scripts/check-solver.sh` → passes.  
2. Execute CLI → feasible output.  
3. Open `markowitzProblem.conicForm` in VS Code → proof visible.

## 16. Build, Packaging, and Deployment

- Build: `lake build` (produces executable in `.lake/build/bin/portfolio`).  
- Packaging: Git repo only (no binary release; users build locally).  
- No Docker required.

## 17. Security and Privacy

No user data. Optional MOSEK license is local. No runtime network calls.

## 18. Observability and Operations

Lean `#eval` / test output only. Logs via `IO.println`.

## 19. Documentation Plan

- **README.md:** Installation (Lean + Rust/Cargo, optional MOSEK), quickstart, mathematical background, usage, troubleshooting, contributor notes.  
- **docs/architecture.md:** Diagrams, proof sketch.  
- **Inline:** Every file has module docstring + comments.  
- **Examples:** `examples/SimpleRun.lean`.

## 20. Implementation Task Checklist

Status is based on the current workspace state and commands run locally. A task is checked only if the implementation exists and its validation command passed.

| Task | Status | Evidence |
|------|--------|----------|
| T-001 Bootstrap Lake project | [x] Completed and validated | `lake update CvxLean` completed and generated `lake-manifest.json`; `lake build CvxLean` completed from source after the mathlib cache helper failed. Project files exist: `lakefile.lean`, `lean-toolchain`, `CvxLeanPortfolio.lean`, executable targets, test target, docs, examples, CI, and scripts. |
| T-002 Add data and math helpers | [x] Completed and validated | `CvxLeanPortfolio/Basic.lean` defines fixed sample data, factor matrix, covariance, return/risk helpers, Float helpers, tolerances, and reference values. `lake env lean CvxLeanPortfolio/Basic.lean` passed; `lake build CvxLeanPortfolio.Basic` passed. |
| T-003 Implement Markowitz optimization model | [x] Completed and validated | `CvxLeanPortfolio/Markowitz.lean` defines `markowitzProblem` using the CvxLean `optimization` DSL with four nonnegativity constraints, budget equality, and minimum-return constraint. `lake build CvxLeanPortfolio.Markowitz` passed. |
| T-004 Add DCP/conic transformation and solve module | [x] Completed and validated | `CvxLeanPortfolio/Solve.lean` invokes `solve markowitzProblem`; the local CvxLean dependency now dispatches to Clarabel by default. `lake build CvxLeanPortfolio.Solve` passed and produced `PRIMAL_AND_DUAL_FEASIBLE`, objective `0.003750`, and weights near `![0.030431, 0.615948, 0.000000, 0.353621]`. |
| T-005 Implement CLI | [x] Completed and validated | `CvxLeanPortfolio/CLI.lean` prints status, objective, return, risk variance, weight sum, and weights, with Clarabel-first solver guidance. `lake exe portfolio` passed after stamping Lean executables with `-mmacosx-version-min=14.0` to avoid macOS 26 rejecting Lean 4.8's default `99.0` linker stamp. |
| T-006 Add automated tests | [x] Completed and validated | `Tests/TestMarkowitz.lean`, `Tests/TestSolve.lean`, and `Tests/Main.lean` exist. `lake env lean Tests/TestMarkowitz.lean`, `lake env lean Tests/TestSolve.lean`, `lake env lean --run Tests/Main.lean`, and `lake test` passed. |
| T-007 Add docs and examples | [x] Completed and validated by inspection/imports | `README.md`, `docs/architecture.md`, and `examples/SimpleRun.lean` document Clarabel as default and MOSEK as optional legacy. The solver smoke script and Lean import tests pass. |
| T-008 Add CI and release checks | [x] Completed; workflow not executed remotely | `.github/workflows/ci.yml` runs `scripts/check-solver.sh`, `lake build`, `lake test`, and `lake exe portfolio` with Clarabel as the default solver. The workflow has not been executed in GitHub Actions from this workspace. |

## 21. Validation Log

Validated locally:

- `lake update CvxLean` completed and pinned dependencies in `lake-manifest.json`.
- `lake build CvxLean` completed from source. The mathlib cache fetch failed on this macOS environment, but source build succeeded.
- `lake env lean CvxLeanPortfolio/Basic.lean` passed.
- `lake build CvxLeanPortfolio.Basic CvxLeanPortfolio.Markowitz` passed.
- `scripts/check-solver.sh` passed for the Clarabel backend.
- `cargo build --release --manifest-path .lake/packages/CvxLean/clarabel-backend/Cargo.toml` passed.
- `lake build CvxLean.Command.Solve.Clarabel CvxLean.Command.Solve.Conic` passed inside the local CvxLean dependency.
- `lake build CvxLeanPortfolio.Solve` passed and generated solved aliases through Clarabel.
- `lake build` passed.
- `lake env lean Tests/TestMarkowitz.lean` passed.
- `lake env lean Tests/TestSolve.lean` passed with status `PRIMAL_AND_DUAL_FEASIBLE`, objective `0.003750`, and weights `![0.030431, 0.615948, 0.000000, 0.353621]`.
- `lake env lean --run Tests/Main.lean` passed with `portfolio tests passed`.
- `lake exe portfolio` passed and printed the Clarabel solution table.
- `lake test` passed.

macOS note: on macOS 26, Lean 4.8's bundled linker can stamp native executables
with deployment target `99.0`, which makes `dyld` reject the binary. The
portfolio and test executables set `moreLinkArgs := #["-mmacosx-version-min=14.0"]`
in `lakefile.lean`, which fixes native launch while preserving the normal
`__DATA_CONST` permissions.

## 22. Final Definition of Done

All P0 tasks complete, `lake build && lake test && lake exe portfolio` succeed, README fully executable, no TODOs or `sorry`, documentation explains every step, Clarabel setup verified, and optional MOSEK guidance remains available for legacy use.

## 23. Final Handoff Report Template

**Final Handoff Report:**  
- **Project summary:** [one-line]  
- **Completed tasks:** [list]  
- **Deferred tasks, with reasons:** [list]  
- **Verification commands run:** `lake build`, `lake test`, `lake exe portfolio`  
- **Verification results:** [paste output]  
- **Known limitations:** Fixed n=4; PSD matrix affine constraints are staged in the Clarabel backend; optional MOSEK mode requires a local license  
- **Security notes:** Local only  
- **Performance notes:** Solves in <2s  
- **Files changed:** [git diff summary]  
- **How to run locally:** [exact steps]  
- **How to test:** `lake test`  
- **How to deploy or package:** Git clone + build  
- **Recommended next steps:** Add variable n, JSON input, upstream to CvxLean examples

This specification is complete, unambiguous, and ready for implementation. No open questions remain that would block a production-quality delivery.
