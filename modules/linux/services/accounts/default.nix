{ config, lib, pkgs, ... }:
let
  cfg = config.modules.services.accounts-daemon;
in
{
  options.modules.services.accounts-daemon = {
    enable = lib.mkEnableOption "services accounts-daemon configuration";
  };

  config = lib.mkIf cfg.enable {
    services.accounts-daemon = {
      enable = true;
    };
  };
}
