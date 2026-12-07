# Dendritic public modules and private hosts

## Two independent flakes, the same pattern

The public flake exports reusable `nixosModules.*` and `homeModules.common`.
Personal `nixosConfigurations.*`, generated hardware files, account/Git/SSH
identity, private dependencies and deployment-specific inference settings live
in a separate private flake outside this checkout. No public fallback copies are
kept. Missing private configuration must fail explicitly, not remove required
services or apply placeholder access settings.

Both flakes use flake-parts with `import-tree ./modules`. Each file inside either
`modules/` tree is a flake-parts module contributing named outputs. Ordinary
NixOS/Home Manager modules stay outside the auto-imported tree unless wrapped.
There is no central list of feature files to maintain.

For example, a private flake can follow the public inputs and retain their exact
pins (replace the illustrative repository and revision):

```nix
{
  inputs = {
    nomados.url = "github:OWNER/NomadOS/REVISION";
    nixpkgs.follows = "nomados/nixpkgs";
    flake-parts.follows = "nomados/flake-parts";
    import-tree.follows = "nomados/import-tree";
  };
  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; }
      (inputs.import-tree ./modules);
}
```

A private dendritic host file then composes public features:

```nix
{ inputs, ... }: {
  flake.nixosConfigurations.example = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ../../../hosts/example/configuration.nix
      inputs.nomados.nixosModules.fonts
    ];
  };
}
```

The private host module supplies all actual boot/account/network requirements.
Public examples are not complete deployable host definitions. Operators retain
the real private checkout location, source-update/build commands, migration
evidence and rollback instructions in private records.

## Feature ownership and checks

Public modules describe reusable behavior; the private flake chooses which
features a machine imports and enables. Preserve existing service ownership and
state. Unrelated hosting projects do not belong in this composition, and unused
feature scaffolds should not imply an installed or validated service.

Check public module discovery without building or activating services:

```sh
nix flake check --offline --all-systems --no-build --no-update-lock-file
```

This is an evaluation check, not runtime security validation. Host equivalence
checks belong in the private composition review; no public personal-host outputs
or deployment evidence are needed.

New Nix files must be tracked for a Git-backed flake input to see them. Stage only
reviewed explicit paths, never private material or broad directory contents.
The private development consumer may use a local Git input; its development lock
must be refreshed deliberately after public source changes. Replace that input
with a reviewed immutable revision for distribution; do not publish a local path.

## Migration safety and privacy limits

Move generated hardware files byte-for-byte, preserve mandatory private services
and use pure/equivalent package pins. Compare complete system and Home Manager
derivations before/after before considering activation. Preserve pre-migration
source privately for rollback; never use a destructive Git reset to recover it.

Keeping source in a private directory is not encrypted backup or a remote private
repository. Nix still copies evaluated configuration into its store: no plaintext
credentials belong in either flake. Public history/metadata still contains prior
content; this split does not rewrite history or revoke external copies.
