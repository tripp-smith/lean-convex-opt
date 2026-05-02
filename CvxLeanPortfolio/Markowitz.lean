import CvxLeanPortfolio.Basic

/-!
# Markowitz portfolio model

The problem is the fixed four-asset long-only mean-variance portfolio:
minimize half the factor variance subject to budget, nonnegativity, and a
minimum expected-return constraint.
-/

noncomputable section

open CvxLean Real BigOperators Matrix Finset

namespace CvxLeanPortfolio

/-- Long-only Markowitz portfolio optimization problem for the sample data. -/
def markowitzProblem :=
  optimization (w : Fin 4 → ℝ)
    minimize (0.5 * Vec.sum ((Matrix.mulVec riskFactors w) ^ 2) : ℝ)
    subject to
      nonneg₀ : 0 ≤ w 0
      nonneg₁ : 0 ≤ w 1
      nonneg₂ : 0 ≤ w 2
      nonneg₃ : 0 ≤ w 3
      budget : Vec.sum w = 1
      min_return : rMin ≤ Matrix.dotProduct mu w

end CvxLeanPortfolio
