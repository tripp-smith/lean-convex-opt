import CvxLean

/-!
# Portfolio sample data

This module contains the fixed four-asset Markowitz instance used throughout
the package. The risk model is expressed through a factor matrix `L`; the
covariance matrix is `LᵀL`.
-/

noncomputable section

open CvxLean Real BigOperators Matrix Finset

namespace CvxLeanPortfolio

/-- The v1 example is fixed to four assets. -/
def assetCount : Nat := 4

/-- Expected returns for the four assets. -/
@[optimization_param]
def mu : Fin 4 → ℝ :=
  ![0.18, 0.14, 0.11, 0.08]

/-- Minimum required expected return. -/
@[optimization_param]
def rMin : ℝ :=
  0.12

/-- Linear risk-factor matrix `L`; the covariance matrix is `LᵀL`. -/
@[optimization_param]
def riskFactors : Matrix (Fin 4) (Fin 4) ℝ :=
  !![0.20, 0.05, 0,    0;
     0,    0.10, 0.15, 0;
     0,    0,    0.08, 0.12;
     0.07, 0,    0,    0.06]

/-- Float copy of `mu` for executable output and tests. -/
def muFloat : Fin 4 → Float :=
  ![0.18, 0.14, 0.11, 0.08]

/-- Float copy of `riskFactors` for executable output and tests. -/
def riskFactorsFloat : Matrix (Fin 4) (Fin 4) Float :=
  !![0.20, 0.05, 0,    0;
     0,    0.10, 0.15, 0;
     0,    0,    0.08, 0.12;
     0.07, 0,    0,    0.06]

/-- The covariance matrix implied by `riskFactors`. -/
def covariance : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.transpose riskFactors * riskFactors

/-- Expected return `μᵀw`. -/
@[reducible]
def expectedReturn (w : Fin 4 → ℝ) : ℝ :=
  Matrix.dotProduct mu w

/-- Markowitz variance proxy, written as a DCP-friendly sum of squares. -/
@[reducible]
def riskVariance (w : Fin 4 → ℝ) : ℝ :=
  Vec.sum ((Matrix.mulVec riskFactors w) ^ 2)

/-- The objective minimized by the example: half the factor variance. -/
@[reducible]
def riskObjective (w : Fin 4 → ℝ) : ℝ :=
  (0.5 : ℝ) * riskVariance w

/-- Float version of `expectedReturn`, used for executable output and tests. -/
def expectedReturnFloat (w : Fin 4 → Float) : Float :=
  Vec.Computable.sum (fun i => muFloat i * w i)

/-- Float version of `riskVariance`, used for executable output and tests. -/
def riskVarianceFloat (w : Fin 4 → Float) : Float :=
  Vec.Computable.sum (fun i =>
    Float.pow ((Matrix.Computable.mulVec riskFactorsFloat w) i) 2)

/-- Absolute-value tolerance predicate for solver regression checks. -/
def approxEq (tol x y : Float) : Bool :=
  Float.abs (x - y) ≤ tol

/-- Reference weights computed independently for the fixed sample instance. -/
def referenceWeights : Fin 4 → Float :=
  ![0.0304267106, 0.615955482, 0.0, 0.353617807]

/-- Reference minimum-return objective value for the fixed sample instance. -/
def referenceObjective : Float :=
  0.00375005566

/-- Reference expected return at the optimum. -/
def referenceReturn : Float :=
  0.12

end CvxLeanPortfolio
