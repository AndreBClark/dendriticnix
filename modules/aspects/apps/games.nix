{
  den.aspect.games = {
    homeManager = { pkgs, ... }: {
      home.packages = builtins.attrValues {
        inherit (pkgs) beyond-all-reason;
      };
    };
  };
}
