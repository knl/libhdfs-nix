{
  description = "Hadoop native libraries (libhdfs, libhadoop) for macOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs supportedSystems f;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.callPackage ./libhdfs.nix { };

          libhdfs-3_5_0 = pkgs.callPackage ./libhdfs.nix {
            hadoopVersion = "3.5.0";
          };

          libhdfs-3_4_3 = pkgs.callPackage ./libhdfs.nix {
            hadoopVersion = "3.4.3";
          };

          libhdfs-minimal = pkgs.callPackage ./libhdfs.nix {
            withOpenSSL = false;
            withZstd = false;
          };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.nixfmt # formatter (nix fmt)
              pkgs.statix # linter
              pkgs.deadnix # find unused nix code
              pkgs.nil # nix LSP
            ];
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);

      overlays.default = final: _prev: {
        libhdfs = final.callPackage ./libhdfs.nix { };
      };
    };
}
