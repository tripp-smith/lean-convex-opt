import Tests.TestMarkowitz
import Tests.TestSolve

def main : IO UInt32 := do
  if solvedChecksPass then
    IO.println "portfolio tests passed"
    return 0
  else
    IO.eprintln "portfolio tests failed"
    return 1
