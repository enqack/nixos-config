{ config, lib,  ... }:

{
  imports = [
    ../../../../modules/linux/base/users
  ];

  # modules.base.users.userOverrides.sysop.extraGroups = [ "greeter" ];
  
  modules.base.users.userOverrides.sysop.extraGroups = [ "dms-greeter" ];

  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  services.displayManager.dux-greeter = {
    enable = true;
    
    configHome = "/home/syosp";
    
    compositor = {
      name = "niri";
      customConfig = ''
        hotkey-overlay {
            skip-at-startup
        }

        environment {
            DMS_RUN_GREETER "1"
        }

        output "DP-1" {
          mode "1440x3440@99.998"
          position x=0 y=0
        }
        output "eDP-1" {
          mode "2400x38400@120.0"
          position x=0 y=1440
          focus-at-startup
        }

        layout {
          background-color "#000000"
          shadow {
            on
          }
        }
      '';
    };
  };  
}
