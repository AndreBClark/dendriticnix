{
  den,
  lib,
  inputs,
  ...
}:
{
  flake-file.inputs.nixvim.url = "github:nix-community/nixvim";

  den.aspects.nvim =
    let
      mkColorscheme =
        {
          user,
          pkgs,
          lib,
        }:
        let
          colorscheme = den.lib.theme.palette { inherit pkgs lib user; };
        in
        {
          base16 = {
            enable = true;
            inherit colorscheme;
          };
        };

      nixvimConfig = {
        viAlias = true;
        vimAlias = true;
        dependencies.ripgrep.enable = true;
        imports = [ (inputs.import-tree ./_config) ];
        performance.byteCompileLua = {
          enable = true;
          nvimRuntime = true;
          luaLib = true;
          plugins = false;
          excludedPlugins = [
            "nvim-treesitter"
            "snacks.nvim"
          ];
        };
      };
    in
    {
      homeManager =
        {
          user,
          pkgs,
          ...
        }:
        {
          imports = [ inputs.nixvim.homeModules.nixvim ];

          programs.nixvim = nixvimConfig // {
            enable = true;
            defaultEditor = true;
            colorschemes = mkColorscheme { inherit user pkgs lib; };
            nixpkgs.config = {
              allowUnfree = true;
              permittedInsecurePackages = [ "pnpm-11.27.0" ];
            };
          };

          stylix.targets.nixvim = {
            plugin = "base16-nvim";
            transparentBackground = {
              main = true;

              signColumn = false;
              numberLine = false;
            };
          };

          home.shellAliases = {
            v = "nvim";
          };

        };
      packages =
        { pkgs, ... }:
        let
          system = pkgs.stdenv.hostPlatform.system;
          pkgsUnfree = import pkgs.path {
            inherit system;
            config = {
              allowUnfree = true;
              permittedInsecurePackages = [ "pnpm-11.27.0" ];
            };

          };
          user = den.hosts.${system}.seadragon.users.andrec;
        in
        {
          nixvim =
            (inputs.nixvim.lib.evalNixvim {
              modules = [
                (
                  nixvimConfig
                  // {
                    enablePrintInit = false;
                    enableMan = false;
                    performance =
                      let
                        excludedPlugins = [
                          "nvim-treesitter"
                          "snacks.nvim"
                        ];
                      in
                      {
                        combinePlugins = {
                          enable = true;
                          standalonePlugins = excludedPlugins;
                        };
                      };
                    colorschemes = mkColorscheme {
                      inherit user lib;
                      pkgs = pkgsUnfree;
                    };
                  }
                )
                { nixpkgs.pkgs = pkgsUnfree; }
              ];
            }).config.build.package.overrideAttrs
              (_: {
                pname = "nixvim";
              });
        };
    };
}
