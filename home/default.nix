{ ... }:

{
  imports = [
    ./packages.nix
    ./niri.nix
    ./ghostty.nix
    ./neovim.nix
    ./zed.nix
    ./zen.nix
    ./shell.nix
    ./starship.nix
    ./xdg.nix
  ];

  home = {
    username = "amrit";
    homeDirectory = "/home/amrit";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
