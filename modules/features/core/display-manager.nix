{...}: {
  flake.nixosModules.core = {
    config,
    lib,
    ...
  }: let
    monitors = config.custom.hardware.monitors;

    # Build "NAME:value; NAME:value" strings for the greeter's per-output keys.
    perOutput = f: lib.concatStringsSep "; " (map (m: "${m.name}:${f m}") monitors);

    # Only monitors with an explicit resolution get a refresh-rate entry.
    ratedMonitors = lib.filter (m: m.resolution != null) monitors;
  in {
    services.displayManager = {
      enable = true;
      defaultSession = "hyprland";

      noctalia-greeter = {
        enable = true;
        passwordlessSyncUsers = ["dastarruer"];
        settings = {
          cursor = {
            theme = config.stylix.cursor.name;
            size = config.stylix.cursor.size;
            path = config.stylix.cursor.package;
          };

          output =
            lib.optionalAttrs (monitors != []) {
              layout = perOutput (m: "${toString m.position.x},${toString m.position.y}");
              scales = perOutput (m: toString m.scale);
              transforms = perOutput (m: m.transform);
            }
            // lib.optionalAttrs (ratedMonitors != []) {
              refresh_rate = lib.concatStringsSep "; " (
                map (m: "${m.name}:${toString m.resolution.rate}") ratedMonitors
              );
            };
        };
      };
    };
  };
}
