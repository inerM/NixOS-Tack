{
   nixosModules.ly = { pkgs, ... }:
{
  services.displayManager.ly = {
    enable = true;
    settings = {
      
      box_position_h = 0.1;              # 0.0 = far left, 0.5 = center, 1.0 = far right
      box_position_v = 0.5;              # vertical, 0.5 = middle


      hide_borders = true;
      full_color = true;      
    };
  };
 };
}

