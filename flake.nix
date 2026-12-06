{
  description = "Personal Neovim config packaged with nixCats";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixCats.url = "github:BirdeeHub/nixCats-nvim";
  };

  outputs =
    { nixpkgs, nixCats, ... }:
    let
      inherit (nixCats) utils;
      inherit (nixpkgs) lib;

      defaultPackageName = "nvim";
      luaPath = ./nvim;
      extra_pkg_config = {
        # git-conflict.nvim is flagged unfree in nixpkgs; this only affects the pkgs nixCats builds
        allowUnfree = true;
      };
      dependencyOverlays = [ ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forEachSystem = lib.genAttrs systems;

      categoryDefinitions =
        { pkgs, ... }:
        {
          lspsAndRuntimeDeps = {
            general =
              with pkgs;
              [
                ripgrep
                fzf
                fd
                nil
                nixfmt
                deadnix
                statix
                lua-language-server
                stylua
                nodejs_24
                typescript
                vtsls
                tailwindcss-language-server
                vscode-langservers-extracted
                prettier
                yaml-language-server
                emmet-language-server
                prettierd
                vscode-js-debug
                bash-language-server
                shfmt
                marksman
                lazygit
                git
                cargo
                rustc
                clippy
                rustfmt
                rust-analyzer
                taplo
                cargo-watch
                cargo-edit
                cargo-nextest
                bacon
                clang-tools
                gcc
                cmake
                gnumake
                lldb
                cppcheck
                bear
                ninja
                pkg-config
                neocmakelsp
                gersemi
                imagemagick
                copilot-language-server
              ]
              ++ lib.optionals pkgs.stdenv.isLinux [
                gdb
                valgrind
                ueberzugpp
              ];
          };

          startupPlugins = {
            general = with pkgs.vimPlugins; [
              plenary-nvim
              nui-nvim
              nvim-web-devicons
              kanagawa-nvim
              mini-nvim
              alpha-nvim
              image-nvim
              render-markdown-nvim
              nvim-autopairs
              luasnip
              friendly-snippets
              nvim-ts-autotag
              better-escape-nvim
              flash-nvim
              gitsigns-nvim
              which-key-nvim
              trouble-nvim
              harpoon2
              noice-nvim
              todo-comments-nvim
              vim-illuminate
              nvim-lspconfig
              blink-cmp
              copilot-lua
              blink-copilot
              cord-nvim
              lualine-nvim
              indent-blankline-nvim
              fzf-lua
              vim-sleuth
              undotree
              dropbar-nvim
              git-conflict-nvim
              nvim-bqf
              nvim-treesitter.withAllGrammars
              nvim-treesitter-textobjects
              conform-nvim
              nvim-lint
              lazydev-nvim
              rustaceanvim
              crates-nvim
              nvim-dap
              nvim-dap-ui
              nvim-nio
              nvim-dap-virtual-text
              neotest
              neotest-vitest
              neotest-jest
              neotest-gtest
              overseer-nvim
              cmake-tools-nvim
              clangd_extensions-nvim
              SchemaStore-nvim
              nvim-ts-context-commentstring
              oil-nvim
              diffview-nvim
              neogit
              aerial-nvim
              nvim-treesitter-context
              toggleterm-nvim
              persistence-nvim
              tiny-inline-diagnostic-nvim
              grug-far-nvim
            ];
          };
        };

      packageDefinitions = {
        nvim =
          { ... }:
          {
            settings = {
              wrapRc = true;
              aliases = [
                "vim"
                "nixvim"
              ];
            };
            categories = {
              general = true;
            };
          };
      };

      builderArgs = system: {
        inherit
          nixpkgs
          system
          dependencyOverlays
          extra_pkg_config
          ;
      };
    in
    {
      packages = forEachSystem (
        system:
        let
          build = utils.baseBuilder luaPath (builderArgs system) categoryDefinitions packageDefinitions;
        in
        {
          default = build defaultPackageName;
          ${defaultPackageName} = build defaultPackageName;
        }
      );

      devShells = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            name = defaultPackageName;
            packages = [
              (utils.baseBuilder luaPath (builderArgs system) categoryDefinitions packageDefinitions
                defaultPackageName
              )
            ];
          };
        }
      );

      overlays = utils.makeOverlays luaPath {
        inherit nixpkgs dependencyOverlays extra_pkg_config;
      } categoryDefinitions packageDefinitions defaultPackageName;

      nixosModules.default = utils.mkNixosModules {
        inherit
          defaultPackageName
          luaPath
          categoryDefinitions
          packageDefinitions
          extra_pkg_config
          dependencyOverlays
          nixpkgs
          ;
      };

      homeModules.default = utils.mkHomeModules {
        inherit
          defaultPackageName
          luaPath
          categoryDefinitions
          packageDefinitions
          extra_pkg_config
          dependencyOverlays
          nixpkgs
          ;
      };
    };
}
