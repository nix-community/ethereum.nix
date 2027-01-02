{
  bls_1_86,
  buildGoModule,
  fetchFromGitHub,
  lib,
  mcl,
  nix-update-script,
}:
buildGoModule rec {
  pname = "ssv-dkg";
  version = "4.0.0-hoodi.0";

  src = fetchFromGitHub {
    owner = "ssvlabs";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-jJmaMYuf4LY7+3NGUsuuupff9gxV108BSJ7Hj2ovVHQ=";
  };

  vendorHash = "sha256-OMyIWBfqoYNTDeqodbQPvL1UWiIGWoVaqCaFM7ZnGSY=";

  buildInputs = [
    bls_1_86
    mcl
  ];

  subPackages = [ "cmd/ssv-dkg" ];

  ldflags = [ "-X main.Version=v${version}" ];

  passthru = {
    category = "SSV";
    updateScript = nix-update-script { };
  };

  meta = with lib; {
    description = "The ssv-dkg tool enable operators to participate in ceremonies to generate distributed validator keys for Ethereum stakers.";
    homepage = "https://github.com/ssvlabs/ssv-dkg";
    changelog = "https://github.com/ssvlabs/ssv-dkg/releases";
    license = with licenses; [ gpl3Plus ];
    mainProgram = "ssv-dkg";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
      "aarch64-linux"
    ];
    sourceProvenance = [ sourceTypes.fromSource ];
  };
}
