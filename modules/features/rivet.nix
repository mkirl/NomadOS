{ ... }: {
  flake.nixosModules.rivet = { rivetModulePath, ... }: {
    # Resolve only when a host opts in. Never silently drop a running service.
    imports = [
      (if builtins.pathExists rivetModulePath then rivetModulePath else
        throw ''
          Rivet's private NixOS module is unavailable at ${rivetModulePath}.
          Restore the private checkout and rebuild with --impure.
          Refusing to build a generation that silently removes Rivet.
        '')
    ];

    services.rivet.enable = true;
  };
}
