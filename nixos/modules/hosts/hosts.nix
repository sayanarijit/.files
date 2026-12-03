{ inputs, config, lib, ... }: {
  options.nixosModules = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = {};
  };

  config.flake.nixosConfigurations = {
    katana = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        config.nixosModules.base
        config.nixosModules.niri
        config.nixosModules.katana
        inputs.home-manager.nixosModules.default
      ];
    };

    kunai = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        config.nixosModules.base
        config.nixosModules.niri
        config.nixosModules.kunai
        inputs.home-manager.nixosModules.default
      ];
    };
  };
}
