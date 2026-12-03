{...}: {
  flake.nixosModules.desktop_todoist = {
    config,
    pkgs,
    lib,
    ...
  }: {
    home-manager.users.dastarruer = let
      hyprland = config.custom.wm.wm == "hyprland";
      mainProgram = pkgs.todoist-electron.meta.mainProgram or "todoist";
      # Manually set todoist timezone with TZ variable, otherwise todoist is unable to display the proper time
      todoist-tz = pkgs.symlinkJoin {
        name = "todoist-electron-tz";
        paths = [pkgs.todoist-electron];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          rm $out/bin/${mainProgram}
          makeWrapper ${lib.getExe pkgs.todoist-electron} $out/bin/${mainProgram} \
            --set TZ ${config.time.timeZone}
        '';
      };
    in {
      home.packages = [
        todoist-tz
      ];

      wayland.windowManager.hyprland.settings.window_rule = lib.mkIf hyprland [
        {
          match.class = "Todoist";
          workspace = "6 silent";
        }
      ];
    };
  };
}
