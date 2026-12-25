{ config, lib, pkgs, ... }:
let
  cfg = config.modules.services.fprintd;
in
{
  options.modules.services.fprintd = {
    enable = lib.mkEnableOption "services fprintd configuration";
  };

  config = lib.mkIf cfg.enable {
    services.fprintd = {
      enable = true;
      tod = {
        enable = true;
        driver = pkgs.libfprint-2-tod1-goodix-550a;
      };
    };

    security.pam.services.greetd.fprintAuth = true;
  };
}
