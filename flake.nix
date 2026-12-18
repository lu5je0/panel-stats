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
          panel-stats = pkgs.callPackage ./prebuilt.nix { };
        in
        {
          inherit panel-stats;
          default = panel-stats;
          source = pkgs.callPackage ./default.nix { };
        }
      );
      devShells = eachSystem (system: {
        default = import ./shell.nix { pkgs = nixpkgs.legacyPackages.${system}; };
      });
    };
}
