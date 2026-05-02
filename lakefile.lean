import Lake
open Lake DSL

package CvxLeanPortfolio where
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩,
    ⟨`pp.proofs.withType, false⟩,
    ⟨`autoImplicit, false⟩,
    ⟨`relaxedAutoImplicit, false⟩
  ]

require CvxLean from "./.lake/packages/CvxLean"

@[default_target]
lean_lib CvxLeanPortfolio

lean_lib Tests

lean_exe portfolio where
  root := `CvxLeanPortfolio.CLI
  moreLinkArgs := #["-mmacosx-version-min=14.0"]

@[test_runner]
lean_exe tests where
  root := `Tests.Main
  moreLinkArgs := #["-mmacosx-version-min=14.0"]

script test := do
  let out ← IO.Process.output {
    cmd := "lake"
    args := #["exe", "tests"]
  }
  IO.print out.stdout
  IO.eprint out.stderr
  return out.exitCode
