{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    glove80-zmk = {
      # MoErgo firmware 26.09 with per-layer lights: moergo-sc/zmk pull request 36.
      # The official firmware is github:moergo-sc/zmk.
      url = "github:darknao/zmk/22d6941d055bf05f006c9d4d7088e9564d31ba3a";
      flake = false;
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = inputs.nixpkgs.lib.systems.flakeExposed;

      imports = [
        ./flake-pkgs.nix
        ./packages/flake-module.nix
      ];

      perSystem =
        {
          config,
          pkgs,
          ...
        }:
        {
          # `nix run`
          apps.default.program = config.packages.flash;

          # `nix build`
          packages.default = config.packages.firmware;

          formatter = pkgs.nixfmt-tree;
        };
    };
}
