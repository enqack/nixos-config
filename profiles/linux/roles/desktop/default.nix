{ pkgs, ... }:
let
  nixos-blur-theme = import ../../../../pkgs/plymouth-themes/nixos-blur { pkgs = pkgs; };
  nixos-black-snowflake-plymouth = import ../../../../pkgs/plymouth-themes/nixos-black-snowflake {
    pkgs = pkgs;
  };
  cptv = import ../../../../pkgs/cptv { pkgs = pkgs; };
in
{
  imports = [
    # base profile
    ../base

    ../../../../modules/linux/hardware/graphics
    ../../../../modules/linux/hardware/bluetooth
    ../../../../modules/linux/hardware/printing
    ../../../../modules/linux/hardware/sound

    ../../../../modules/linux/services/plymouth-config
    ../../../../modules/linux/services/xserver

    ../../../../overlays/linux/google-chrome
    ../../../../overlays/linux/vscode
  ];

  modules.base.networking.backend = "networkmanager";
  modules.hardware.graphics.enable = true;
  modules.hardware.bluetooth.enable = true;
  modules.hardware.printing.enable = true;
  modules.hardware.sound.enable = true;
  modules.services.plymouth-config.enable = true;
  modules.services.xserver.enable = true;

  services.printing = {
    enable = true;
    browsed.enable = true;
    cups-pdf = {
      enable = true;
    };
  };

  services.udisks2.enable = true;

  # List packages installed in desktop profile.
  environment.systemPackages = with pkgs; [
    alacritty
    alsa-utils
    ansi2html
    bluez
    calcurse
    caligula
    cmatrix
    cptv
    firefox
    fuzzel
    gomatrix
    google-chrome
    gscreenshot
    kitty
    krita
    libreoffice-qt6
    libsixel
    libxkbcommon
    liquidctl
    mesa
    #nemo
    nixos-bgrt-plymouth
    nixos-blur-theme
    nixos-black-snowflake-plymouth
    nixos-icons
    scrot
    slurp
    swayimg
    swaynotificationcenter
    swayosd
    vlc
    vscode
    wayland
    wayland-protocols
    wayland-utils
    wezterm
    wl-clipboard
    wofi
    setxkbmap
    xcursor-themes
    xwayland
  ];

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
