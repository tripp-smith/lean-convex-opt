import CvxLeanPortfolio.Markowitz

/-!
# Solved Markowitz instance

Importing this module runs CvxLean's proof-producing conic transformation and
configured solver command for `markowitzProblem`.
-/

noncomputable section

open CvxLean Real BigOperators Matrix Finset

namespace CvxLeanPortfolio

solve markowitzProblem

/-- Friendly alias for the generated solver status. -/
def solvedStatus := markowitzProblem.status

/-- Friendly alias for the generated optimal objective value. -/
def solvedValue := markowitzProblem.value

/-- Friendly alias for the generated optimal weights. -/
def solvedWeights := markowitzProblem.solution

/-- Expected return of the generated optimal weights. -/
def solvedExpectedReturn : Float :=
  expectedReturnFloat solvedWeights

/-- Risk variance of the generated optimal weights. -/
def solvedRiskVariance : Float :=
  riskVarianceFloat solvedWeights

/-- Sum of solved portfolio weights. -/
def solvedWeightSum : Float :=
  Vec.Computable.sum solvedWeights

/-- True when the solver reports the optimal primal/dual-feasible status. -/
def solvedIsOptimal : Bool :=
  solvedStatus == "PRIMAL_AND_DUAL_FEASIBLE"

end CvxLeanPortfolio
