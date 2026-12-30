{ lib, ... }:
let
  mkHdaPinRetask =
    {
      pkgs,
      description,
      pins,
      extraCommands ? "",
    }:
    {
      systemd.services.hda-pin-retask = {
        inherit description;
        wantedBy = [ "sound.target" ];
        before = [ "sound.target" ];
        path = [
          pkgs.alsa-tools
          pkgs.alsa-utils
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = toString (
            pkgs.writeShellScript "hda-retask" ''
              cd /sys/class/sound/hwC0D0
              ${lib.concatMapStringsSep "\n" (p: "echo '${p.pin} ${p.value}' > user_pin_configs") pins}
              ${extraCommands}
              for i in 1 2 3 4 5; do
                echo 1 > reconfig 2>/dev/null && exit 0
                sleep 1
              done
              echo "reconfig busy — already applied at boot, skipping" >&2
              exit 0
            ''
          );
        };
      };
    };

  mkAlsaVisibility = hostName: rules: {
    services.pipewire.wireplumber.extraConfig."52-${hostName}-visibility"."monitor.alsa.rules" = rules;
  };

  mkEasyEffectsAutoload =
    {
      device,
      description,
      preset ? "NPR",
    }:
    {
      xdg.dataFile."easyeffects/autoload/input/${device}:${description}.json".text = builtins.toJSON {
        inherit device;
        device-description = description;
        device-profile = description;
        preset-name = preset;
      };
    };
in
{
  den.aspects.hardware.audio = {
    # expose builders so host aspects can call them
    lib = { inherit mkHdaPinRetask mkAlsaVisibility mkEasyEffectsAutoload; };

    nixos = { pkgs, ... }: {
      environment.systemPackages =
        builtins.attrValues {
          inherit (pkgs)
            rnnoise-plugin
            easyeffects
            alsa-tools
            alsa-utils
            pwvucontrol
            ;
        }
        ++ [ pkgs.pipewire.jack ];
      security.rtkit.enable = true;
      hardware.alsa.enablePersistence = true;
      services = {
        pulseaudio.enable = false;
        pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
        };
      };
    };

    provides.to-users.homeManager = {
      xdg.dataFile = {
        "easyeffects/input/NPR.json".source = ./Masc_NPR_VOICE.json;
        # "easyeffects/input/Military.json".source = ./Military_Comm.json;
      };
      services.easyeffects.enable = true;
    };
  };
}
