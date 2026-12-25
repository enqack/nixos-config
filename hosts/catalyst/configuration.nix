{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    (import ./disko-configuration.nix {
      rootfs = "/dev/nvme0n1";
      homefs = "/dev/nvme1n1";
    })

    ../../profiles/linux/roles/workstation

    ../../profiles/shared/software/python
    ../../profiles/shared/software/steam
    ../../profiles/linux/software/dux-greeter

    ../../modules/linux/hardware/spacemouse
  ];

  config = {
    networking = {
      hostName = "catalyst";
      dhcpcd = {
        enable = true;
        denyInterfaces = [
          "enp113s0"
          "br0"
        ];
      };
      firewall = {
        allowedTCPPorts = [ 5000 27015 27036 ];
        allowedUDPPorts = [ 65458 27015 ];
        allowedUDPPortRanges = [
          {
            from = 23235;
            to = 23262;
          }
          {
            from = 23243;
            to = 23253;
          }
          {
            from = 27031;
            to = 27036;
          }
        ];
      };
    };

    systemd.network = {
      enable = true;
      netdevs."20-br0" = {
        netdevConfig = {
          Kind = "bridge";
          Name = "br0";
          #MACAddress = "a0:ad:9f:89:1c:8f";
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
          Address = "192.168.10.100/24";
          Gateway = "192.168.10.1";
          DNS = "192.168.10.1";
        };
      };
    };

    boot.kernelParams = [
      "nvidia_drm.modeset=1"
      "video=HDMI-A-2:preferred"
      "video=DP-3:connected"
    ];
  
    modules.hardware.spacemouse.enable = true;
    modules.system.boot.grubGfxMode = "3440x1440,2560x1440,1920x1080,auto";

    distro-grub-themes = {
      enable = true;
    };

    # boot.loader.grub = {
    #   theme = pkgs.sleek-grub-theme;
    #   #splashImage = "${pkgs.sleek-grub-theme}";
    # };

    virtualisation.containers.enable = true;
    
    boot.kernelPackages = pkgs.linuxPackages;

    hardware.mediatek-mt7927 = {
      enable = false;
      enableWifi = true;
      enableBluetooth = true;
      disableAspm = true;
    };
  
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      open = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      # package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
      #   version = "615.78.08";
      #   sha256_64bit = "sha256-Pj9t3cLudnoIGFMAr3vjyyhuznZpjS3eNSRZl4LQf/4=";
      #   openSha256 = "sha256-HBINiOjL0ZJLIAJeNIBYHBnwgUXtNwPPtnFpAI1YwF4=";
      #   settingsSha256 = "sha256-inDRpG02sdDgHmlqgu/DsgK8OFdOt1fZIYyXdhlGC/c=";
      #   persistencedSha256 = "sha256-RzeR6Ldct6MUxjnXRyThdh5Y3jjMehTVg85MtwuWNX4=";
      # };
      nvidiaSettings = true;
      modesetting.enable = true;
      powerManagement.enable = true;
    };

    services.displayManager.sessionPackages = [ pkgs.niri pkgs.mangowc ];
    services.displayManager.defaultSession = "niri";

    services.udev.extraRules = ''
      ATTRS{idVendor}=="256f", ATTRS{idProduct}=="c638", ENV{LIBINPUT_IGNORE_DEVICE}="1"
      SUBSYSTEM=="input", ATTRS{idVendor}=="256f", ATTRS{idProduct}=="c638", TAG+="systemd", ENV{SYSTEMD_WANTS}="spnav-mouse.service"
    '';

    systemd.services.spnav-mouse = {
      enable = true;
      #wantedBy = [ "default.target" ];
      description = "SpaceMouse to mouse control bridge using spacenavd.";
      serviceConfig = {
        Type = "simple";
        ExecStart = ''
          ${inputs.spnav-mouse.packages.x86_64-linux.spnav-mouse}/bin/spnav-mouse
        '';
      };
    };

    # boot.initrd.systemd.emergencyAccess = true;

    environment.systemPackages = with pkgs; [
      inputs.spnav-mouse.packages.${config.nixpkgs.system}.spnav-mouse
      eslint
      obs-studio
      wineWow64Packages.full
    ];
  };
}
