{ den, lib, ... }:
let
  inherit (den.aspects.hardware.audio.lib) mkHdaPinRetask mkAlsaVisibility mkEasyEffectsAutoload;
in
{
  den.aspects.hardware.hosts.seadragon.audio = {
    nixos =
      { pkgs, ... }:
      lib.mkMerge [
        {
          environment.systemPackages = [
            pkgs.pulseaudio
          ];
        }
        (mkAlsaVisibility "seadragon" [
          {
            matches = [ { "node.name" = "alsa_output.pci-0000_00_1b.0.analog-stereo"; } ];
            actions.update-props."node.description" = "Speakers / Headphones";
          }
          {
            matches = [ { "node.name" = "alsa_input.pci-0000_00_1b.0.analog-stereo"; } ];
            actions.update-props."node.description" = "Microphone";
          }
          {
            matches = [ { "device.name" = "alsa_card.pci-0000_02_00.1"; } ];
            actions.update-props."device.disabled" = true;
          }
        ])
        # mkHdaPinRetask removed — see den.aspects.seadragon-pin-retask below
      ];

    provides.to-users.homeManager =
      { lib, ... }:
      lib.mkMerge [
        (mkEasyEffectsAutoload {
          device = "alsa_input.pci-0000_00_1b.0.analog-stereo";
          description = "Microphone"; # must match the node.description the WirePlumber rule sets
          preset = "NPR";
        })
        {
          xdg.configFile."niri/binds-audio.kdl".text = ''
            binds {
              Mod+F10 hotkey-overlay-title="Toggle Speakers / Headphones" { spawn-sh "audio-toggle-port"; }
            }
          '';
          wayland.windowManager.niri.settings._children = lib.mkAfter [
            {
              include = {
                _args = [ "binds-audio.kdl" ];
                _props.optional = true;
              };
            }
          ];
        }
      ];
  };

  # Opt-in: add `den.aspects.seadragon-pin-retask` to the seadragon
  # aspect's includes to re-enable.
  den.aspects.seadragon-pin-retask = {
    nixos =
      { pkgs, ... }:
      mkHdaPinRetask {
        inherit pkgs;
        description = "Retask ALC898 rear pin 0x15 as headphone output";
        pins = [
          {
            pin = "0x14";
            value = "0x01114010";
          }
          {
            pin = "0x15";
            value = "0x0221401f";
          }
          {
            pin = "0x16";
            value = "0x411111f0";
          }
          {
            pin = "0x17";
            value = "0x411111f0";
          }
          {
            pin = "0x1b";
            value = "0x411111f0";
          }
        ];
        extraCommands = "echo 'auto_mute = no' > hints";
      };
  };
}
