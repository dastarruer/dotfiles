{...}: {
  flake.nixosModules.wm = {
    config,
    pkgs,
    lib,
    ...
  }: let
    screenshot = config.custom.wm.screenshot.kind;
    hyprland = config.custom.wm.wm == "hyprland";
  in
    lib.mkIf (screenshot == "waytator") {
      systemd.user.services.waytator = {
        description = "Auto-start waytator daemon";
        wantedBy = ["graphical-session.target"];
        partOf = ["graphical-session.target"];
        after = ["graphical-session.target"];
        serviceConfig = {
          ExecStart = "${lib.getExe pkgs.librepods} --gapplication-service";
          Restart = "on-failure";
          RestartSec = 3;
        };
        unitConfig = {
          StartLimitIntervalSec = 60;
          StartLimitBurst = 5;
        };
      };

      home-manager.users.dastarruer = lib.mkIf hyprland {
        wayland.windowManager.hyprland.settings = {
          window_rule = [
            {
              match.class = "dev.faetalize.waytator";
              float = true;
            }
          ];
          layer_rule = [
            {
              match.namespace = "waytator-capture";
              no_anim = true;
            }
          ];

          # Let waytator capture the screen
          permission = [
            {
              binary = lib.getExe pkgs.waytator;
              type = "screencopy";
              mode = "allow";
            }
          ];

          bind = [
            # Screenshot selected region
            {
              _args = [
                "SUPER + P"
                (lib.generators.mkLuaInline ''
                  hl.dsp.exec_cmd("${lib.getExe pkgs.waytator} --screenshot --notify")
                '')
              ];
            }
            {
              _args = [
                "SUPER + SHIFT + P"
                (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("${lib.getExe pkgs.waytator} --screenshot screen --notify")'')
              ];
            }
          ];
        };
      };
    };
}
