# rudesome.nvim

Neovim configuration (Lua + Nix flake).

## Usage

### Run directly

```sh
nix run git+https://git.rudesome.nl/rudesome/rudesome.nvim#neovim
```

### Add as flake input

```nix
inputs = {
  rudesome-nvim.url = "git+https://git.rudesome.nl/rudesome/rudesome.nvim";
};
```

### Home Manager

```nix
programs.neovim = inputs.rudesome-nvim.lib.mkHomeManager {
  system = pkgs.stdenv.hostPlatform.system;
};
```

### NixOS / nix-darwin systemPackages

```nix
environment.systemPackages = [
  inputs.rudesome-nvim.packages.${pkgs.stdenv.hostPlatform.system}.neovim
];
```

## Layout

- `init.lua` — entrypoint, calls `require 'rudesome'.init()`
- `lua/rudesome/` — modules (vim, theme, telescope, languages, …)
- `lib/default.nix` — `mkVimPlugin`, `mkNeovim`, `mkHomeManager`
- `flake.nix` — outputs
