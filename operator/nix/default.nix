{
  inputs,
  system,
  pkgs,
  cargoToml,
  cargoLock,
  overlays,
}: let
  build = inputs.rustnix.lib.rust.buildTargetOutputs {
    inherit
      cargoToml
      cargoLock
      overlays
      system
      ;
    nixpkgs = inputs.nixpkgs;
    src = ../.;
    pname = "operator";
    finalArgs = {doCheck = false;};
    checks = {
      nextest = {nativeCheckInputs = [pkgs.nushell];};
      clippy = {cargoClippyExtraArgs = "--all-targets -- -D warnings";};
      fmt = {};
    };
  };

  toolchain = inputs.rustnix.lib.rust.mkToolchain {
    inherit system;
    extras = ["rustfmt" "clippy" "rust-analyzer" "llvm-tools-preview"];
  };
in {
  inherit (build) packages checks;
  inherit toolchain;
}
