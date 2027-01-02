{
  fetchFromGitHub,
  flake,
  lib,
  nix-update-script,
  perl,
  pkg-config,
  rustPlatform,
  versionCheckHook,
  zstd,
}:
rustPlatform.buildRustPackage rec {
  pname = "xone";
  version = "0.2.12";

  src = fetchFromGitHub {
    owner = "xOneSH";
    repo = "xone-rs";
    tag = "v${version}";
    hash = "sha256-wFD9oKP1e5HpKWA05Mh3uSIqEQUkMnkvUvpwdpwKXHA=";
  };

  cargoHash = "sha256-NolUd+ret7DITK/eUsEp0WfYWwDadpM3PHvYcxxDrYM=";

  nativeBuildInputs = [
    perl # asm-keccak
    pkg-config
    rustPlatform.bindgenHook # libmdbx
  ];

  # nixpkgs' cargoSetupHook forces zstd-sys onto the system library.
  buildInputs = [ zstd ];

  # Build only the node binary; the workspace also holds test and conformance harnesses.
  cargoBuildFlags = [
    "--package"
    "xone"
  ];

  preBuild = ''
    # nixpkgs' cargoSetupHook points JEMALLOC_OVERRIDE at a system jemalloc;
    # tikv-jemalloc-sys must build its vendored copy instead.
    unset JEMALLOC_OVERRIDE
  '';

  # The workspace test suite is not run in the build; versionCheckHook checks the binary.
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    category = "Execution Clients";
    updateScript = nix-update-script { };
  };

  meta = with lib; {
    description = "Rust execution client for the XDC Network";
    homepage = "https://xone.sh";
    changelog = "https://github.com/xOneSH/xone-rs/blob/v${version}/CHANGELOG.md";
    # lgpl3Plus: crates/xone-xdcx-precompiles is separately licensed (see NOTICE)
    license = with licenses; [
      agpl3Plus
      lgpl3Plus
    ];
    maintainers = with flake.lib.maintainers; [ AnilChinchawaleXDC ];
    mainProgram = "xone";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with sourceTypes; [ fromSource ];
  };
}
