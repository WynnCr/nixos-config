{ pkgs, ... }:

{
  programs.fish = {
    enable = true;

    shellInit = ''
      set -g fish_greeting # no greeting
    '';

    interactiveShellInit = ''
      # vi key bindings, with jk to leave insert mode like in syahi
      fish_vi_key_bindings
      bind -M insert -m default jk 'commandline -f repaint'
      set -g fish_cursor_default block
      set -g fish_cursor_insert line
      set -g fish_cursor_replace_one underscore
      set -g fish_cursor_visual block
    '';

    shellAliases = {
      vi = "nvim";
      vim = "nvim";
      ls = "eza --icons=auto --group-directories-first";
      ll = "eza -lah --icons=auto --group-directories-first --git";
      lt = "eza --tree --level=2 --icons=auto";
      cat = "bat --paging=never";
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos-config#nixos --accept-flake-config";
      update = "nix flake update --flake ~/nixos-config";
    };

    shellAbbrs = {
      g = "git";
      gs = "git status -sb";
      ga = "git add";
      gc = "git commit";
      gp = "git push";
      gl = "git log --oneline --graph --decorate -20";
      lg = "lazygit";
      nb = "nix build";
      nd = "nix develop";
      ns = "nix shell nixpkgs#";
    };

    plugins = [
      {
        name = "autopair";
        src = pkgs.fishPlugins.autopair.src;
      }
      {
        name = "done"; # desktop notification when a long command finishes
        src = pkgs.fishPlugins.done.src;
      }
    ];
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
    options = [ "--cmd cd" ]; # `cd foo` jumps by frecency, `cd -` still works
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true; # Ctrl-R history, Ctrl-T files, Alt-C dirs
  };

  programs.eza.enable = true;
  programs.bat.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      user.email = "299551964+WynnCr@users.noreply.github.com";
      # user.name = "...";
    };
  };
}
