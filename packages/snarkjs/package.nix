{
  buildNpmPackage,
  fetchFromGitHub,
  lib,
  nix-update-script,
  nodejs,
}:
buildNpmPackage rec {
  pname = "snarkjs";
  version = "0.8.1";

  src = fetchFromGitHub {
    owner = "iden3";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-h760AqCmOz6lHR8XvorEtwiCgCcGMm6EkpaVaXgPtHE=";
  };

  npmDepsHash = "sha256-gpPaYlvFaLjxuwrc0fRKlhJX7yUCgbn5Rie+pukVMn4=";

  passthru = {
    category = "Development Tools";
    updateScript = nix-update-script { };
  };

  meta = with lib; {
    mainProgram = "snarkjs";
    description = "zkSNARK implementation in JavaScript & WASM";
    homepage = "https://github.com/iden3/snarkjs";
    changelog = "https://github.com/iden3/snarkjs/releases";
    license = with licenses; [ gpl3Only ];
    inherit (nodejs.meta) platforms;
    sourceProvenance = with sourceTypes; [ fromSource ];
  };
}
