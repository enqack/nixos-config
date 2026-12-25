{ inputs, ... }:

[
  {
    name = "flex";
    system = "x86_64-linux";
    extraModules = [ ];
    critical = true;
  }
  {
    name = "forte";
    system = "aarch64-darwin";
    extraModules = [ ];
    critical = true;
  }
  {
    name = "focal";
    system = "x86_64-linux";
    extraModules = [
      inputs.mt7927.nixosModules.default
    ];
    critical = false;
  }
  {
    name = "grillage";
    system = "x86_64-linux";
    extraModules = [ ];
    critical = true;
  }
  {
    name = "knell";
    system = "x86_64-linux";
    extraModules = [ ];
    critical = false;
  }
  {
    name = "nixany";
    system = "x86_64-linux";
    extraModules = [ ];
    critical = false;
  }
  {
    name = "nesttest";
    system = "x86_64-linux";
    extraModules = [ ];
    critical = false;
  }
]
