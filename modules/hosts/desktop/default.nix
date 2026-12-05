{ self, inputs, ... }: {
  flake.nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    # A string, not a flake input: the private checkout stays outside NomadOS.
    specialArgs.rivetModulePath = "/home/mike/Kaizen/rivet/infrastructure/nixos/rivet.nix";
    modules = [
      ../../../hosts/desktop/configuration.nix
      self.nixosModules.umbriel
      self.nixosModules.noctalia
      self.nixosModules.noctaliaGreeter
      self.nixosModules.dev
      self.nixosModules.distrobox
      self.nixosModules.fonts
      self.nixosModules.homeManager
      self.nixosModules.mosh
      self.nixosModules.ollama
      self.nixosModules.tailscale
      self.nixosModules.rex
      self.nixosModules.rivet
      {
        services.rivet.user = "mike";

        home-manager.users.mike = { pkgs, ... }: {
          imports = [ self.homeModules.common ];
          home.username = "mike";
          home.homeDirectory = "/home/mike";
          home.packages = [
            inputs.ghostty.packages.x86_64-linux.default
            pkgs.vscode
            pkgs.firefox
          ];
        };
      }
    ];
  };
}
