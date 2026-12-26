{
  description = "Nushell Operator";

  inputs = {
    base-nixpkgs.url = "github:ck3mp3r/flakes?dir=base-nixpkgs";
    nixpkgs.follows = "base-nixpkgs/unstable";
    # Zola 0.22.x for the docs site. The nixpkgs above carries zola 0.23,
    # which moved to Tera 2 and cannot parse the adidoks theme pinned by
    # docs/themes/adidoks (Tera 1 macros).
    nixpkgs-zola.url = "github:NixOS/nixpkgs/b5553f65a977d833d9e25bcc15fd4f8569ab61da";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    rustnix = {
      url = "github:ck3mp3r/flakes?dir=rustnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];

      perSystem = {system, ...}: let
        overlays = [inputs.base-nixpkgs.overlays.default];
        pkgs = import inputs.nixpkgs {inherit system overlays;};

        # zola 0.22.x from the pinned nixpkgs-zola input; the nixpkgs above
        # carries 0.23, which the docs theme cannot parse. See flake.nix.
        zola = (import inputs.nixpkgs-zola {inherit system;}).zola;

        cargoToml = fromTOML (builtins.readFile ./operator/Cargo.toml);
        cargoLock = {lockFile = ./operator/Cargo.lock;};

        operatorPackages = import ./operator/nix {
          inherit
            inputs
            system
            pkgs
            cargoToml
            cargoLock
            overlays
            ;
        };

        # Import shell configurations
        devShellConfig = import ./nix/dev.nix {inherit pkgs inputs system zola;};
        ciShellConfig = import ./nix/ci.nix {inherit pkgs inputs system;};

        # Helper to create a shell from config
        mkShellFromConfig = config:
          pkgs.mkShellNoCC {
            packages =
              config.packages
              ++ [
                operatorPackages.toolchain
              ];

            shellHook = ''
              ${config.enterShell}
              ${config.shellHook or ""}
            '';
          }
          // {
            inherit (config) env;
          };
      in {
        packages = operatorPackages.packages;
        checks = operatorPackages.checks;

        devShells.default = mkShellFromConfig devShellConfig;
        devShells.ci = mkShellFromConfig ciShellConfig;

        # Zola-only shell for the docs site
        devShells.zola = import ./nix/zola.nix {inherit pkgs zola;};

        formatter = pkgs.alejandra;
      };
    };
}
