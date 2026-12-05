{ inputs, ... }: {
  flake.nixosModules.rex = {
    imports = [ inputs.rex.nixosModules.default ];

    services.rex.loginServer = {
      enable = true;
      tailscaleServe = {
        enable = true;
        httpsPort = 443;
      };
    };
  };
}
