{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.modules.base.nix-determinate;
in
{
  options.modules.base.nix-determinate = {
    enable = lib.mkEnableOption "darwin base nix determinate configuration";
  };

  config = lib.mkIf cfg.enable {
    determinateNix = {
      enable = true;
      customSettings = {
        extra-experimental-features =  [ "provenance" ];
        flake-registry = "/etc/nix/flake-registry.json";
        system-features = [ "benchmark" "big-parallel" "kvm" "nixos-test" ];
      };
      determinateNixd = {
        garbageCollector.strategy = "disabled";
      };
    };
  };
}
