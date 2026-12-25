{
  den.aspects.games = {
    provides.to-users.homeManager = { pkgs, ... }: {
      home.packages = builtins.attrValues {
        inherit (pkgs) beyond-all-reason;
      };
    };
  };
}
