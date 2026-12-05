{ ... }: {
  flake.nixosModules.tailscale = { pkgs, ... }: {
    services.tailscale = {
      enable = true;
      # Keep Tailscale current without updating the entire nixpkgs input.
      package = pkgs.tailscale.overrideAttrs (finalAttrs: _: {
        version = "1.104.5";
        src = pkgs.fetchFromGitHub {
          owner = "tailscale";
          repo = "tailscale";
          tag = "v${finalAttrs.version}";
          hash = "sha256-aq4pBe75wNRFDEa3kSDa/pBLsZws5mOUOjHDUycpmXM=";
        };
        vendorHash = "sha256-RvaouD88naVNOPJBVcqMaAn+ovjXI4g83ShCdRiR5/Q=";
      });
    };
  };
}
