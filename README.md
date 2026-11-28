# agent-os

Global mise config (`~/.config/mise`) for WSL, Linux sandboxes and Apple Silicon Macs.

## Layout

| File | Loads | Contents |
|---|---|---|
| `config.toml` | always | agents (codex, claude, pi, avlt wrappers, `~/.pi` config), tools, CLI, git, shell activation, github.com login |
| `config.linux.toml` / `config.macos.toml` | automatically per OS (`auto_env`) | apt / brew packages, macOS defaults |
| `config.work.toml` | module `work` | leadforensics GHE host + login |
| `config.containers.toml` | module `containers` | podman for `mise oci run` (VM on macOS) |
| `miserc.local.toml` | this machine only (gitignored) | which modules to load |

Leave `work` off sandboxes so they never receive a work token.

## New machine

```sh
curl -fsSL https://mise.run | sh && export PATH="$HOME/.local/bin:$PATH"
mise exec doppler -- doppler login   # or: export DOPPLER_TOKEN=<service token for tools/gh[,ghe]>
mise bootstrap --adopt thehumanworks/agent-os --yes                    # sandbox
mise -E work bootstrap --adopt thehumanworks/agent-os --save-env --yes  # workstation
```

`--save-env` writes `env = ["work"]` to `miserc.local.toml`, so later runs need no `-E`.
If `~/.gitconfig` or other dotfiles already exist, add `--force-dotfiles` on the first run.
Doppler auth is only needed for the gh logins in the final `bootstrap` task; check it with
`mise bootstrap secrets status`.

## On-demand tools

A normal bootstrap or bare `mise install` leaves eight tools for first use:
`ast-grep`, `difftastic` (run `difft` or `git dft`), `just`, `kbtd`, `lazygit`,
`lightpanda`, `sd`, and `watchexec`. Existing installations are not removed.
Run `mise reshim` after editing lazy declarations by hand. A shim on PATH
doesn't mean the tool is installed; use `mise which difft` to check.

Use `mise install difftastic` to prepare one tool, or `mise install --include-lazy`
before going offline. The `oci` task runs the latter on the builder for full images;
do the same before a direct `mise oci build --include-global`. Reusing an existing
layout with `--image-dir` doesn't need host tool installs. `mise run drift` checks
required tools and bootstrap resources without counting unused lazy tools as drift.

## Dotfiles

`dotfiles/<app>/` holds everything ported from home-manager; `[dotfiles]` in `config.toml`
deploys it on `mise bootstrap` (or `mise dot apply`).

- Symlinked into this repo (only we write them): bash `rc.bash`, git, tmux, bat, uv,
  editorconfig, lazygit, neovim, pi `models.json`/`mcp.json`.
- Owned outright: `~/.bashrc` and `~/.bash_profile` (small stubs that load `rc.bash` and
  put mise's shims on PATH for `bash -lc`), and `~/.config/gh/config.yml` (copied).
- Merged into per-machine files (our keys enforced, app state stays local): Claude Code
  and pi settings, `~/.codex/config.toml`; pi `open-tui.json` is only seeded.
- A machine that keeps home-manager turns its entries off in a gitignored
  `config.local.toml`. Repeat each entry's `source` and `mode` next to
  `enabled = false`: `mise oci build --include-global` ignores `enabled` and otherwise
  looks for the file under `~/.dotfiles`.
- `mise oci` images only package whole-file entries, so every merged file also has a
  `create_if_missing` copy that seeds it.
- Neovim plugins install through `vim.pack` and are pinned in
  `dotfiles/nvim/nvim-pack-lock.json`; the `bootstrap:nvim` task pre-installs them and
  builds missing treesitter parsers one at a time with `-O1` to limit compiler memory use
  (needs a C compiler). To retry just this step, run `mise run bootstrap:nvim`.
- Kept out of this public repo: the work git identity (written from doppler by the work
  module's `ghe-identity` task) and the Docker MCP gateway URL.

## Day to day

```sh
mise bootstrap --update   # pull this repo, refresh packages, re-apply
mise run drift            # non-zero exit when the machine differs from the config
mise run oci -- -it -- bash   # rootless container of this setup (nix podman + bwrap; ~/oci.sh links here)
mise bootstrap unapply work   # remove a module's dotfiles after dropping it from miserc.local.toml
```

The `bootstrap` task runs last and runs every `bootstrap:*` task from the loaded modules.
Add a module step by defining `[tasks."bootstrap:<name>"]` in its file; keep it safe to rerun.
