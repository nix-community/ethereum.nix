{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:
buildGoModule rec {
  pname = "heimdall-v2";
  version = "0.14.2";

  src = fetchFromGitHub {
    owner = "0xPolygon";
    repo = "heimdall-v2";
    rev = "v${version}";
    hash = "sha256-Qe1PeF3cpxMaXLX4k/0o8RkmIDUbseCtHzOD6akofpc=";
  };

  vendorHash = "sha256-clrpPSfG5GIIRGO0BkhsL+y+pwQmZSkj5JIBOZhb36s=";

  subPackages = [ "cmd/heimdalld" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/0xPolygon/heimdall-v2/version.Name=heimdall"
    "-X github.com/0xPolygon/heimdall-v2/version.ServerName=heimdalld"
    "-X github.com/0xPolygon/heimdall-v2/version.Version=${version}"
  ];

  doCheck = false;

  passthru = {
    category = "Polygon";
    updateScript = nix-update-script { };
  };

  meta = with lib; {
    description = "Official consensus client of the Polygon blockchain";
    homepage = "https://github.com/0xPolygon/heimdall-v2";
    changelog = "https://github.com/0xPolygon/heimdall-v2/releases";
    license = licenses.gpl3Only;
    mainProgram = "heimdalld";
    platforms = platforms.unix;
    sourceProvenance = with sourceTypes; [ fromSource ];
  };
}
