# NomadOS

A NixOS flake configuration for multiple machines, built with [flake-parts](https://flake.parts/) and [import-tree](https://github.com/vic/import-tree) using the **dendritic pattern**: every `.nix` file under `modules/` is a self-contained flake-parts module that is auto-discovered and imported — there is no central list of imports to maintain by hand.

## Machines

- **`desktop`** (x86_64-linux) — Desktop with NVIDIA GPU, user `mike`
- **`thinkpad`** (x86_64-linux) — ThinkPad laptop with Intel GPU, LUKS encryption, user `mike`
- **`vm`** (aarch64-linux) — ARM VM for testing, user `mikey`

Window manager is [Umbriel](https://github.com/noctalia-dev/umbriel) (Wayland compositor) with [noctalia](https://github.com/noctalia-dev/noctalia) as the shell/bar and `noctalia-greeter` as the display manager.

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
- **`flake.nixosConfigurations.<name>`** — a full machine, assembled from the modules above

Because every file is independently importable and namespaced under `flake.*`, features stay decoupled: `modules/features/umbriel.nix` knows nothing about `modules/hosts/desktop/default.nix`, it just registers `flake.nixosModules.umbriel`. Hosts then compose whichever named modules they need via `self.nixosModules.*` / `self.homeModules.*`.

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
  hosts/
    desktop/default.nix            # -> flake.nixosConfigurations.desktop
    thinkpad/default.nix           # -> flake.nixosConfigurations.thinkpad
    vm/default.nix                 # -> flake.nixosConfigurations.vm
hosts/<machine>/
  configuration.nix                # per-machine system config (hardware, drivers, networking)
  hardware-configuration.nix       # auto-generated, do not edit manually
wallpapers/                        # wallpapers referenced by noctalia config
```

Each host under `modules/hosts/<machine>/default.nix` builds its `nixosConfigurations.<machine>` by importing the low-level `hosts/<machine>/configuration.nix` plus whichever `self.nixosModules.*` features it needs, and wires up its Home Manager user via `self.homeModules.common`.

## Adding a new feature

Drop a new file anywhere under `modules/` (e.g. `modules/features/foo.nix`) that sets `flake.nixosModules.foo = { ... }: { ... };`. It's picked up automatically — no other file needs to change. Reference it from a host's module list (`self.nixosModules.foo`) to enable it on that machine.

## Build commands

```bash
sudo nixos-rebuild switch --flake .#desktop
sudo nixos-rebuild switch --flake .#thinkpad
sudo nixos-rebuild switch --flake .#vm
```

Update flake inputs:

```bash
nix flake update
```

Format Nix files (nixfmt-rfc-style):

```bash
nixfmt <file.nix>
```

## Rex on desktop

Desktop runs the Rex login server through Tailscale Serve (HTTPS on port 443).
Only the Tailscale identity `mkirl@github` may connect, as the local `mike`
account. No anonymous listener or public firewall port is enabled.

Apply the configuration from this directory (`path:.` includes new, untracked
module files too):

```bash
sudo nixos-rebuild switch --flake path:.#desktop
systemctl status rex-login-server rex-tailscale-serve
```

On another device signed in to Tailscale as the same user, use Rex's **Add Remote
Host…** with `https://desktop.taila6157.ts.net`, or test with the CLI:

```bash
rex -S https://desktop.taila6157.ts.net ls
```

The Rex module manages the Tailscale Serve mapping; do not configure a second
mapping on port 443. If startup fails, check:

```bash
journalctl -u rex-login-server -u rex-tailscale-serve -b
```

Rex is currently a preview release, pinned in `flake.lock`. Update only Rex with
`nix flake update rex`, then rebuild.

## Rivet on desktop

Only desktop opts into `self.nixosModules.rivet`. The reusable feature enables
Rivet and imports the private NixOS module from the absolute **string** supplied
in the host's `specialArgs.rivetModulePath`, currently
`/home/mike/Kaizen/rivet/infrastructure/nixos/rivet.nix`. Other hosts do not need
the private checkout. No private flake input, source, or credentials are committed
to NomadOS; `flake.lock` is unchanged by this integration.
The private checkout is not pinned by the public lock file: edits to its module
take effect on the next desktop build, so review those separately.

The checkout must be present and readable by the evaluator on desktop. Because
it is outside the public flake, desktop builds require `--impure`. A missing
module (including pure evaluation hiding it) fails the build explicitly; it
never silently disables Rivet or PostgreSQL. Restore the checkout at the host's
configured path before rebuilding. This intentionally means a public-only clone
cannot build desktop, but other hosts remain independently evaluable.

Build and review before switching (`path:.` also includes untracked modules):

```bash
nix build --impure --no-update-lock-file --out-link /tmp/opencode/nomados-desktop-rivet \
  'path:.#nixosConfigurations.desktop.config.system.build.toplevel'
```

After approval, subsequent desktop rebuilds use:

```bash
sudo nixos-rebuild switch --impure --flake path:.#desktop
```

The private module retains PostgreSQL 17, the existing `rivet` database and peer
authentication, and the user service running `~/.local/bin/rivet serve`. The
binary remains separately installed; rebuilds neither build it nor run database
migrations. The existing PostgreSQL data directory and
`${XDG_STATE_HOME:-$HOME/.local/state}/rivet` queue are reused, not reset or moved.
This integration does not enable Git collection or change login lingering: the
user service follows the existing user-manager lifecycle. Keep collector opt-in
files and credentials outside this repository and the Nix store. Although the
checkout is not vendored, evaluated service settings and generated units enter
the Nix store, so never put secrets directly in Nix values.

## Gyro-M on desktop

Strata's terminal release is installed separately in `~/.local/share/strata`,
with model files and prepared packs in `~/.local/share/strata/data`. The saved
`gyro-m` preset uses Qwen3.8-Flash-Next Gyro-M, 32K context, one request at a
time, CPU image reading, and localhost-only access. It is not a boot service.

```bash
~/.local/bin/strata launch --preset gyro-m --yes --no-tui
~/.local/bin/strata launch --status
~/.local/bin/strata monitor --url http://127.0.0.1:8080
~/.local/bin/strata launch --stop --preset gyro-m
```

The browser interface is at `http://127.0.0.1:8080`; OpenAI-compatible clients
use `http://127.0.0.1:8080/v1`.

On NixOS, `~/.local/bin/strata` points to
`~/.local/share/strata/strata-nixos`, a wrapper that adds
`/run/opengl-driver/lib` to `LD_LIBRARY_PATH` before invoking the bundled
terminal. Without it, CUDA cannot find `libcuda.so.1` and may misleadingly
report an insufficient driver version. Rerunning the upstream installer may
replace this symlink; restore it with:

```bash
ln -sfn "$HOME/.local/share/strata/strata-nixos" "$HOME/.local/bin/strata"
```

Follow the engine log with:

```bash
tail -f ~/.local/state/strata/launch/gyro-m.engine.log
```
