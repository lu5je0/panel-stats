{
  lib,
  rustPlatform,
  runCommand,
  writeText,
  pkg-config,
  stdenv,
  makeWrapper,
  fontconfig,
  freetype,
  libxkbcommon,
  libxcb,
  vulkan-loader,
  wayland,
  iw,
}:
let
  linux = stdenv.hostPlatform.isLinux;
  libraries = [
    fontconfig
    freetype
    libxkbcommon
    libxcb
    vulkan-loader
    wayland
  ];
  inherit (lib.importTOML ./Cargo.toml) package;
  # Keep the release number out of the dependency build. Only rewrite the
  # local package's entry, never another crate with the same version.
  normalize =
    builtins.replaceStrings
      [ "name = \"${package.name}\"\nversion = \"${package.version}\"" ]
      [ "name = \"${package.name}\"\nversion = \"0.0.0\"" ];
  manifest = writeText "Cargo.toml" (normalize (builtins.readFile ./Cargo.toml));
  crates = rustPlatform.importCargoLock {
    lockFileContents = normalize (builtins.readFile ./Cargo.lock);
  };
  appCrates = rustPlatform.importCargoLock { lockFile = ./Cargo.lock; };
  # bindgen watches the compiler flags, including the per-derivation seed.
  setup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    export BINDGEN_EXTRA_CLANG_ARGS="$(printf '%s' "$BINDGEN_EXTRA_CLANG_ARGS" | sed -E 's/-frandom-seed=[^ ]+/-frandom-seed=panel-stats/g')"
  '';
  common = {
    cargoBuildFlags = [ "--locked" ];
    nativeBuildInputs = [
      pkg-config
      makeWrapper
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ rustPlatform.bindgenHook ];
    buildInputs = lib.optionals linux libraries;
  };

  # Only the manifest and build environment affect third-party crates. Keep
  # the application's source, icons and Objective-C bridge out of this input.
  dependencies = rustPlatform.buildRustPackage (
    common
    // {
      name = "panel-stats-dependencies";
      cargoDeps = crates;
      src = runCommand "panel-stats-dependency-source" { } ''
        mkdir -p "$out/src"
        cp ${manifest} "$out/Cargo.toml"
        cp ${crates}/Cargo.lock "$out/Cargo.lock"
        echo 'fn main() {}' > "$out/src/main.rs"
      '';
      preBuild = setup;
      doCheck = false;
      installPhase = ''
        cargo clean --offline --release --target ${stdenv.hostPlatform.rust.rustcTarget} --package panel-stats-gpui
        test ! -e target/${stdenv.hostPlatform.rust.rustcTarget}/release/panel-stats-gpui
        mv target "$out"
      '';
      dontFixup = true;
    }
  );
in
rustPlatform.buildRustPackage (
  common
  // {
    pname = "panel-stats-gpui";
    inherit (package) version;
    cargoDeps = appCrates;
    passthru = { inherit crates dependencies; };
    disallowedReferences = [
      appCrates
      crates
      dependencies
    ];
    src = lib.fileset.toSource {
      root = ./.;
      fileset = lib.fileset.unions [
        (
          if linux then
            lib.fileset.difference ./src (
              lib.fileset.unions [
                ./src/mac
                ./src/macos.rs
              ]
            )
          else
            ./src
        )
        ./build.rs
        ./Cargo.toml
        ./Cargo.lock
        ./shared/icons
      ];
    };
    preBuild = setup + ''
      cp -a --reflink=auto "${dependencies}/." target
      # The vendor hook copies sources with fresh mtimes. Restore the cached
      # outputs with a single newer timestamp to keep Cargo fingerprints valid.
      touch target
      find target -exec touch -h -r target {} +
      chmod -R u+w target
    '';
    postFixup = lib.optionalString linux ''
      wrapProgram "$out/bin/panel-stats-gpui" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath libraries}" \
        --prefix PATH : "${lib.makeBinPath [ iw ]}"
    '';
    meta.platforms = lib.platforms.linux ++ lib.platforms.darwin;
  }
)
