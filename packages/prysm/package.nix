{
  bls_1_86,
  blst,
  buildGoModule,
  ckzg,
  fetchFromGitHub,
  lib,
  libelf,
  nix-update-script,
  stdenv,
  versionCheckHook,
}:
buildGoModule rec {
  pname = "prysm";
  version = "7.3.3";

  src = fetchFromGitHub {
    owner = "prysmaticlabs";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-OSvDCtS1jjyZL0HqhNEPXpkidPDbnWsVQe1YJpQjok0=";
  };

  vendorHash = "sha256-EJDXoEqgqhwTvg9aGAQvI6sdmA9JRhYKR10YfldqokM=";

  buildInputs = [
    bls_1_86
    blst
    ckzg
    libelf
  ];

  preBuild = ''
    # Go >= 1.27.4 refuses .syso files that are ar archives ("archive not
    # allowed as .syso"); hashtree ships its kernels that way. Merge this
    # platform's archive members into a single relocatable object.
    syso=vendor/github.com/OffchainLabs/hashtree/hashtree_${stdenv.hostPlatform.go.GOOS}_${stdenv.hostPlatform.go.GOARCH}.syso
    if [ "$(head -c 8 "$syso")" = '!<arch>' ]; then
      members=$(mktemp -d)
      (cd "$members" && $AR x "$OLDPWD/$syso")
      chmod u+w "$(dirname "$syso")"
      rm -f "$syso"
      $LD -r -o "$syso" "$members"/*.o
    fi

    # Set up C-KZG and blst environment variables for Go bindings
    export CGO_CFLAGS="-I${ckzg}/include -I${ckzg}/src -I${blst}/include"
    export CGO_LDFLAGS="-L${ckzg}/lib -lckzg"
  '';

  subPackages = [
    "cmd/beacon-chain"
    "cmd/client-stats"
    "cmd/prysmctl"
    "cmd/validator"
  ];

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/OffchainLabs/prysm/v7/runtime/version.gitTag=v${version}"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    category = "Consensus Clients";
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Go implementation of Ethereum proof of stake";
    homepage = "https://github.com/prysmaticlabs/prysm";
    changelog = "https://github.com/prysmaticlabs/prysm/releases";
    license = lib.licenses.gpl3Only;
    mainProgram = "beacon-chain";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
}
