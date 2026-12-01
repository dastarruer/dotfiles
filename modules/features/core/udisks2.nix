{...}: {
  flake.nixosModules.core = {...}: {
    services.udisks2.enable = true;
    programs.gnome-disks.enable = true;
  };
}
