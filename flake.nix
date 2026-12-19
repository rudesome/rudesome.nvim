{
  description = "rudesome neovim configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # upstream's `latest` branch tracks the newest release tag; Renovate lockFileMaintenance bumps it
    compile-mode = {
      url = "github:ej-shafran/compile-mode.nvim/latest";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    ...
  }: let
    forAllSystems = nixpkgs.lib.genAttrs ["aarch64-darwin" "x86_64-linux"];
  in {
    lib = import ./lib {inputs = self.inputs;};

    packages = forAllSystems (system: {
      default = self.lib.mkVimPlugin {inherit system;};
      neovim = self.lib.mkNeovim {inherit system;};
    });

    # build all packages during `nix flake check` so CI actually runs the
    # plugin's require check (doCheck / nvimSkipModules), not just eval
    checks = forAllSystems (system: self.packages.${system});

    apps = forAllSystems (system: {
      nvim = {
        program = "${self.packages.${system}.neovim}/bin/nvim";
        type = "app";
        meta.description = "rudesome neovim configuration";
      };
    });

    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
