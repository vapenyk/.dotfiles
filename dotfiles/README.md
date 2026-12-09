# dots

`dots` lays out files described by a TOML configuration. It creates symlinks, seeds editable copies, and mirrors managed files. It requires Python 3.11 or newer.

In this checkout, [dots.toml](dots.toml) maps `link/` and `copy/` to your home directory. For example, `link/.zshrc` becomes a symlink at `~/.zshrc`, while `copy/.config/git/config` seeds an editable file at `~/.config/git/config`.

## Groups and modes

Each `[groups.NAME]` table sets a source directory, target directory, and mode. Paths within the source directory are relative to the target.

| Mode | Behavior |
| --- | --- |
| `link` | Creates symlinks into the checkout. Editing a linked file edits the source. |
| `seed` | Copies a starter file and records its initial contents. If both the local copy and the source change, dots can show a diff and offer a three-way merge. |
| `mirror` | Copies the source to the target and offers to replace a differing destination. |

`target` and `mode` are required. `source` defaults to the group name. Optional keys are `description`, `default`, `sudo`, `hosts`, and `exclude`. Excluding a directory also excludes its contents. Set `default = false` to require naming the group before applying it.

## Commands

Run the executable as `./dotfiles/dots` from the repository root.

| Command | Purpose |
| --- | --- |
| `dots list` | Show the active configuration and its groups. |
| `dots check [GROUP ...]` | Show pending differences without applying them. Pending changes or errors produce a nonzero exit code. |
| `dots apply [GROUP ...]` | Create links and copies and review conflicts. |
| `dots delete [GROUP ...]` | Remove managed links and matching mirror copies within the home directory. Seeded files stay in place. |
| `dots init` | Write a starter configuration. |

Without group arguments, the commands that act on groups select their default groups. `[aliases]` defines named group selections. Calling an alias directly applies those groups, and the same alias can be passed to `check` or `delete`.

For a different configuration, pass `-c FILE` or set `DOTS_CONFIG`. Otherwise dots looks beside the executable and one directory up.

## Conflicts and backups

Dots asks how to resolve a differing file in an interactive session. In a noninteractive run it skips conflicts that need input. This checkout stores replaced files under `~/.local/state/cachyos-laptop/dots/backups/` and prior seed contents under `~/.local/state/cachyos-laptop/dots/`.

`[settings]` accepts `backup_dir`, `state_dir`, `difftool`, `ignore`, and `prune`. `[hosts.NAME].exclude` excludes individual paths using `group/path` patterns for a hostname.

## Hooks and sandboxing

A `[[hook]]` can specify `match`, `run`, and an optional `group`. Dots runs the command after `apply` changes a matching destination. Hook paths are relative to the group's target.

`DOTS_HOME`, `DOTS_SYSTEM_ROOT`, and `DOTS_HOST` override the home directory, system root, and hostname for testing. Use a temporary home to inspect how a profile lays out its files.

The [pkg reference](link/.local/bin/README.md) sits beside its executable in the checkout. The link group excludes that README from the home directory.
