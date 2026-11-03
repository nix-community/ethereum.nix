{
  autoPatchelfHook,
  fetchurl,
  lib,
  nix-update-script,
  stdenv,
  versionCheckHook,
  zlib,
}:
stdenv.mkDerivation rec {
  pname = "staking-deposit-cli";
  version = "1.4.0";

  src = fetchurl {
    url = "https://github.com/ethstaker/ethstaker-deposit-cli/releases/download/v${version}/ethstaker_deposit-cli-f5bb1fa-linux-amd64.tar.gz";
    hash = "sha256-9M86cUTfRINTCsb50HSNb2BrGFXPDkwP5SculMKRHZU=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [ zlib ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    mv ./deposit $out/bin/deposit

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru = {
    category = "Staking Tools";
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Secure key generation for deposits (ethstaker fork)";
    homepage = "https://github.com/ethstaker/ethstaker-deposit-cli/";
    changelog = "https://github.com/ethstaker/ethstaker-deposit-cli/releases";
    license = lib.licenses.cc0;
    mainProgram = "deposit";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
