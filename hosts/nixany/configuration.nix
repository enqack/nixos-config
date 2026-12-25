{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disko-configuration.nix

    ../../profiles/linux/roles/desktop
  ];
}
