{
  clang,
  cmake,
  fetchFromGitHub,
  gmpxx,
  lib,
  nix-update-script,
  stdenv,
}:
let
  inherit (stdenv.hostPlatform) system;
in
stdenv.mkDerivation rec {
  pname = "mcl";
  version = "4.46";

  src = fetchFromGitHub {
    owner = "herumi";
    repo = "mcl";
    rev = "v${version}";
    hash = "sha256-5W3Whxk/vpQcYzIgEja60DkeFNFGcpT+relQ7cUWOro=";
  };

  nativeBuildInputs = [ cmake ] ++ (lib.optionals (system == "aarch64-linux") [ clang ]);
  buildInputs = [ gmpxx ];

  cmakeFlags = lib.optionals (system == "aarch64-linux") [
    "-DCMAKE_CXX_COMPILER=clang++"
    "-DCMAKE_CXX_COMPILER_ID=Clang"
  ];

  installPhase = ''
    make PREFIX=$out/ install
  '';

  passthru = {
    category = "Libraries";
    updateScript = nix-update-script { };
  };

  meta = {
    description = "A portable and fast pairing-based cryptography library";
    homepage = "https://github.com/herumi/mcl";
    changelog = "https://github.com/herumi/mcl/releases";
    license = lib.licenses.bsd3;
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
      "aarch64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
}
