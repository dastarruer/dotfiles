{inputs, ...}: {
  flake.nixosModules.services_core = {...}: {
    hardware.bluetooth.settings.General.Experimental = true;

    home-manager.users.dastarruer = {
      imports = [inputs.pods.homeManagerModules.default];
      services.pods.enable = true;
    };
  };
}
