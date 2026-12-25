{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    deadnix
    graphviz # for nix-du
    nil
    nix-diff
    nix-du
    nix-health
    nix-init
    nix-inspect
    nix-melt
    nix-output-monitor
    nix-prefetch
    nix-prefetch-git
    nix-search
    nix-search-tv
    # inputs.nix-search-tv.packages.${pkgs.system}.default
    nix-top
    nix-tree
    nixd
    nixfmt
    inputs.nox.packages.${pkgs.system}.default
    nvd
    nurl
    manix
    statix
  ];
}
