{...}: {
  flake.nixosModules.desktop_whatsapp = {
    config,
    pkgs,
    lib,
    ...
  }: let
    hyprland = config.custom.wm.wm == "hyprland";
  in {
    systemd.user.services.zapfast = {
      description = "Auto-start zapfast in the background";
      wantedBy = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      after = ["graphical-session.target"];
      serviceConfig = {
        ExecStart = "${lib.getExe pkgs.zapfast} --start-hidden";
        Restart = "on-failure";
        RestartSec = 3;
      };
      unitConfig = {
        StartLimitIntervalSec = 60;
        StartLimitBurst = 5;
      };
    };
    
    home-manager.users.dastarruer = {
      home.packages = [pkgs.zapfast];

      wayland.windowManager.hyprland.settings.window_rule = lib.mkIf hyprland [
        {
          match.title = "ZapFast";
          workspace = "4 silent";
        }
      ];
    };
  };
}
