{
  inputs,
  system,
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
  };

  toolchain = inputs.rustnix.lib.rust.mkToolchain {
    inherit system;
    extras = ["rustfmt" "clippy" "rust-analyzer" "llvm-tools-preview"];
  };
in {
  packages = build.packages;
  inherit toolchain;
}
