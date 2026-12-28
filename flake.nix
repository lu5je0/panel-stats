{
  description = "Panel Stats for GNOME and macOS";
  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    let
      eachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          panel = pkgs.callPackage ./rust.nix { };
          panel-stats = pkgs.callPackage ./default.nix { inherit panel; };
        in
        {
          inherit panel-stats;
          default = panel-stats;
          source = panel-stats;
          prebuilt = pkgs.callPackage ./prebuilt.nix { };
          panel-stats-crates = panel.crates;
          panel-stats-deps = panel.dependencies;
        }
      );
      devShells = eachSystem (system: {
        default = import ./shell.nix { pkgs = nixpkgs.legacyPackages.${system}; };
      });
    };
}
