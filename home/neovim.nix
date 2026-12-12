{ lib, pkgs, ... }:

{
  # syahi lives in ~/.config/nvim as a normal, writable directory: it keeps its own
  # nvim-pack-lock.json there and :LangAdd writes new files into lua/langs/.
  # It is copied from dotfiles/nvim once, only if ~/.config/nvim does not exist.
  home.activation.seedSyahi = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="$HOME/.config/nvim"
    if [ ! -e "$dst" ]; then
      run mkdir -p "$HOME/.config"
      run cp -r --no-preserve=mode,ownership ${../dotfiles/nvim} "$dst"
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
