{ pkgs, project, packagesFor, sources, ... }:
let
  lib = pkgs.lib;
  system = pkgs.stdenv.hostPlatform.system;
  theme = project.theme;

  luciole = (builtins.getFlake
    "github:noctalia-dev/luciole/${sources._meta.luciole.rev}"
  ).packages.${system}.default;

  toml = pkgs.formats.toml { };

  settings = toml.generate "luciole-config.toml" {
    schema_version = 1;

    browser = {
      color_scheme = "auto";
      reduce_animation = true;
      use_ssd = true;
      
      # Appearance
      density = "compact";
      background_opacity = 1.0;
      corner_radius_scale = 0.0;
      compact_menus = true;
      context_menu_icons = false;
      always_show_tab_bar = false;
      always_show_status_bar = true;

      # File browser
      view_mode = "list";
      list_icon_size = 20;
      grid_icon_size = 64;
      miller_icon_size = 20;
      miller_column_width = 220;

      show_hidden = false;
      show_backups = false;
      show_emblems = false;

      show_type_column = false;
      show_size_column = true;
      show_modified_column = true;

      directories_first = true;
      hidden_last = true;
      sort_by = "name";

      # Navigation
      activation_mode = "double_click";
      typing_mode = "filter";
      single_window = true;
      restore_last_window = false;
      always_show_full_path = false;

      # Sidebar
      show_sidebar = true;
      sidebar_width = 170;
      sidebar_tree = false;
      show_drives = true;
      show_network = false;
      show_recent = false;

      # Preview
      show_preview = false;
      preview_width = 260;

      # File picker
      chooser_view_mode = "list";
      chooser_list_icon_size = 20;
      chooser_grid_icon_size = 64;
      chooser_show_preview = true;
      chooser_show_hidden = true;
      chooser_start_folder = "last";
      chooser_directories_first = true;
      chooser_sort_by = "modified";

      # Thumbnail cache
      thumbnail_policy = "local";
      thumbnail_max_file_mib = 32;
      thumbnail_cache_mib = 128;

      terminal_command =
        lib.getExe (packagesFor system).terminal;
    };
  };

  palette = {
    primary = theme.base05;
    on_primary = theme.base00;

    primary_container = theme.base02;
    on_primary_container = theme.base06;

    secondary = theme.base04;
    on_secondary = theme.base00;
    secondary_container = theme.base01;
    on_secondary_container = theme.base05;

    tertiary = theme.base0D;
    on_tertiary = theme.base00;
    tertiary_container = theme.base02;
    on_tertiary_container = theme.base06;

    error = theme.base08;
    on_error = theme.base00;
    error_container = theme.bgDiffRed;
    on_error_container = theme.base08;

    surface = theme.base00;
    on_surface = theme.base05;
    on_surface_variant = theme.comment;

    surface_container_low = theme.bgDark;
    surface_container = theme.base01;
    surface_container_high = theme.base02;
    surface_container_highest = "#3A3A3A";

    outline_variant = theme.borderInactive;

    shadow = "#080808";
    scrim = "#000000";

    hover = theme.base02;
    on_hover = theme.base06;
  };

  colors = toml.generate "luciole-colors.toml" {
    colors = palette;
    dark = palette;
  };

in {
  packages.luciole = luciole;

  nixosModules.app-luciole = { pkgs, ... }: {
    environment.systemPackages = [
      luciole
    ];

    services.gvfs.enable = true;

    # Declarative configuration sources
    environment.etc."luciole/config.toml".source = settings;
    environment.etc."luciole/colors.toml".source = colors;

    # Luciole reads its configuration from the user directory.
    systemd.user.tmpfiles.rules = [
      "d %h/.config/luciole 0755 - - -"
      "L %h/.config/luciole/config.toml - - - - /etc/luciole/config.toml"
      "L %h/.config/luciole/colors.toml - - - - /etc/luciole/colors.toml"
    ];

    xdg.portal = {
      enable = true;
    
      extraPortals = [
        luciole
        pkgs.xdg-desktop-portal-gtk
      ];
    
      config = {
        common = {
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        };
    
        niri = {
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        };
    
        umbriel = {
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
      };
    };
  };
}
