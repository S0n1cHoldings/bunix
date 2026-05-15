{
  description = "s0n1c's pinned Bun package for Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
    ...
  }: let
    version = "1.3.14";

    sources = {
      x86_64-linux = {
        asset = "bun-linux-x64.zip";
        hash = "sha256-lR7iruhV8IWVruxiJSJqKY0/6oOj3NZGXAnLzN9+hI8=";
      };
      aarch64-linux = {
        asset = "bun-linux-aarch64.zip";
        hash = "sha256-on/7Y6gxA3WDbg1vZorhf6jY0YuIw3yCHGUzGXOhmjs=";
      };
      x86_64-darwin = {
        asset = "bun-darwin-x64.zip";
        hash = "sha256-QYPfM3RiPlurMVxUfPoJdFM81FfYa3O2OfeoeXTNZjM=";
      };
      aarch64-darwin = {
        asset = "bun-darwin-aarch64.zip";
        hash = "sha256-2LliIYKK1vl6x6wKt+lYcjQa92MAHogD6CZ2UsJlJiA=";
      };
    };

    systems = builtins.attrNames sources;

    forAllSystems = f:
      nixpkgs.lib.genAttrs systems (
        system:
          f (import nixpkgs {inherit system;})
      );
  in {
    packages = forAllSystems (pkgs: rec {
      default = bun;

      bun = let
        source = sources.${pkgs.stdenv.hostPlatform.system};
      in
        pkgs.stdenv.mkDerivation rec {
          pname = "bun";
          inherit version;

          sourceRoot = pkgs.lib.removeSuffix ".zip" source.asset;

          src = pkgs.fetchurl {
            url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/${source.asset}";
            inherit (source) hash;
          };

          nativeBuildInputs =
            [pkgs.unzip]
            ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
              pkgs.autoPatchelfHook
            ];

          buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux (with pkgs; [
            stdenv.cc.cc.lib
            zlib
          ]);

          installPhase = ''
            runHook preInstall

            install -Dm755 bun $out/bin/bun

            runHook postInstall
          '';

          meta = {
            description = "Fast JavaScript runtime, package manager, bundler, and test runner";
            homepage = "https://bun.sh";
            changelog = "https://github.com/oven-sh/bun/releases/tag/bun-v${version}";
            license = pkgs.lib.licenses.mit;
            mainProgram = "bun";
            platforms = systems;
          };
        };
    });

    devShells = forAllSystems (pkgs: {
      default = pkgs.mkShell {
        packages = [
          self.packages.${pkgs.stdenv.hostPlatform.system}.bun
        ];
      };
    });
  };
}
