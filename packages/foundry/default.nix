{ pkgs, perSystem }:
pkgs.callPackage ./package.nix {
  inherit (perSystem.self) svm-lists;
  # foundry >= 1.10.1 requires rustc 1.100; drop once it is nixpkgs' default.
  inherit (pkgs.rustPackages_1_100) rustPlatform;
}
