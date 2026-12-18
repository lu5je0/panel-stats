{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  stdenv,
  fontconfig,
  freetype,
  libxkbcommon,
  libxcb,
  vulkan-loader,
  wayland,
  iw,
}:
let
  release = builtins.fromJSON (builtins.readFile ./release.json);
  system = stdenv.hostPlatform.system;
  linux = stdenv.hostPlatform.isLinux;
  uuid = "panel-stats@lu5je0";
  libraries = [
    fontconfig
    freetype
    libxkbcommon
    libxcb
    vulkan-loader
    wayland
    stdenv.cc.cc.lib
  ];
in
stdenvNoCC.mkDerivation {
  pname = if linux then "gnome-shell-extension-panel-stats" else "panel-stats";
  inherit (release) version;
  src = fetchurl {
    url = "https://github.com/lu5je0/panel-stats/releases/download/v${release.version}/panel-stats-${system}.tar.gz";
    hash = release.hashes.${system};
  };
  nativeBuildInputs = [ makeWrapper ] ++ lib.optional linux autoPatchelfHook;
  buildInputs = lib.optionals linux libraries;
  sourceRoot = if linux then "panel-stats" else ".";
  dontBuild = true;
  # The macOS bundle is already signed. Preserve its contents byte for byte.
  dontFixup = !linux;
  installPhase =
    if linux then
      ''
        install -Dm755 panel-stats-gpui "$out/bin/panel-stats-gpui"
        dest="$out/share/gnome-shell/extensions/${uuid}"
        mkdir -p "$dest"
        cp extension.js metadata.json stylesheet.css "$dest/"
        substituteInPlace "$dest/extension.js" \
          --replace-fail '@panel-stats-gpui@' "$out/bin/panel-stats-gpui"
      ''
    else
      ''
        mkdir -p "$out/Applications" "$out/bin"
        cp -R "Panel Stats.app" "$out/Applications/"
        makeWrapper "$out/Applications/Panel Stats.app/Contents/MacOS/panel-stats" "$out/bin/panel-stats"
      '';
  postFixup = lib.optionalString linux ''
    wrapProgram "$out/bin/panel-stats-gpui" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath libraries}" \
      --prefix PATH : "${lib.makeBinPath [ iw ]}"
  '';
  passthru = lib.optionalAttrs linux { extensionUuid = uuid; };
  meta.platforms = builtins.attrNames release.hashes;
}
