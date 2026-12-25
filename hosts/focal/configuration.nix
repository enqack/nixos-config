{ lib, pkgs, config, ... }:

{
  imports = [
    ./hardware-configuration.nix
    (import ./disko-configuration.nix { device = "/dev/nvme0n1"; })

    ../../profiles/linux/roles/desktop

    ../../profiles/shared/software/python
    ../../profiles/shared/software/steam
    ../../profiles/linux/software/dms-greeter
  ];

  config = {
    networking = {
      hostName = "focal";
    };

    systemd.network = {
      enable = true;
      netdevs."20-br0" = {
        netdevConfig = {
          Kind = "bridge";
          Name = "br0";
          MACAddress = "a0:ad:9f:89:1c:8f";
        };
        bridgeConfig.STP = false;
      };
      networks."05-enp113s0" = {
        matchConfig.Name = "enp113s0";
        networkConfig.Bridge = "br0";
        networkConfig.DHCP = "no";
        networkConfig.IPv6AcceptRA = "no";
        linkConfig.RequiredForOnline = "no";
      };
      networks."40-br0" = {
        matchConfig.Name = "br0";
        networkConfig = {
          Address = "192.168.10.110/24";
          Gateway = "192.168.10.1";
          DNS = "192.168.10.1";
        };
      };
      networks."50-wlan" = {
        matchConfig.Name = "wlan0";
        networkConfig = {
          Address = "192.168.10.111/24";
          Gateway = "192.168.10.1";
          DNS = "192.168.10.1.";
        };
      };
    };
    
    modules.services.nixos-updates.enable = lib.mkForce false;
    modules.system.boot.grubGfxMode = "2560x1440,1920x1080,auto";

    distro-grub-themes = {
      enable = true;  
    };

    hardware.mediatek-mt7927 = {
      enable = true;
      enableWifi = true;
      enableBluetooth = true;
      disableAspm = true;
    };
    
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      open = true;
      package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
        version = "610.57.04";
        sha256_64bit = "sha256-suk1xmuDuwDAyFe8jg7g/VLekoa0DJzB7sKafOfrEW0=";
        openSha256 = "sha256-rQHOOOY4KL92Ww3KDwh+j4eGU7oNAH8LutZC5wmFnPo=";
        settingsSha256 = "sha256-ZEMo8I8Zc2Tq6RVDNYpAH+f094dUaZiBqO+5f6lIjRI=";
        persistencedSha256 = lib.fakeSha256;
      };
      modesetting.enable = true;
    };
    services.displayManager.sessionPackages = [ pkgs.mangowc pkgs.niri ];
    services.displayManager.dms-greeter.compositor.name = "niri";

   # boot.initrd.systemd.emergencyAccess = true;

    environment.systemPackages = with pkgs; [
      eslint
      obs-studio
      wineWow64Packages.full
    ];
  };
}
