{ den, ... }:
{
  den.aspects.hardware.keyboard = {
    includes = [
      den.aspects.hardware.keychron
    ];
    homeManager = { user, ... }: {
      home = {
        inherit (user) keyboard;
      };
    };
    nixos =
      { user, ... }:
      {
        services.xserver.xkb = user.keyboard;
      };
  };
}
