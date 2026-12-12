# AK's NixOS: niri + Dux Shell

One flake: system (`hosts/nixos`) and user (`home/`, via Home Manager).

| Piece | Where it comes from |
|---|---|
| niri, Dux Shell 2.1.2, Dux Greeter | nixpkgs unstable (Hydra builds, downloads from cache.nixos.org) |
| Polkit agent | Dux Shell's built-in one. Nothing else autostarts a polkit agent |
| Ghostty (default terminal), Zed, Nautilus, Luciole, Motrix, Neovim | nixpkgs unstable (Motrix is the upstream AppImage, wrapped) |
| Helium | `amaanq/helium-flake`: upstream release tarball, only patched |
| Sonora | `sonorahq/sonora/stable`, downloaded from `sonora.cachix.org` |
| Luciole | `noctalia-dev/luciole/cachix` branch, downloaded from `noctalia.cachix.org` |
| Cursor | Bibata Modern Ice, 24 px |
| Fonts | Maple Mono NF (terminals and editors), Inter + Material Symbols (shell) |
| Neovim | syahi (`dotfiles/nvim`), LSPs and tools from nixpkgs |

## Install

```sh
# 1. put this folder at ~/nixos-config, then make it a git repo (flakes only see tracked files)
cd ~/nixos-config && git init && git add -A

# 2. build and switch. --accept-flake-config trusts the Sonora and Noctalia caches, which is the only
#    way they download instead of compiling
sudo nixos-rebuild switch --flake .#nixos --accept-flake-config

# 3. reboot. Dux Greeter appears, log into the niri session
```

The first evaluation is slow (a few minutes) because Sonora's flake fetches its Rust git
dependencies at eval time. That is a download, not a compile. Later rebuilds reuse it.

After the first build, `rebuild` and `update` are shell aliases.

## First login

- Dux Shell starts by itself (`dms.service`). Super+Space is the launcher, Super+Shift+/ lists keys.
- Keybinds are seeded once into `~/.config/niri/dms/binds.kdl`. Extra ones: Mod+B Helium,
  Mod+E Luciole, Mod+Shift+Enter Nautilus, Mod+Z Zed, Mod+Shift+M Sonora, Mod+Shift+D Motrix.
- Monitor scale and layout: Dux Shell settings (it writes `dms/outputs.kdl`).
- If anything misbehaves: `dms doctor -v`.
- Ghostty prints a theme warning until Dux Shell generates its first colour theme. Pick a wallpaper.

## Live-edited configs

These are symlinks into `~/nixos-config/dotfiles`, so an edit applies immediately and no rebuild is
needed: niri (`config.kdl`), Ghostty, starship, Zed (`settings.json`, `keymap.json`) and syahi
(`~/.config/nvim`). Everything else is declarative and needs `rebuild`. The repo must live at
`~/nixos-config` for the links to resolve.

Updates arrive as `.patch` files: `git apply x.patch && rebuild`.

## Shell: fish + starship

fish is the login shell (`programs.fish.enable` plus `users.users.amrit.shell`). Vi key bindings with
`jk` to leave insert mode, abbreviations (`gs`, `gc`, `nb`, ...), autopair, desktop notifications for long
commands, zoxide (`cd` jumps by frecency), fzf (Ctrl-R, Ctrl-T, Alt-C), eza, bat and direnv.
The starship prompt (`home/starship.nix`) uses only named ANSI colours, so it follows the colour theme
Dux Shell generates for Ghostty. Language segments (C, C++, Go, Rust, Zig, Node, Lua, Python) appear on the
right, only inside projects that use them. Glyphs need Maple Mono NF, which Ghostty already uses.
You need to log out and back in once for the new login shell to apply.

## Neovim (syahi)

Copied to `~/.config/nvim` once, only if that folder does not exist. It stays writable because
syahi writes its own lockfile and `:LangAdd` files. To reset: delete `~/.config/nvim` and rebuild.
The first `nvim` launch clones the plugins. Run `:checkhealth ak`.

Your GitHub repo `WynnCr/syahi-nvim` is behind the zip you gave me (no `lsp/` folder, older
`ui/messages.lua`), so this flake ships the zip contents. Push those when you can.

## Things to change

- `home/shell.nix`: set your git `user.name` / `user.email`.
- Rust uses nixpkgs `rustc`/`cargo`/`rust-analyzer`. Switch to rustup if you want per-project toolchains.
- Zig and ZLS come from the same nixpkgs release, so their versions match.
