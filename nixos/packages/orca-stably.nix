{
  lib,
  fetchurl,
  appimageTools,
}: let
  pname = "orca-stably";
  version = "1.4.301";

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
    hash = "sha256-c1S/bB4yYZOJls78qynT+O5NEcolBQd3YqNReUuf2TA=";
  };

  appimageContents = appimageTools.extractType2 {
    inherit pname version src;
  };
in
  appimageTools.wrapType2 {
    inherit pname version src;

    # Keep upstream's bundled Electron, Node and native helpers in an FHS
    # environment. No global AppImage/binfmt configuration is needed.
    extraPkgs = pkgs:
      with pkgs; [
        git
        openssh
        ripgrep
        util-linux # AppRun probes user-namespace support with unshare.
      ];

    extraInstallCommands = ''
      mv $out/bin/${pname} $out/bin/orca-ide
      ln -s orca-ide $out/bin/orca

      install -Dm644 ${appimageContents}/orca-ide.desktop \
        $out/share/applications/orca-ide.desktop
      substituteInPlace $out/share/applications/orca-ide.desktop \
        --replace-fail "Exec=AppRun" "Exec=orca-ide"
      mkdir -p $out/share/icons
      cp -r ${appimageContents}/usr/share/icons/hicolor $out/share/icons/
    '';

    meta = {
      description = "IDE for parallel coding agents (StablyAI Orca)";
      homepage = "https://github.com/stablyai/orca";
      changelog = "https://github.com/stablyai/orca/releases/tag/v${version}";
      license = lib.licenses.mit;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      platforms = ["x86_64-linux"];
      mainProgram = "orca-ide";
    };
  }
