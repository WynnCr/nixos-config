{
  config,
  lib,
  pkgs,
  ...
}:

let
  repo = "${config.home.homeDirectory}/nixos-config";
in
{
  # syahi is edited in place: ~/.config/nvim is a symlink to dotfiles/nvim in this repo, so
  # changes (and nvim-pack-lock.json, :LangAdd files) land in git, with no copy and no rebuild.
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${repo}/dotfiles/nvim";

  # One-time migration from the old seeded copy: keep its lockfile, move the folder aside.
  home.activation.migrateSyahi = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    old="$HOME/.config/nvim"
    if [ -d "$old" ] && [ ! -L "$old" ]; then
      if [ -f "$old/nvim-pack-lock.json" ] && [ -d "${repo}/dotfiles/nvim" ]; then
        run cp -f "$old/nvim-pack-lock.json" "${repo}/dotfiles/nvim/nvim-pack-lock.json"
      fi
      run mv "$old" "$old.pre-symlink.$(date +%s)"
    fi
  '';

  home.packages = with pkgs; [
    neovim # 0.12.x, syahi needs >= 0.12

    # ── What syahi's README asks for ──
    git
    curl
    gnutar
    unzip
    gzip
    gcc # tree-sitter parsers
    tree-sitter
    ripgrep
    fd
    wl-clipboard
    nodejs
    lazygit

    # ── Toolchains ──
    gnumake
    cmake
    ninja
    pkg-config
    go
    zig
    rustc
    cargo

    # ── Language servers, formatters, linters, debuggers ──
    # Installed here so syahi finds them on PATH and never has to download from Mason
    # (Mason's generic binaries would only run thanks to nix-ld).
    clang-tools # clangd, clang-format, clang-tidy
    vscode-extensions.vadimcn.vscode-lldb.adapter # codelldb
    gdb
    gopls
    gofumpt
    gotools # goimports
    golangci-lint
    delve
    rust-analyzer
    clippy
    rustfmt
    zls
    lua-language-server
    stylua
    nil
    nixfmt
    tombi
    kdlfmt
    marksman
    mdx-language-server
    typos-lsp
    prettier
    vtsls
    astro-language-server
    vscode-langservers-extracted # json / html / css servers
    yaml-language-server
    yamlfmt
    bash-language-server
    shellcheck
    shfmt
  ];
}
