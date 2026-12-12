{ den, ... }:
{
  den.aspects.apps.discord = {
    includes = [
      (den.batteries.unfree [
        "discord"
        "discord-unwrapped"
      ])
    ];
    homeManager = {
      programs = {
        concord.enable = true;
        discord = {
          enable = true;
          settings = {
            "DANGEROUS_ENABLE_DEVTOOLS_ONLY_ENABLE_IF_YOU_KNOW_WHAT_YOURE_DOING" = false;
            "SKIP_HOST_UPDATE" = true;
            "SKIP_MODULE_UPDATE" = true;
            "openH264Enabled" = true;
            "BACKGROUND_COLOR" = "#000000";
            "offloadAdmControls" = true;
            "chromiumSwitches" = { };
          };
        };
      };
    };
  };
}
