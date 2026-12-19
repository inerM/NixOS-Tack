{ pkgs, project, packagesFor, sources, ... }:
let
  lib = pkgs.lib;
  system = pkgs.stdenv.hostPlatform.system;

  umbriel = (builtins.getFlake
    "github:noctalia-dev/umbriel/${sources._meta.umbriel.rev}"
  ).packages.${system}.default;

  quickshellExe = lib.getExe (packagesFor system).quickshell;
  launcher = action: "spawn ${quickshellExe} ipc call launcher ${action}";

  once = action: { inherit action; repeat = false; };
  wallpaper = pkgs.writeShellScript "umbriel-wallpaper" ''
    exec ${lib.getExe pkgs.swaybg} -i ${lib.escapeShellArg (toString project.wallpaper)} -m fill
  '';

  screenshot = pkgs.writeShellScript "umbriel-screenshot" ''
    set -eu
    dir="$HOME/Pictures/Screenshots"
    ${pkgs.coreutils}/bin/mkdir -p "$dir"
    file="$dir/$(${pkgs.coreutils}/bin/date +%Y-%m-%d_%H-%M-%S).png"
    case "''${1:-region}" in
      region)
        geometry="$(${lib.getExe pkgs.slurp})" || exit 0
        ${lib.getExe pkgs.grim} -g "$geometry" "$file"
        ;;
      screen) ${lib.getExe pkgs.grim} "$file" ;;
    esac
    ${pkgs.wl-clipboard}/bin/wl-copy --type image/png < "$file"
    ${lib.getExe pkgs.libnotify} -a Screenshot -i "$file" "Screen captured" "copied to clipboard" || true
  '';

  workspaceBinds = lib.listToAttrs (lib.concatMap (n: let
    key = if n == 10 then "0" else toString n;
    ws = toString n;
  in [
    { name = "Mod+${key}"; value = "workspace-switch ${ws}"; }
    { name = "Mod+Shift+${key}"; value = "column-move-to-workspace ${ws}"; }
  ]) (lib.range 1 10));

  defaults = (pkgs.formats.toml {}).generate "umbriel-defaults.toml" {
    general = {
      show_cheatsheet = false;
      xwayland = true;
      autostart = [ quickshellExe "${wallpaper}" ];
    };
    input = {
      focus = { follows_mouse = "sloppy"; hover_raises = false; };
      keyboard.layout = "us";
      touchpad = { natural_scroll = true; tap = true; disable_while_typing = true; };
      mouse.accel_profile = "flat";
      cursor = { theme = "Bibata-Modern-Classic"; size = 20; };
    };
    layout = {
      mode = "scrolling";
      gap = 5;
      scrolling = { default_extent_fraction = 0.65; center_underfull_strip = true; center_focused = "never"; };
    };
    overview = {
      zoom = 0.40;
      background_blur = false;
      workspace_wallpaper = false;

      scroll_factor_horizontal = 1.0;
      scroll_factor_vertical = 1.0;
    };
    appearance = {
      prefer_no_csd = true;
      border_width = 1;
      outer_border_width = 0;
      corner_radius = 0;
      title_bar.mode = "off";
      blur = { enabled = true; optimized = true; passes = 1; radius = 3; noise = 0.06; saturation = 1.0; brightness = 1.0; contrast = 1.0; };
      shadow = { enabled = false; softness = 20; offset_x = 0; offset_y = 0; };
    };
    colors = {
      background = project.theme.base00;
      text_primary = project.theme.base05;
      accent_primary = project.theme.base05;
      warning = project.theme.base07;
      shadow = "#000000B0";
      border = { focused = project.theme.base05; unfocused = project.theme.base02; };
      overview = { background_tint = "#00000000"; workspace_background = "#00000000"; badge = "#00000000"; };
    };
    animation = {
      enabled = true;
      duration_ms = 140;
      curve = "snappy";
    
      windows_in = {
        enabled = true;
        curve = "spring:0.85,1400";
        style = "popin";
        scale = 0.92;
      };
    
      windows_out = {
        enabled = true;
        duration_ms = 110;
        curve = "0.42,0,1,1";
        style = "popin";
        scale = 0.95;
      };
    
      windows_move = {
        enabled = true;
        curve = "spring:1,1200";
      };
    
      windows_resize = {
        enabled = true;
        curve = "spring:1,1500";
      };
    
      workspaces = {
        enabled = true;
        style = "slide";
        curve = "spring:0.95,1100";
      };
    
      overview = {
        enabled = true;
        curve = "spring:0.9,1100";
        workspace_curve = "spring:1,1400";
      };
    
      scratchpad = {
        enabled = true;
        curve = "spring:0.85,1200";
        dim = 0.0;
        blur = false;
      };
    
      border = {
        enabled = true;
        duration_ms = 100;
        curve = "linear";
      };
    
      dim_unfocused.enabled = false;
      layers.enabled = false;
    };

    hot_corners.top_left.enabled = true;
    window_rule = [
      { opacity = 1.0; blur = false; }
      { match.is_focused = true; shadow = true; }
      { match.app_id = "^kitty$"; blur = true; }
      { match.app_id = "^dev\.noctalia\.luciole-chooser$"; default_floating = true; default_floating_size = { width = 0.55; height = 0.70; }; blur = true; }
      { match.app_id = "^helium$"; default_maximize = true; }

      { match.is_alone = true ; default_maximize = true ; }
      
    ];
    
    keybinds = {
      "Mod+Space" = once (launcher "apps");
      "Mod+Alt+Space" = once (launcher "files");
      "Mod+Shift+V" = once (launcher "clipboard");
      "Mod+Period" = once (launcher "emoji");
      "Mod+Return" = once "spawn kitty";
      "Mod+Q" = once "window-close";
      "Mod+F" = once "window-toggle-maximize";
      "Mod+G" = once "window-toggle-fullscreen";
      "Mod+Shift+F" = once "window-toggle-floating";
      "Mod+C" = once "column-center";
      "Mod+H" = "window-focus-left";
      "Mod+L" = "window-focus-right";
      "Mod+K" = "window-focus-up";
      "Mod+J" = "window-focus-down";
      "Mod+Left" = "window-focus-left";
      "Mod+Right" = "window-focus-right";
      "Mod+Up" = "window-focus-up";
      "Mod+Down" = "window-focus-down";
      "Mod+Shift+H" = "column-move-left";
      "Mod+Shift+L" = "column-move-right";
      "Mod+Shift+K" = "window-move-up";
      "Mod+Shift+J" = "window-move-down";
      "Mod+Tab" = once "overview-toggle";
      "Mod+Shift+Escape" = once "session-quit";
      "Mod+Shift+T" = "workspace-set-layout toggle";
      XF86AudioRaiseVolume = "spawn ${pkgs.wireplumber}/bin/wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+";
      XF86AudioLowerVolume = "spawn ${pkgs.wireplumber}/bin/wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-";
      "Mod+Ctrl+H" = "window-modify-primary-extent -0.05";
      "Mod+Ctrl+L" = "window-modify-primary-extent +0.05";
      "Mod+Ctrl+J" = "window-modify-secondary-extent -0.05";
      "Mod+Ctrl+K" = "window-modify-secondary-extent +0.05";
      "Mod+WheelDown" = "window-focus-left";
      "Mod+WheelUp" = "window-focus-right";
      "Mod+Ctrl+WheelDown" = "workspace-next";
      "Mod+Ctrl+WheelUp" = "workspace-previous";
      "Print" = once "spawn ${screenshot} region";
      "Ctrl+Print" = once "spawn ${screenshot} screen";
      "Alt+Print" = once "spawn ${screenshot} region";
    } // workspaceBinds;
  };
in {
  packages.umbriel = umbriel;
  nixosModules.umbriel = { lib, ... }: {

    hardware.graphics.enable = lib.mkDefault true;
    security.polkit.enable = lib.mkDefault true;

    environment.systemPackages = [ umbriel ];
    services.displayManager.sessionPackages = [ umbriel ];
    systemd.packages = [ umbriel ];
    systemd.user.services.umbriel = { restartIfChanged = false; enableDefaultPath = false; };

    environment.etc."xdg/umbriel/defaults.toml".source = defaults;
    environment.etc."xdg/umbriel/config.toml".text = ''
      [include]
      files = ["/etc/xdg/umbriel/defaults.toml"]

      [include.optional]
      files = ["~/.config/umbriel/override.toml"]
    '';

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      config.umbriel = {
        default = [ "gtk" ];
      };
    };
  };
}
