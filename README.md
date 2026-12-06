# nvim

Personal Neovim config packaged with [nixCats](https://github.com/BirdeeHub/nixCats-nvim).

## Use as a flake input

```nix
inputs = {
  nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  nixCats.url = "github:BirdeeHub/nixCats-nvim";

  nvim = {
    url = "github:myusername/nvim";
    inputs.nixCats.follows = "nixCats";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Then either:

```nix
# as a package
environment.systemPackages = [ inputs.nvim.packages.${pkgs.system}.default ];

# or as a module (NixOS / home-manager)
imports = [ inputs.nvim.nixosModules.default ];   # or homeModules.default
nixCats.enable = true;

# or as an overlay: pkgs.nvim
nixpkgs.overlays = [ inputs.nvim.overlays.default ];
```

## Try it

```sh
nix run github:myusername/nvim
```

Aliases `vim` and `nixvim` are installed alongside `nvim`.
