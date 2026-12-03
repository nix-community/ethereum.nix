{ pkgs }:
pkgs.callPackage ./package.nix {
  # solar >= 0.3.1 requires rustc 1.100; drop once it is nixpkgs' default.
  inherit (pkgs.rustPackages_1_100) rustPlatform;
}
