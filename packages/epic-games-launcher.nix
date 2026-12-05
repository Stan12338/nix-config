{ lib, appimageTools, fetchurl }:

let
  pname = "epic-games-launcher";
  version = "0.129.0+gd00e274";

  src = fetchurl {
    url = "https://content-download-egs.distro.on.epicgames.com/Builds/EGLv2/${
      lib.replaceStrings [ "+" ] [ "%2B" ] version
    }/Linux/EpicGamesLauncher-x86_64.AppImage";

    hash = "sha256-GNbM//lMC7ZaT5/EJAAeZCNjii0IC41T+TkiknMdBYo=";
  };

  contents = appimageTools.extract {
    inherit pname version src;
  };

in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: [
    pkgs.python3
    pkgs.gnutls
  ];

  extraInstallCommands = ''
    install -Dm644 ${contents}/epic-games-launcher.desktop "$out/share/applications/epic-games-launcher.desktop"

    substituteInPlace "$out/share/applications/epic-games-launcher.desktop" \
      --replace-fail 'Exec=EpicGamesLauncher' 'Exec=epic-games-launcher'

    cp -r ${contents}/usr/share/icons "$out/share/"
  '';

  meta = {
    description = "Epic Games Launcher for Linux";
    homepage = "https://store.epicgames.com";
    license = lib.licenses.unfree;
    mainProgram = "epic-games-launcher";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
