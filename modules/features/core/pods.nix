{inputs, ...}: {
  flake.nixosModules.core = {...}: {
    hardware.bluetooth.settings.General.DeviceID = "bluetooth:004C:0000:0000";
    hardware.bluetooth.settings.General.Experimental = true;

    home-manager.users.dastarruer = {
      imports = [inputs.pods.homeManagerModules.default];
      services.pods.enable = true;
    };
  };
}
