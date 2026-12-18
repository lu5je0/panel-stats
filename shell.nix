{
  pkgs ? import <nixpkgs> { },
}:
let
  inherit (pkgs) lib stdenv;
  linuxLibs = with pkgs; [
    fontconfig
    freetype
    libxkbcommon
    libxcb
    vulkan-loader
    wayland
  ];
in
pkgs.mkShell {
  nativeBuildInputs = [
    pkgs.cargo
    pkgs.rustc
    pkgs.pkg-config
    pkgs.rustfmt
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    pkgs.esbuild
    pkgs.nodejs
    pkgs.typescript
    pkgs.iw
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ pkgs.rustPlatform.bindgenHook ];
  CARGO_PROFILE_DEV_INCREMENTAL = "true";
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux linuxLibs;
  LD_LIBRARY_PATH = lib.optionalString stdenv.hostPlatform.isLinux (lib.makeLibraryPath linuxLibs);
}
