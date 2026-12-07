# NomadOS

A reusable NixOS module flake, built with [flake-parts](https://flake.parts/) and [import-tree](https://github.com/vic/import-tree) using the **dendritic pattern**: every `.nix` file under `modules/` is a self-contained flake-parts module that is auto-discovered and imported — there is no central list of imports to maintain by hand.

## Public modules, private machines

This public flake exports reusable system and Home Manager modules, not personal
host configurations. A separate private flake composes the actual machines using
the **same dendritic pattern**. Hardware files, accounts, identities and private
service settings remain mandatory there; they are not replaced with permissive
public fallbacks. See [docs/module-layout.md](docs/module-layout.md).

Desktop modules support [Umbriel](https://github.com/noctalia-dev/umbriel),
[noctalia](https://github.com/noctalia-dev/noctalia) and `noctalia-greeter`.

## Public repository privacy

See [docs/privacy.md](docs/privacy.md) for publication rules and review limitations.
Host-specific current source is composed privately, but Git history and metadata
can still identify deployment details. This is not a history rewrite or a guarantee
of anonymity. Keep operational inventories, evidence and credentials
outside the checkout. Do not infer credential safety from a pattern scan alone.

## The dendritic pattern

`flake.nix` does almost nothing itself:

```nix
outputs = inputs:
  inputs.flake-parts.lib.mkFlake { inherit inputs; }
    (inputs.import-tree ./modules);
```

`import-tree` walks `modules/` and imports every `.nix` file it finds as a flake-parts module. Each file is free to contribute to the flake's outputs independently — there's no `imports = [ ... ]` list to update every time a module is added or removed. Modules opt into the pieces of the flake they care about:

- **`flake.nixosModules.<name>`** — a reusable NixOS module (a "feature")
- **`flake.homeModules.<name>`** — a reusable Home Manager module
- **`flake.nixosConfigurations.<name>`** — a full machine, assembled in the private flake

Because every file is independently importable and namespaced under `flake.*`,
features stay decoupled. A public feature registers `flake.nixosModules.<name>`;
a private host composes `inputs.nomados.nixosModules.*` and
`inputs.nomados.homeModules.common`, plus its own private modules. No central
feature import list is introduced by the split.

> **Caveat — `homeModules` is currently single-file only.** `flake-parts` ships a built-in declaration for `flake.nixosModules` (a proper mergeable option, `lazyAttrsOf deferredModule`), which is why any number of files under `modules/features/` can each add their own `nixosModules.<name>` with no conflict. There is no equivalent built-in declaration for `flake.homeModules` — flake-parts doesn't know Home Manager exists — so right now only `modules/home/common.nix` may set it; a second file doing `flake.homeModules.<name> = ...` fails with `The option 'flake.homeModules' is defined multiple times`. Until this is fixed, new Home Manager config goes into `common.nix` directly (gate it with `lib.mkIf`/`lib.optionals` on `pkgs.stdenv.hostPlatform.isx86_64` etc. as needed), not a new file.
>
> To split `homeModules` across files the way `nixosModules` already works, add a small module declaring the option yourself, copying flake-parts' own pattern from its `modules/nixosModules.nix`:
> ```nix
> { lib, moduleLocation, ... }: {
>   options.flake.homeModules = lib.mkOption {
>     type = lib.types.lazyAttrsOf lib.types.deferredModule;
>     default = { };
>     apply = lib.mapAttrs (k: v: {
>       _file = "${toString moduleLocation}#homeModules.${k}";
>       imports = [ v ];
>     });
>   };
> }
> ```

## Directory layout

```
flake.nix                          # mkFlake + import-tree ./modules — no manual import list
modules/
  parts.nix                        # flake-parts systems declaration
  features/                        # one file per reusable NixOS feature
    dev.nix                        #   -> flake.nixosModules.dev (nix-ld)
    distrobox.nix                  #   -> flake.nixosModules.distrobox (podman/docker compat)
    fonts.nix                      #   -> flake.nixosModules.fonts
    home-manager.nix                #   -> flake.nixosModules.homeManager
    umbriel.nix                    #   -> flake.nixosModules.umbriel
    noctalia.nix                   #   -> flake.nixosModules.noctalia
    noctalia-greeter.nix           #   -> flake.nixosModules.noctaliaGreeter
  home/
    common.nix                     # -> flake.homeModules.common, shared Home Manager config
                                    #    (only file allowed to set homeModules right now, see caveat above)
wallpapers/                        # wallpapers referenced by noctalia config
docs/module-layout.md              # public/private dendritic composition
```

The private flake retains `modules/hosts/<machine>/default.nix` and
`hosts/<machine>/{configuration,hardware-configuration}.nix`. Identity-specific
Home Manager settings and deployment-specific service modules are private too.
Generated hardware files are moved unchanged, not regenerated or edited.

## Adding a new feature

Drop a new file under `modules/` that sets `flake.nixosModules.foo = { ... }: { ... };`.
It is exported automatically. A private host imports `inputs.nomados.nixosModules.foo`.
For features that expose an enable option, follow that module's opt-in contract.
Keep deployment-specific ownership and service selection in the private host flake.

## Build commands

Check the public module flake without building or activating services:

```bash
nix flake check --offline --no-build --no-update-lock-file
```

Build host configurations **from the private host flake, not this public root**.
Review its deployment prerequisites first. For an independently evaluable private
configuration:

```bash
nix build --no-update-lock-file \
  'path:.#nixosConfigurations.example-host.config.system.build.toplevel'
```

`example-host` is a placeholder, not an existing output. Host-specific external
modules may require a separate checkout and `--impure`; consult private operator
notes. A public-only clone intentionally has no personal host outputs. Never
remove a required module merely to make evaluation succeed, since doing so can
silently remove a service from the next generation.

After reviewing the candidate and explicitly approving activation:

```bash
sudo nixos-rebuild switch --flake path:.#example-host
```

Use `--impure` only for a reviewed host dependency that requires it. `path:.`
includes untracked files too: inspect the source tree first and keep private
records outside it. Building is not activation, and a successful build does not
validate service security or data migrations.

Update flake inputs:

```bash
nix flake update
```

Format Nix files (nixfmt-rfc-style):

```bash
nixfmt <file.nix>
```

## Host-specific operations

Access identities, connection URLs, private module locations, database/state
inventories and manually installed inference runtimes belong in private operator
records, not this public guide. Preserve those records before editing documentation.

Keep private services opt-in and fail explicitly when required dependencies are
missing. Do not replace existing ingress mappings, reset persistent state, run
migrations or activate unrelated changes as a side effect of a rebuild. A missing
dependency is a reason to stop and consult the operator, not silently drop it.

Keep credentials out of Git and Nix values. An external checkout is not necessarily
pinned by this lock file, and evaluated service configuration still enters the
Nix store; those are separate reproducibility and confidentiality considerations.
