# vapenyk dotfiles

## CachyOS with Plasma

The CachyOS setup lives in [`dotfiles/`](dotfiles). `link/` holds files linked into your home directory. `copy/` holds starter configs that can be edited locally. Dots links the [`pkg` executable](dotfiles/link/.local/bin/pkg) to `~/.local/bin/pkg` and the [package configuration](dotfiles/link/.config/pkg) to files under `~/.config/pkg`.

If you used the older Hyprland setup, move its `~/.config/pkg` aside before applying this setup. Dots links individual files, so old package lists and sync hooks would otherwise still be present. If dots reports a conflict for the existing `pkg` executable or another dotfile, review it at the prompt.

Clone the repository and run the setup script:

```bash
git clone https://github.com/vapenyk/.dotfiles.git
cd .dotfiles
./setup.sh
```

`setup.sh` installs `git` and `python`, applies the dotfiles with `dots`, then syncs the `base`, `apps`, `flatpak`, `audio`, `virtualization`, and `ollama` groups.

The linked Zsh config adds `~/.local/bin` to `PATH` in new Zsh sessions. After a successful sync, the selected groups' hooks configure the login shell and Ollama.

Run `pkg sync --strict-hooks docker` to install Docker and enable its service. To also grant your account access to the Docker socket, run `DOCKER_ADD_USER_TO_GROUP=1 pkg sync --strict-hooks docker` and sign in again. The Docker group grants root-level access through the socket.

## Package providers

`pkg sync` prepares only the providers needed by the selected groups. It installs `paru` from the configured pacman repositories when available and builds it from the AUR otherwise. When Flatpak is missing, `pkg` installs it with pacman. It also ensures the per-user Flathub remote exists, including when Flatpak is already installed.

The `apps` group lists Mise tools in [`apps.toml`](dotfiles/link/.config/pkg/packages/apps.toml). During sync, `mise use --global` installs and activates them through the user's global Mise config. If an older checkout left a dangling `~/.config/mise/config.toml` symlink to the former repo file, remove the dangling link before syncing. Pkg uses an existing `mise` executable when available. Otherwise it installs the package with pacman or uses the [official mise installer](https://mise.jdx.dev/installing-mise.html#install-script-mise-run) to place the executable in `~/.local/bin` if the package is unavailable.

The [provider configuration](dotfiles/link/.config/pkg/backends.toml) defines the installation, removal, and discovery commands. The files in [`packages/`](dotfiles/link/.config/pkg/packages) declare what to install.

## Reference

- [pkg](dotfiles/link/.local/bin/README.md)
- [dots](dotfiles/README.md)

## License

[MIT](LICENSE.md). Dots was inspired by [zacoons/dots](https://codeberg.org/zacoons/dots).
