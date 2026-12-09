# pkg

`pkg` manages package groups through configurable providers. Each group is a TOML file and can use several providers. During a sync, pkg prepares the selected providers, groups package names by provider, and checks the local package database before requesting installation. It normally submits one batch per provider. Python 3.11 or newer is required.

## Configuration

| Path | Purpose |
| --- | --- |
| `~/.config/pkg/backends.toml` | Provider commands |
| `~/.config/pkg/packages/*.toml` | Package groups. The filename is the group name. |
| `~/.config/pkg/scripts/` | Executable hooks and provider setup scripts |
| `~/.local/share/pkg/installed.toml` | Package history used by `list`, `diff`, and `prune` |

`PKG_CONFIG_DIR` and `PKG_DATA_DIR` override the configuration and state directories. The checkout supplies [provider definitions](../../.config/pkg/backends.toml) and [package groups](../../.config/pkg/packages) through dots.

A group can mix providers. Lower priorities are read first, with ties resolved by group name. Providers are processed in the order their tables appear in `backends.toml`.

```toml
[group]
display = "Audio"
description = "Audio tools and plugins"
priority = 40

[pacman]
packages = ["pipewire", "wireplumber"]

[paru]
packages = ["zl-equalizer-bin"]
```

## Commands

| Command | Purpose |
| --- | --- |
| `pkg groups` | Show group names, priorities, and providers. |
| `pkg status` | Check provider availability and count installed packages by group. |
| `pkg sync [GROUP ...]` | Install missing packages and run hooks for the selected groups. Omit group names to select them all. |
| `pkg sync --exclude GROUP` | Sync all groups except those named. |
| `pkg sync --strict-hooks [GROUP ...]` | Stop when a hook exits with an error. |
| `pkg sync --skip-errors [GROUP ...]` | Continue processing other providers after an installation failure and report a failing exit status at the end. |
| `pkg diff [GROUP ...]` | Compare declarations with the live inventory and report obsolete tracked entries on an unfiltered run. |
| `pkg list` | Show packages tracked in the state file. |
| `pkg prune` | Ask whether to remove each tracked package that is absent from all declarations. This command accepts no group filters. |
| `pkg init` | Write starter configuration and hook examples. `--force` replaces existing files. |

`sync`, `diff`, and `status` read the system inventory. After a provider returns successfully, `sync` checks that the requested packages actually appeared. The state file tracks packages installed by pkg for `list` and `prune`. Packages already present at sync time are left out of new state entries. State from older versions can contain entries for previously existing packages, so review their names at the prune prompt. Use `--strict-hooks` when configuration errors should make the whole sync fail.

## Providers

Add a `[backends.NAME]` table in `backends.toml` and a corresponding `[NAME]` package list in a group. Commands are argument arrays. Pkg appends package names to installation and removal commands.

| Key | Purpose |
| --- | --- |
| `description` | Label shown in `pkg status`. |
| `check_cmd` | Checks whether the provider is ready. |
| `install_self_try` | First setup command, with fallback on failure. |
| `install_self_script` | Executable setup script relative to `scripts/`. |
| `install_self` | Direct setup command when no earlier setup method succeeds or is configured. |
| `after_install_self` | Commands run after provider setup. |
| `list_installed` | Lists installed package names. |
| `list_strip_version` | Uses the first field when inventory lines contain a version. |
| `install_pkg`, `remove_pkg` | Commands for installing and removing packages. |
| `update_cmd` | Command run before installing missing packages. |
| `install_one_by_one` | Invokes the installation command once per package. |

In this checkout, the Paru provider checks for build tools and can bootstrap Paru through pacman or the AUR. The Flatpak provider uses the user installation, and its pre-sync hook ensures the user Flathub remote exists.

The Mise provider counts tools that are installed and configured globally. It activates tools with `mise use --global` and removes their global entries with `mise unuse --global`. Mise keeps installed versions still needed by tracked projects.

## Hooks

Hooks are executable shell files in the provider configuration's `scripts/` directory. Pkg passes `PKG_EVENT`, `PKG_CONFIG_DIR`, and `PKG_DATA_DIR` to each hook.

| Filename | When it runs |
| --- | --- |
| `preflight.sh` | Before any provider changes. A failure stops the sync. |
| `before-sync.sh` | Before preparing providers. |
| `before-PROVIDER.sh` | Before reading that provider's installed inventory. |
| `before-PACKAGE.sh`, `after-PACKAGE.sh` | Around installation of a missing package. The after hook requires a successful installation batch. |
| `after-PROVIDER.sh` | After the selected package batches have been processed. |
| `after-group-GROUP.sh` | After provider hooks, in group priority order, for each selected group whose package operations succeeded. It also runs when all packages in the group are already installed. |
| `after-sync.sh` | At the end. Pkg can also invoke it when a package installation fails, so use group hooks for configuration that requires successful installation. |

Write group hooks so they can run repeatedly. With `--skip-errors`, pkg skips the group hook if any of that group's providers failed. This checkout uses them to set the login shell and configure Docker and Ollama.
