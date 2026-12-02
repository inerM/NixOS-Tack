{ pkgs, project, wrappers, packagesFor, ... }:
{
  wrappersModules.kitty = {
    config,
    lib,
    ...
  }: {
    options.shell = lib.mkOption {
      type = lib.types.str;
      default = "";
    };

    config = {
      appendFlag = lib.mkAfter (
        lib.optionals (config.shell != "") [config.shell]
      );

      env.FONTCONFIG_FILE = toString (let
         p = packagesFor config.pkgs.stdenv.hostPlatform.system;
      in config.pkgs.makeFontsConf {
        fontDirectories = [
          p.sf-pro
          p.sf-mono
          config.pkgs.ibm-plex
          config.pkgs.nerd-fonts.space-mono 
          config.pkgs.nerd-fonts.symbols-only
          config.pkgs.noto-fonts-color-emoji
          config.pkgs.noto-fonts-cjk-sans 
        ];
      });

      settings = {
        enable_audio_bell = "no";
        background_opacity = 0.7;
#        background_image = "${../assets/kitty-bg.png}";
#       background_image_layout = "cscaled";
        background_tint = 0.50;
                 
        font_size = 10;
        font_family = "SF Mono";
#        bold_font = ''family="IBM Plex Mono" style=Bold'';
#        italic_font = ''family="IBM Plex Mono" style=Italic'';
#        bold_italic_font = ''family="IBM Plex Mono" style="Bold Italic"'';
        
        allow_remote_control = "yes";
        shell_integration = "enabled";

        cursor = project.theme.base06;
        cursor_text_color = project.theme.base00;
        cursor_shape = "block";

        cursor_trail = 10;
        cursor_trail_color = project.theme.base03;
        cursor_trail_decay = "0.2 0.5";

        window_padding_width = 14;
        confirm_os_window_close = 0;

        background = "#0b0b0b"; #project.theme.base00;
        foreground = project.theme.base06;

        selection_foreground = project.theme.base06;
        selection_background = project.theme.base02;

        active_tab_foreground = project.theme.base05;
        active_tab_background = project.theme.base02;
        inactive_tab_foreground = project.theme.base04;
        inactive_tab_background = project.theme.base01;

        color0 = project.theme.base00;
        color8 = project.theme.comment;

        color1 = project.theme.base08;
        color9 = project.theme.base08;

        color2 = project.theme.base0B;
        color10 = project.theme.base0B;

        color3 = project.theme.base0A;
        color11 = project.theme.base0A;

        color4 = project.theme.base0D;
        color12 = project.theme.base0D;

        color5 = project.theme.base0E;
        color13 = project.theme.base0E;

        color6 = project.theme.base0C;
        color14 = project.theme.base0C;

        color7 = project.theme.base05;
        color15 = project.theme.base07;

        # Nerd Font symbols
        symbol_map =
          "U+E000-U+F8FF,U+F0000-U+FFFFD Symbols Nerd Font Mono";
      };

      extraConfig = lib.concatMapStringsSep "\n" (m: "map ${m}") [
        "alt+1 goto_tab 1"
        "alt+2 goto_tab 2"
        "alt+3 goto_tab 3"
        "alt+4 goto_tab 4"
        "alt+5 goto_tab 5"
        "alt+6 goto_tab 6"
        "alt+7 goto_tab 7"
        "alt+8 goto_tab 8"
        "alt+9 goto_tab 9"
        "ctrl+shift+w close_tab"
        "ctrl+t new_tab_with_cwd"
        "ctrl+shift+t new_tab"
      ];
    };
  };

  packages.kitty =
    (wrappers.kitty.apply {
      inherit pkgs;
      imports = [project.wrappersModules.kitty];
    }).wrapper;
}
