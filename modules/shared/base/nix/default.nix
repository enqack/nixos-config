{ config, lib, pkgs, ... }:
let
  cfg = config.modules.base.nix;
in
{
  options.modules.base.nix = {
    enable = lib.mkEnableOption "base nix configuration";
  };

  config = lib.mkIf cfg.enable {
    nix = {
      enable = cfg.enable;
      optimise.automatic = cfg.enable;
      settings = {
        experimental-features = [
          "nix-command"    
          "flakes"
          "provenance"
        ];
        system-features = [
          "benchmark"
          "big-parallel"
          "kvm" 
          "nixos-test"
        ];
        max-jobs = "auto";
        sandbox = true;
        keep-outputs = true;
        keep-derivations = true;
        substituters = [
          "https://nix-community.cachix.org"
          "https://cache.nixos-cuda.org"
        ];
        trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];
        trusted-users = [ "@wheel" ];
      };
    };
    programs.nix-ld.enable = true;
  };
}
