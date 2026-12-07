# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Also follow the security invariants and live-action approval boundary in
`AGENTS.md`. This flake does not deploy an autonomous agent runtime.
Follow `docs/privacy.md` for repository-wide publication rules. Live inventory,
actual evidence, identities and private paths belong outside the public checkout.

## What This Is

NomadOS exports reusable NixOS/Home Manager modules. Personal hosts and identities
are composed in a separate private flake outside this checkout; see
`docs/module-layout.md`. Both flakes retain dendritic flake-parts/import-tree
discovery. Desktop modules support Umbriel, noctalia and noctalia-greeter.

The flake is organized using the **dendritic pattern**: `flake.nix` calls `import-tree` over `modules/` instead of listing imports by hand, so every `.nix` file under `modules/` is auto-discovered and imported as its own flake-parts module. See `README.md` for a full explanation of the pattern and directory layout.

## Build Commands

Public check: `nix flake check --offline --no-build --no-update-lock-file`.
Host outputs/builds now belong to the private flake, not this public root.
Follow the build-first procedure and host dependency caveats in `README.md`.
Consult private operator notes for external checkout/impurity requirements.
Never omit a required service module to make an evaluation succeed. A system
switch requires explicit approval; documentation examples are not authorization.

Update flake inputs:

```bash
nix flake update
```

Format Nix files (the repo uses nixfmt-rfc-style):

```bash
nixfmt <file.nix>
```

## Architecture

The public flake exports `nixosModules.*` and `homeModules.common`, with no
personal `nixosConfigurations`. Private dendritic host files assemble machines
from public modules plus private hardware/accounts/service settings. Never add
fallback private hosts or silently omit required external modules.

### Flake Inputs

- `nixpkgs` (nixos-unstable)
- `flake-parts` / `import-tree` - drive the dendritic module structure (see below)
- `home-manager` - per-user package/config management
- `umbriel` - official Umbriel flake (Wayland compositor and XDG portal)
- `ghostty` - terminal package input available to private host composition
- `noctalia` / `noctalia-greeter` - shell/bar and display manager

### Directory Layout

- `flake.nix` - `mkFlake { inherit inputs; } (import-tree ./modules)`; no manual import list
- `modules/parts.nix` - flake-parts `systems` declaration
- `modules/features/` - one file per reusable NixOS feature, each exposing `flake.nixosModules.<name>`:
  - `dev.nix` - Enables nix-ld (for Mason/dynamic binary compatibility)
  - `distrobox.nix` - Podman with Docker compat
  - `fonts.nix` - Nerd Fonts
  - `home-manager.nix` - wires up the Home Manager NixOS module
  - `umbriel.nix` - Umbriel compositor + caps-to-escape remap
  - `noctalia.nix` / `noctalia-greeter.nix` - noctalia shell and greeter
- `modules/home/common.nix` - shared Home Manager config exposed as `flake.homeModules.common` (shell, editor, dev tools, desktop entries, GTK/cursor theming), imported by all machines
- Private flake: dendritic `modules/hosts/*`, ordinary `hosts/*` and private Home Manager identity settings; generated hardware is preserved byte-for-byte
- `wallpapers/` - wallpapers referenced by noctalia config

### Key Patterns

- New public features are exported by dendritic discovery; a private host imports `inputs.nomados.nixosModules.<name>` and enables it explicitly where applicable
- Host feature selections and deployment-specific inference/private application modules belong in the private flake
- JetBrains IDEs and Discord use custom desktop entries with Wayland-specific flags (`-Dawt.toolkit.name=WLToolkit`, `--ozone-platform=wayland`)
- The shell is Fish across all machines, with direnv + nix-direnv, zoxide, and starship enabled
- Zed is the configured text editor (x86_64 hosts only)
