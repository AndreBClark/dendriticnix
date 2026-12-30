{ den, lib, ... }:
let
  inherit (den.aspects.hardware.audio.lib)
    mkAlsaVisibility
    # mkAlsaDefaults
    mkEasyEffectsAutoload
    ;
in
{
  den.aspects.hardware.hosts.dragonfly.audio = {
    nixos =
      { pkgs, ... }:
      lib.mkMerge [
        {
          environment.systemPackages = [
            pkgs.alsa-utils
            pkgs.alsa-tools
          ];
        }
        (mkAlsaVisibility "dragonfly" [
          {
            matches = [ { "node.name" = "alsa_output.pci-0000_00_1f.3.analog-stereo"; } ];
            actions.update-props."node.description" = "Headphones";
          }
          {
            matches = [ { "node.name" = "alsa_input.pci-0000_00_1f.3.analog-stereo"; } ];
            actions.update-props."node.description" = "Headset Mic";
          }
        ])
        # (mkAlsaDefaults "dragonfly" {
        #   sink = "alsa_output.pci-0000_00_1f.3.analog-stereo";
        #   source = "easyeffects_source";
        # })
      ];

    provides.to-users.homeManager =
      { pkgs, lib, ... }:
      lib.mkMerge [
        (mkEasyEffectsAutoload {
          device = "alsa_input.pci-0000_00_1f.3.analog-stereo";
          description = "Headset Mic"; # must match the node.description the WirePlumber rule sets
          preset = "NPR";
        })
        {
          systemd.user.services = {
            easyeffects = {
              Unit.After = [ "pipewire.service" ];
              Service.Restart = "on-failure";
              Install.WantedBy = [ "graphical-session.target" ];
            };
            audio-port-defaults = {
              Unit = {
                Description = "Select headset mic port";
                After = [ "wireplumber.service" ];
                PartOf = [ "graphical-session.target" ];
              };
              Service = {
                Type = "oneshot";
                ExecStart = toString (
                  pkgs.writeShellScript "audio-port-defaults" ''
                    sleep 2
                    # find the device ID for the analog input, set its port
                    dev=$(wpctl status | grep -m1 'Headset Mic' | grep -oP '\d+(?=\.)')
                    pactl set-source-port alsa_input.pci-0000_00_1f.3.analog-stereo analog-input-headset-mic
                  ''
                );
              };
              Install.WantedBy = [ "graphical-session.target" ];
            };
          };
          dconf.settings."com/github/wwmm/easyeffects" = {
            process-all-inputs = true;
          };
        }
      ];
  };
}
