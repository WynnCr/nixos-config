{ config, pkgs, ... }:

let
  link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/${path}";
in
{
  programs.zed-editor = {
    enable = true;
    package = pkgs.zed-editor;

    # Language servers Zed should find without downloading them.
    extraPackages = with pkgs; [
      nil
      nixfmt
      gopls
      rust-analyzer
      clang-tools
      zls
    ];
    # No userSettings / userKeymaps here on purpose: see dotfiles/zed/, linked live.
  };

  xdg.configFile."zed/settings.json".source = link "dotfiles/zed/settings.json";
  xdg.configFile."zed/keymap.json".source = link "dotfiles/zed/keymap.json";
}
