{...}: {
  flake.nixosModules.core = {...}: {
    home-manager.users.dastarruer = {
      qt.enable = true;
      stylix.targets.qt.platform = "gtk3";
    };
  };
}
