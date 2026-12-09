{ den, ... }:
{
  den.aspects.hardware.keychron = {
    includes = [
      (den.batteries.unfree [ "via" ])
    ];
    nixos =
      { pkgs, ... }:
      {
        services = {
          udev = {
            packages = builtins.attrValues { inherit (pkgs) via; };
            extraRules =
              let
                idProduct = "1210";
              in
              ''
                # Configure USB (Example)
                SUBSYSTEM=="usb",  ATTRS{idVendor}=="3434", ATTRS{idProduct}=="${idProduct}", MODE="0660", GROUP="users", TAG+="uaccess"

                # Configure 2.4GHz (Example)
                SUBSYSTEM=="usb",  ATTRS{idVendor}=="3434", ATTRS{idProduct}=="${idProduct}", MODE="0660", GROUP="users", TAG+="uaccess"
              '';
          };
        };
        hardware.keyboard.qmk = {
          enable = true;
          keychronSupport = true;
        };

        environment.systemPackages = builtins.attrValues {
          inherit (pkgs)
            qmk
            via
            ;
        };
      };
  };
}
