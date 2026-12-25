{ config, lib,  ... }:

{
  imports = [
    ../../../../modules/linux/base/users
  ];

  modules.base.users.userOverrides.sysop.extraGroups = [ "dms-greeter" ];

  programs = {
    niri = {
      enable = true;
      useNautilus = false;
    };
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
        output "HDMI-A-2" {
          mode "1440x3340@100.002"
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
