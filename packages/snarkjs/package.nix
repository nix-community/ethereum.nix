{
  buildNpmPackage,
  fetchFromGitHub,
  lib,
  nix-update-script,
  nodejs,
}:
buildNpmPackage rec {
  pname = "snarkjs";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "iden3";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-cscO2O6ONsj2z6Cc8aSQdSaWgB3Enkq7zYmGuAXBzZs=";
  };

  npmDepsHash = "sha256-NhQETZYtRR9RDTMOnLq6mZdZRmHWg8YVmtKq1LdJOFk=";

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
