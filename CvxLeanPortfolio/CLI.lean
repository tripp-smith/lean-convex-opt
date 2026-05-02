import CvxLeanPortfolio.Solve

/-!
# Command line entrypoint
-/

open CvxLeanPortfolio

namespace CvxLeanPortfolio.CLI

def printWeight (i : Fin 4) : IO Unit :=
  IO.println s!"w{i.val}: {solvedWeights i}"

def run : IO UInt32 := do
  IO.println "Verified Markowitz Portfolio Optimization"
  IO.println s!"status: {solvedStatus}"
  if !solvedIsOptimal then
    IO.eprintln "The configured solver did not report PRIMAL_AND_DUAL_FEASIBLE."
    IO.eprintln "Run scripts/check-solver.sh, or set CVXLEAN_SOLVER=mosek for the legacy MOSEK backend."
    return 1
  IO.println s!"objective: {solvedValue}"
  IO.println s!"expected_return: {solvedExpectedReturn}"
  IO.println s!"risk_variance: {solvedRiskVariance}"
  IO.println s!"weight_sum: {solvedWeightSum}"
  printWeight 0
  printWeight 1
  printWeight 2
  printWeight 3
  return 0

end CvxLeanPortfolio.CLI

def main : IO UInt32 :=
  CvxLeanPortfolio.CLI.run
