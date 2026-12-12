{...}: {
  flake.nixosModules.core = {...}: {
    security.polkit.enable = true;
    services.gnome.gnome-keyring.enable = true;
    security.pam.services.login.enableGnomeKeyring = true;
    security.pam.services.sddm.enableGnomeKeyring = true;

    home-manager.users.dastarruer = {
      services.polkit-gnome.enable = true;
    };
  };
}
