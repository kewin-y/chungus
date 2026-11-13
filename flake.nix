{
  description = "C/C++ development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "aarch64-linux"
      "x86_64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
  in {
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);

    devShells = forAllSystems (
      system: let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          config.cudaSupport = true;
        };
      in {
        default = pkgs.mkShell.override {stdenv = pkgs.cudaPackages.backendStdenv;} {
          packages = with pkgs;
            [
              clang-tools
              cmake
              pkg-config
              cudaPackages.cuda_nvcc
              cudaPackages.cuda_cudart
              cudaPackages.cccl
            ]
            ++ lib.optionals stdenv.hostPlatform.isLinux [valgrind-light];
        };
      }
    );
  };
}
