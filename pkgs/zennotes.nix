{
  lib,
  appimageTools,
  fetchurl,
}: let
  version = "2.84.0";
  pname = "ZenNotes";
  name = "${pname}-${version}";
  src = fetchurl {
    url = "https://github.com/ZenNotes/zennotes/releases/download/v${version}/ZenNotes-${version}-linux-x86_64.AppImage";
    hash = "sha256:f297377cabd98aca704f57ee1a5cc14b22b80bfb3798ac8a1ece0bb57260e49c";
  };

  appimageContents = appimageTools.extract {inherit pname version src;};
in
  appimageTools.wrapType2 rec {
    inherit name pname version src;

    extraInstallCommands = ''

      install -m 444 -D ${appimageContents}/${pname}.desktop $out/share/applications/${pname}.desktop

      install -m 444 -D ${appimageContents}/${pname}.png $out/share/icons/hicolor/512x512/apps/${pname}.png
      substituteInPlace $out/share/applications/${pname}.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=${pname}'
    '';

    meta = {
      description = "Keyboard-first local Markdown notes with Vim motions, diagrams, and MCP integration";
      homepage = "https://github.com/ZenNotes/zennotes";
      downloadPage = "https://github.com/ZenNotes/zennotes/releases";
      license = lib.licenses.mit;
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
      # maintainers = with lib.maintainers; [];
      platforms = ["x86_64-linux"];
    };
  }
