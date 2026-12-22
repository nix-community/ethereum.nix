{
  aws-lc,
  fetchFromGitHub,
  lib,
  pkgs,
  stdenv,
  libffi,
  libgit2,
  libxml2,
  llvmPackages_23,
  m4,
  ncurses,
  nix-update-script,
  openssl,
  perl,
  pkg-config,
  rustPlatform,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  zlib,
  zstd,
}:
let
  toolchain = pkgs.rust-bin.stable."1.100.1".default;
  customRustPlatform = pkgs.makeRustPlatform {
    cargo = toolchain;
    rustc = toolchain;
  };
in
customRustPlatform.buildRustPackage rec {
  pname = "reth";
  version = "2.12.1";

  src = fetchFromGitHub {
    owner = "paradigmxyz";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-93Z1KT/iCcuBSaVddAVZuhz/w50Ger8M+fEvxfsQO8U=";
    leaveDotGit = true;
    postFetch = ''
      git -C "$out" rev-parse HEAD > "$out/COMMIT"
      rm -rf "$out/.git"
    '';
  };
  preBuild = ''
    # nixpkgs' cargoSetupHook points JEMALLOC_OVERRIDE at a system jemalloc.
    # tikv-jemalloc-sys expects its own static, unprefixed jemalloc 5.3 build;
    # linking the shared nixpkgs one crashes at runtime (SIGSEGV in
    # libjemalloc.so), so let it build the vendored copy as before.
    unset JEMALLOC_OVERRIDE
    export VERGEN_GIT_SHA=$(cat COMMIT)
    # .git is stripped in postFetch, so vergen-git2 can't derive these; supply
    # them as overrides for a clean tagged-release build (reth-node-core's
    # build script reads all three).
    export VERGEN_GIT_DIRTY=false
    export VERGEN_GIT_DESCRIBE=v${version}
  '';

  preCheck = ''
    # add a dummy certificate so reqwest::Client can init
    # taken from nixpkgs/pkgs/development/tools/build-managers/gradle/update-deps.nix
    pushd "$(mktemp -d)" >/dev/null
    ${openssl}/bin/openssl genrsa -out ca.key 2048
    ${openssl}/bin/openssl req -x509 -new -nodes -key ca.key -sha256 -days 1 -out ca.cer -subj "/C=AL/ST=a/L=a/O=a/OU=a/CN=example.org"
    export SSL_CERT_FILE=$(pwd)/ca.cer
    popd >/dev/null
  '';

  # reth's default features enable "jit" (the evm2 EVM JIT), which builds
  # against LLVM via llvm-sys. llvm-sys 231.x targets LLVM 23.
  env.LLVM_SYS_231_PREFIX = "${lib.getDev llvmPackages_23.llvm}";

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
    outputHashes = {
      "bedrock-assertions-0.1.0" = "sha256-mYq11aX8QUOrWBfypD+xZGeWg1a9vGjRiUokjCMovWQ=";
      "shuttle-0.9.10" = "sha256-up4833E2QVPTgQ2MMUP2KwSaRAVWZ8m4RxEqVGB470o=";
    };
  };

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    pkg-config
    perl # required for building sha3-asm
    m4 # required for building gmp-mpfr-sys (bundled GMP, pulled in via the gmp feature)
    llvmPackages_23.llvm.dev # llvm-sys needs llvm-config (LLVM 23) on PATH
  ];

  # libffi, libxml2, ncurses, zlib: needed to link llvm-sys against LLVM (evm2 jit feature).
  buildInputs = [
    aws-lc
    libffi
    libgit2
    libxml2
    ncurses
    zlib
    zstd
  ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook # reth attempts to write to ~/.cache/reth in some tests
  ];
  # Some tests fail due to I/O that is unfriendly with nix sandbox.
  checkFlags = [
    "--skip=builder::tests::block_number_node_config_test"
    "--skip=builder::tests::launch_multiple_nodes"
    "--skip=builder::tests::rpc_handles_none_without_http"
    "--skip=cli::tests::override_trusted_setup_file"
    "--skip=cli::tests::parse_env_filter_directives"
    # Tests added in 1.11.0 that fail in sandbox
    "--skip=config_default_valid_toml"
    "--skip=dev_node_eth_syncing"
    "--skip=dev_node_send_tx_and_mine"
    "--skip=dump_genesis_mainnet_valid_json"
    "--skip=dump_genesis_sepolia_valid_json"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Tests added in 2.6.0 that fail on Darwin with PermissionDenied/Operation not permitted
    "--skip=download"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    category = "Execution Clients";
    updateScript = nix-update-script { };
  };

  meta = with lib; {
    description = "Modular, contributor-friendly and blazing-fast implementation of the Ethereum protocol, in Rust";
    homepage = "https://github.com/paradigmxyz/reth";
    changelog = "https://github.com/paradigmxyz/reth/releases";
    license = with licenses; [
      mit
      asl20
    ];
    mainProgram = "reth";
    platforms = platforms.unix;
    sourceProvenance = with sourceTypes; [ fromSource ];
  };
}
