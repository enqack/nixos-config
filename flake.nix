{
  description = "NixOS and Nix-Darwin configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin?ref=nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    determinate.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager?ref=release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    distro-grub-themes.url = "github:AdisonCavani/distro-grub-themes";
    distro-grub-themes.inputs.nixpkgs.follows = "nixpkgs";

    nix-search-tv.url = "github:3timeslazy/nix-search-tv?ref=v2.2.10";
    nix-search-tv.inputs.nixpkgs.follows = "nixpkgs";

    dux-shell.url = "github:duxlabs-dev/dux-shell/stable";
    dux-shell.inputs.nixpkgs.follows = "nixpkgs";
    
    dux-greeter.url = "github:duxlabs-dev/dux-greeter";
    dux-greeter.inputs.nixpkgs.follows = "nixpkgs";

    nox.url = "github:madsbv/nix-options-search";
    nox.inputs.nixpkgs.follows = "nixpkgs";

    mt7927.url = "github:cmspam/mt7927-nixos";
    mt7927.inputs.nixpkgs.follows = "nixpkgs-unstable";
    
    spnav-mouse.url = "github:enqack/spnav-mouse";
    spnav-mouse.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      nix-darwin,
      determinate,
      home-manager,
      disko,
      sops-nix,
      distro-grub-themes,
      nix-search-tv,
      dux-shell,
      dux-greeter,
      ...
    }:
    let
      lib = nixpkgs.lib;

      isDarwin = sys: lib.hasSuffix "-darwin" sys;

      # Load the nix file with host definitions
      hosts = import ./hosts.nix { inherit inputs; };

      # Validation function to ensure each host has the correct fields
      isValidHost =
        host:
        lib.isAttrs host
        && lib.hasAttr "name" host
        && lib.isString host.name
        && lib.hasAttr "system" host
        && lib.isString host.system
        && lib.hasAttr "extraModules" host
        && lib.isList host.extraModules
        && lib.hasAttr "critical" host
        && lib.isBool host.critical;

      # Filter out invalid hosts and keep only valid ones
      validHosts = lib.filter isValidHost hosts;

      # Define fallback hosts for any missing critical hosts
      fallbackHosts = [
        {
          name = "forte";
          system = "aarch64-darwin";
          extraModules = [ ];
          critical = true;
        }
        {
          name = "scalar";
          system = "x86_64-linux";
          extraModules = [ ];
          critical = true;
        }
        {
          name = "reactor";
          system = "x86_64-linux";
          extraModules = [ ];
          critical = true;
        }
        {
          name = "catalyst";
          system = "x86_64-linux";
          extraModules = [
            dux-shell.nixosModules.dank-material-shell
            dux-greeter.nixosModules.default
            inputs.mt7927.nixosModules.default
          ];
          critical = true;
        }
        {
          name = "tartarus";
          system = "x86_64-linux";
          extraModules = [
            dux-shell.nixosModules.dank-material-shell
            dux-greeter.nixosModules.default
          ];
          critical = true;
        }
        {
          name = "elysium";
          system = "x86_64-linux";
          extraModules = [
            dux-shell.nixosModules.dank-material-shell
            dux-greeter.nixosModules.default
            inputs.mt7927.nixosModules.default
          ];
          critical = true;
        }
      ];

      # Combine valid hosts with fallback critical hosts (only if missing)
      allHosts =
        lib.concatMap (
          host: if lib.any (h: h.name == host.name) validHosts then [ ] else [ host ]
        ) fallbackHosts
        ++ validHosts;

      linuxHosts = lib.filter (h: !(isDarwin h.system)) allHosts;
      darwinHosts = lib.filter (h: isDarwin h.system) allHosts;

      mkLinuxHost =
        host:
        nixpkgs.lib.nixosSystem {
          system = host.system;

          pkgs = import nixpkgs {
            system = host.system;
            config.allowUnfree = true;
          };

          specialArgs = {
            inherit inputs;
          };

          modules = [
            disko.nixosModules.disko
            ./hosts/${host.name}/configuration.nix
            determinate.nixosModules.default
            home-manager.nixosModules.home-manager
            sops-nix.nixosModules.sops
            distro-grub-themes.nixosModules.x86_64-linux.default
          ]
          ++ host.extraModules;
        };

      mkDarwinHost =
        host:
        nix-darwin.lib.darwinSystem {
          system = host.system;          

          pkgs = import nixpkgs {
            system = host.system;
            config.allowUnfree = true;
          };

          specialArgs = {
            inherit inputs;
          };

          modules = [
            ./hosts/${host.name}/configuration.nix
            determinate.darwinModules.default
            home-manager.darwinModules.home-manager
            sops-nix.darwinModules.sops
          ]
          ++ host.extraModules;
        };

    in
    {
      nixosConfigurations = lib.listToAttrs (
        map (h: { name = h.name; value = mkLinuxHost h; }) linuxHosts
      );

      darwinConfigurations = lib.listToAttrs (
        map (h: { name = h.name; value = mkDarwinHost h; }) darwinHosts
      );
    };
}
