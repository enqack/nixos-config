{ lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    (import ./disko-configuration.nix { device = "/dev/nvme0n1"; })

    ../../profiles/linux/roles/laptop

    ../../profiles/shared/software/python
    ../../profiles/shared/software/steam
    
    ../../profiles/linux/software/dux-greeter
  ];

  config = {
    networking = {
      hostName = "scalar";
    };

    modules.services.fprintd.enable = true;
    modules.services.nixos-updates.enable = lib.mkForce false;
    modules.system.boot.grubGfxMode = "2560x1440,1920x1080,auto";

    distro-grub-themes = {
      enable = true;  
    };
    
    virtualisation.containers.enable = true;

    services.xserver.videoDrivers = [ "amdgpu" ];

    # boot.initrd.systemd.emergencyAccess = true;

    environment.systemPackages = with pkgs; [
      eslint
      obs-studio
      wineWow64Packages.stable
    ];
  };
}
