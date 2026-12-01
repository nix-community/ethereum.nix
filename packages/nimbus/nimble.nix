{ pkgs }:

pkgs.fetchFromGitHub {
  owner = "nim-lang";
  repo = "nimble";
  fetchSubmodules = true;
  # NOTE: hardcoded by ethereum.nix
  # NimbleStableCommit in ${src}/vendor/nimbus-build-system/vendor/Nim/koch.nim
  rev = "5798d2385808f6593afe77e4c36250c6ec63e53c";
  # WARNING: Requires manual updates when Nim compiler version changes.
  hash = "sha256-mxr2PdER6Nca2UK3vlMjiShWPsswX9d93OKU7rcILnI=";
}
