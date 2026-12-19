<div align="center">

<img src="https://brand.nixos.org/logos/nixos-logomark-white-flat-recommended.svg" alt="NixOS" width="120">

**inerM config: minimal yet functional**

<img src="https://img.shields.io/badge/DENDRITIC-NIX-333333?style=for-the-badge&logo=nixos&logoColor=f25623&labelColor=181818" alt="Dendritic Nix">
<img src="https://img.shields.io/badge/WRAPPED-APPS-333333?style=for-the-badge&logo=nixos&logoColor=f25623&labelColor=181818" alt="Wrapped Apps">
<img src="https://img.shields.io/badge/LICENSE-MIT-333333?style=for-the-badge&logo=data:image/svg%2bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgc3Ryb2tlPSIjZjI1NjIzIiBzdHJva2Utd2lkdGg9IjIiIHN0cm9rZS1saW5lY2FwPSJyb3VuZCI+PGNpcmNsZSBjeD0iMTIiIGN5PSIxMiIgcj0iOS41Ii8+PHBhdGggZD0iTTE1LjIgOS4yYTQuMiA0LjIgMCAxIDAgMCA1LjYiLz48L3N2Zz4=&labelColor=181818" alt="License MIT">

A dendritic NixOS configuration with Tack-pinned sources and a tmpfs root.

<img src="screenshots/s2.png" alt="screnshots" width="720">
  
</div>

---


`packages.environment` starts configured Fish with its runtime tools and Helix as `$EDITOR`. `packages.terminal` opens configured Kitty running that environment. `packages.kitty` opens the standalone Kitty wrapper, which also supplies the Yazi file chooser. `packages.desktop` is Niri/Umbriel with the terminal, editor, Quickshell and wallpaper wired in. From an existing session, `nix run -f . packages.desktop -- validate` checks the compositor configuration.

| Entry point | Contents |
| --- | --- |
| `packages` | `desktop`, `environment`, `fastfetch`, `fish`, `helium` (x86_64), `helix`, `jjui`, `jujutsu`, `kitty`, `nh`, `nightmode`, `niri`, `qalc`, `quickshell`, `tack`, `terminal`, `yazi` |
| `devShells` | `default`, `nixos`, `phone`, `python`, `rust` |
| `nixosConfigurations.potato` | BIOS/GRUB Intel host, Niri, Ly, preservation, SOPS, and the app and service groups |
| `wrappersModules` | Local Helix, Kitty, Umbriel and jjui wrapper definitions |

```sh
nix-shell default.nix -A devShells.rust
nix develop -f . devShells.phone
nix eval --json -f . --argstr system aarch64-linux packages --apply builtins.attrNames
```

## Build potato

Start with a build from the experiment directory. This creates `result` and leaves the running system and boot menu alone.

```sh
nix build -f . nixosConfigurations.potato.config.system.build.toplevel
```

On the matching machine, `test` activates the built configuration for the current boot. `switch` also makes it the boot default. Run the one you intend.

```sh
sudo nixos-rebuild test --no-flake --file ./default.nix --attr nixosConfigurations.potato
sudo nixos-rebuild switch --no-flake --file ./default.nix --attr nixosConfigurations.potato
```
For easier access alises of sudo `nixos-rebuild switch, build, boot, test` and `nix run <target>` is also there accordingly
```sh
nrs
nrb
nb
nrt
nr <target>
```


The host keeps `system.stateVersion = "26.05"` and the original hardware and encrypted secret files. `/persist/sops/key.txt` supplies the existing age identity at activation. Building or trying a package does not require that key. Nix enables `nix-command` and points `<nixpkgs>` directly at the Tack pin. The system version label includes that pin's short revision.

## Dependencies

`.tack/pins.toml` declares the source URLs. `.tack/pins.lock.json` records the revisions and hashes, and `.tack/default.nix` is the resolver from Tack v2.0.0. `default.nix` imports the pinned source trees. It loads the upstream wrapper library directly and imports the preservation and sops-nix NixOS modules by path. The separate `wrappers-nixpkgs` pin preserves the library revision your wrappers originally used. Umbriel's `cachix` source is available for experiments. Niri is the configured compositor.

```sh
nix run -f . packages.tack -- tree
nix run -f . packages.tack -- look quickshell-config
nix run -f . packages.tack -- update quickshell-config
```

Use `update` with no pin name to refresh all inputs. Review the lock diff before rebuilding. To change the Tack CLI version itself, edit `shorturls.tack-release`, update both `tack-amd64` and `tack-arm64`, and run the new CLI's `init --resolver` when you want to refresh the vendored resolver. The two CLI pins are the checksummed upstream Linux release binaries.

## Add a package, app or service

Every regular `.nix` file in the project tree is an aspect. Discovery skips hidden names, names beginning with `_`, symbolic links and the root `default.nix`. Nested `default.nix` files are included. This also picks up local files before you add them to Git.

An example file named `packages/example.nix` could contain all three contributions below.

```nix
{ pkgs, ... }:
{
  packages.hello = pkgs.hello;

  nixosModules.app-hello = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.hello ];
  };

  nixosModules.trim-service = {
    services.fstrim.enable = true;
  };
}
```


## Host layout

| File | Responsibility |
| --- | --- |
| `hosts/potato/default.nix` | Composes the host and exports `hosts.potato` |
| `hosts/potato/_hw.nix`, `_boot.nix`, `_locale.nix` | Hardware, bootloader and locale, imported explicitly |
| `impermanence/fs.nix` | 2 GiB tmpfs root, ext4 mounted at `/persist`, `/persist/nix` bound at `/nix`, and swap by label |
| `impermanence/preservation.nix` | System and home directories that survive reboot, including `.nixos` and `Projects` |
| `OS/environment.nix` | Composes Niri, Kitty and the Fish environment |
| `OS/apps.nix`, `OS/services.nix` | Name-based selection of NixOS modules |
| `_lib/options.nix` | Declares the shared project options |

On the BIOS configuration `/boot` mounts the same ext4 device as `/persist` and GRUB copies the kernels. For a fresh installation, first mount the target filesystems and provide the intended hardware configuration and SOPS identity. With a NixOS installer that supports `--file` and `--attr`, run the following from the unpacked project.

```sh
sudo nixos-install --root /mnt --file ./default.nix --attr nixosConfigurations.potato --no-root-passwd
```

## Keybindings

| Keys | Action |
| :--- | :--- |
| <kbd>Mod</kbd> <kbd>Space</kbd> | App launcher |
| <kbd>Mod</kbd> <kbd>Alt</kbd> <kbd>Space</kbd> | File launcher |
| <kbd>Mod</kbd> <kbd>Shift</kbd> <kbd>V</kbd> | Clipboard history |
| <kbd>Mod</kbd> <kbd>.</kbd> | Emoji picker |
| <kbd>Mod</kbd> <kbd>Enter</kbd> | Terminal (`kitty`) |
| <kbd>Mod</kbd> <kbd>Q</kbd> | Close window |
| <kbd>Mod</kbd> <kbd>F</kbd> / <kbd>G</kbd> | Maximize column / Fullscreen |
| <kbd>Mod</kbd> <kbd>Shift</kbd> <kbd>F</kbd> | Toggle floating |
| <kbd>Mod</kbd> <kbd>Tab</kbd> | Overview |
| <kbd>Mod</kbd> <kbd>H J K L</kbd> | Focus (add <kbd>Shift</kbd> to move) |
| <kbd>Mod</kbd> <kbd>1</kbd>-<kbd>0</kbd> | Workspaces (add <kbd>Shift</kbd> to send window) |

More in `packages/Umbriel.nix`. Launcher modes are documented in the [quickshell config](https://codeberg.org/inerM/quickshell).

## Look

- **Palette**: inspired by [ryoku](https://ryoku.dev/), monochrome palette `OS/theme.nix`
- **GTK**: Monochrome
- **Font**: SF Pro
- **Cursor**: Bibata Modern Classic

## Quickshell

Most Quickshell rices mid, over-animated bloat shit to me, so I forked [voidarc's shell](https://git.voidarc.co.uk/voidarc/quickshell) (Hyprland only) to work on niri, with a multi-function launcher. Details in [inerM/quickshell](https://codeberg.org/inerM/quickshell).

---

## Thanks

- [Tack](https://github.com/manic-systems/tack) as teh flake replacement
- [A Dumb Human](https://git.voidarc.co.uk/voidarc/quickshell) for the original Quickshell config

## License

The configuration is [MIT licensed](LICENSE.txt). The bundled Tack resolver is licensed under [EUPL-1.2](.tack/LICENSE).


*mind the guide as its not fully to the point*
