import CvxLeanPortfolio.Solve

/-!
Regression checks for the solved portfolio instance.
-/

noncomputable section

open CvxLeanPortfolio

#check markowitzProblem.conicForm
#eval solvedStatus
#eval solvedValue
#eval solvedWeights

def solverTolerance : Float := 1.0e-5
def tightTolerance : Float := 1.0e-6

def weightsCloseToReference : Bool :=
  approxEq solverTolerance (solvedWeights 0) (referenceWeights 0) &&
  approxEq solverTolerance (solvedWeights 1) (referenceWeights 1) &&
  approxEq solverTolerance (solvedWeights 2) (referenceWeights 2) &&
  approxEq solverTolerance (solvedWeights 3) (referenceWeights 3)

def solvedChecksPass : Bool :=
  solvedIsOptimal &&
  approxEq tightTolerance solvedWeightSum 1.0 &&
  approxEq solverTolerance solvedExpectedReturn referenceReturn &&
  approxEq solverTolerance solvedValue referenceObjective &&
  weightsCloseToReference

#eval solvedChecksPass
