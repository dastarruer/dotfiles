{inputs, ...}: {
  flake.nixosModules.wm = {
    config,
    lib,
    ...
  }: let
    wayland = config.custom.wm.wayland;
    hyprland = config.custom.wm.wm == "hyprland";
    bar = config.custom.wm.bar.bar;

    colors = config.lib.stylix.colors;
    fonts = config.stylix.fonts;
  in
    lib.mkIf (bar == "noctalia") {
      assertions = [
        {
          assertion = wayland;
          message = "noctalia is only compatible with Wayland compositors.";
        }
      ];

      nix.settings = {
        extra-substituters = ["https://noctalia.cachix.org"];
        extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
      };

      home-manager.users.dastarruer = {
        imports = [
          inputs.noctalia.homeModules.default
        ];

        stylix.targets.noctalia.enable = false;

        programs.noctalia = {
          enable = true;
          # this is declared in plugins.nix instead
          # package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
          systemd.enable = true;

          settings = {
            # The following settings are disabled here, but can be enabled through the custom options
            wallpaper.enabled = lib.mkDefault false;
            nightlight.enabled = lib.mkDefault false;
            lockscreen.enabled = lib.mkDefault false;
            notification.enable_daemon = lib.mkDefault false;
            shell.clipboard_enabled = lib.mkDefault false;

            # I don't need this
            calendar.enabled = false;
            weather.enabled = false;

            # nice to have innit
            screen_time_enabled = true;

            shell = {
              greeter_sync.auto_sync = true;
              avatar_path = "${inputs.self.outPath}/config/images/pfp.png";
              settings_show_advanced = true;
              launch_apps_as_systemd_services = true;
            };

            ui = {
              font_family = fonts.monospace.name;
            };

            brightness = {
              enable_ddcutil = true;

              monitor = lib.listToAttrs (map (
                  m: {
                    name = m.name;
                    value = {
                      backend = m.backlightBackend;
                    };
                  }
                )
                config.custom.hardware.monitors);
            };

            bar = {
              order = ["default"];
              default = {
                enabled = true;

                position = "top";
                auto_hide = false;
                reserve_space = true;
                layer = "top";

                thickness = 34;
                scale = 1.05;
                background_opacity = "1.0";
                radius = 0;
                capsule_radius = 0;
                icon_color = "#${config.custom.theme.accent}";
                margin_ends = 0;
                margin_edge = 0;
                padding = 24;
                widget_spacing = 13;

                start = [
                  "caffeine"
                  "workspaces"
                  "ram"
                  "cpu"
                ];
                center = ["clock"];
                end = [
                  "keyboard_layout"
                  "volume"
                  "battery"
                  "brightness"
                  "network"
                  "bluetooth"
                ];
              };
            };

            widget = {
              clock.format = "%I:%M %A, %b %d";
              workspaces = with colors.withHashtag; {
                occupied_color = base00;
                empty_color = base00;
              };
            };

            theme = {
              mode = "dark";
              source = "custom";
              custom_palette = "Custom";
            };
          };
        };

        wayland.windowManager.hyprland.settings = lib.mkIf hyprland {
          layer_rule = [
            {
              match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
              no_anim = true;
            }
          ];
        };

        home.file.".config/noctalia/palettes/Custom.json".text = builtins.toJSON {
          dark = with colors.withHashtag; {
            mPrimary = "#${config.custom.theme.accent}";
            mOnPrimary = base00;
            mSecondary = base0E;
            mOnSecondary = base00;
            mTertiary = base0C;
            mOnTertiary = base00;
            mError = base08;
            mOnError = base00;
            mSurface = base00;
            mOnSurface = base05;
            mSurfaceVariant = base01;
            mOnSurfaceVariant = base04;
            mOutline = base03;
            mShadow = base00;
            mHover = base02;
            mOnHover = base05;
            terminal = {
              background = base00;
              foreground = base05;
              cursor = base05;
              cursorText = base00;
              selectionBg = base05;
              selectionFg = base00;
            };
            normal = {
              black = base00;
              red = base08;
              green = base0B;
              yellow = base0A;
              blue = base0D;
              magenta = base0E;
              cyan = base0C;
              white = base05;
            };
            bright = {
              black = base03;
              red = base08;
              green = base0B;
              yellow = base0A;
              blue = base0D;
              magenta = base0E;
              cyan = base0C;
              white = base07;
            };
          };
        };
      };
    };
}
