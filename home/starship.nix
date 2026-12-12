{ ... }:

let
  # Nix strings have no \u escape, so decode the Nerd Font code points through JSON.
  u = code: builtins.fromJSON ''"\u${code}"'';
in
{
  programs.starship = {
    enable = true;
    enableFishIntegration = true;

    # Only the 16 named ANSI colours are used, so the prompt follows whatever colour theme
    # Dux Shell generates for Ghostty from your wallpaper. Glyphs need Maple Mono NF.
    settings = {
      add_newline = true;
      command_timeout = 500;

      format = builtins.concatStringsSep "" [
        "$username"
        "$hostname"
        "$directory"
        "$git_branch"
        "$git_commit"
        "$git_state"
        "$git_status"
        "$nix_shell"
        "$direnv"
        "$line_break"
        "$character"
      ];

      # Languages, build time and exit status sit on the right so the left stays short.
      right_format = builtins.concatStringsSep "" [
        "$status"
        "$cmd_duration"
        "$jobs"
        "$c"
        "$cpp"
        "$golang"
        "$rust"
        "$zig"
        "$nodejs"
        "$lua"
        "$python"
      ];

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
        vimcmd_symbol = "[❮](bold green)";
        vimcmd_replace_one_symbol = "[❮](bold purple)";
        vimcmd_replace_symbol = "[❮](bold purple)";
        vimcmd_visual_symbol = "[❮](bold yellow)";
      };

      username = {
        format = "[$user]($style) ";
        style_user = "bold yellow";
        style_root = "bold red";
        show_always = false; # only over SSH or as root
      };

      hostname = {
        ssh_only = true;
        format = "[@$hostname]($style) ";
        style = "bold yellow";
      };

      directory = {
        style = "bold blue";
        format = "[$path]($style)[$read_only]($read_only_style) ";
        truncation_length = 3;
        truncation_symbol = "…/";
        truncate_to_repo = true;
        read_only = " ${u "f023"}";
        home_symbol = "~";
        substitutions = {
          "Documents" = "${u "f15c"} ";
          "Downloads" = "${u "f019"} ";
          "projects" = "${u "f121"} ";
          "Pictures" = "${u "f03e"} ";
          "Music" = "${u "f001"} ";
        };
      };

      git_branch = {
        symbol = "${u "e0a0"} ";
        format = "[$symbol$branch(:$remote_branch)]($style) ";
        style = "bold purple";
        truncation_length = 32;
        truncation_symbol = "…";
      };

      git_commit = {
        commit_hash_length = 7;
        tag_symbol = " ${u "f02b"} ";
        format = "[\\($hash$tag\\)]($style) ";
        style = "green";
        only_detached = true;
      };

      git_state = {
        format = "[\\($state( $progress_current/$progress_total)\\)]($style) ";
        style = "bold yellow";
      };

      git_status = {
        format = "([$all_status$ahead_behind]($style) )";
        style = "bold red";
        conflicted = "=";
        ahead = "⇡\${count}";
        behind = "⇣\${count}";
        diverged = "⇕⇡\${ahead_count}⇣\${behind_count}";
        untracked = "?\${count}";
        stashed = "\\$\${count}";
        modified = "!\${count}";
        staged = "+\${count}";
        renamed = "»\${count}";
        deleted = "✘\${count}";
      };

      nix_shell = {
        symbol = "${u "f313"} ";
        format = "[$symbol$state( \\($name\\))]($style) ";
        impure_msg = "";
        pure_msg = "pure";
        unknown_msg = "";
        style = "bold cyan";
      };

      direnv = {
        disabled = false;
        format = "[$symbol$loaded/$allowed]($style) ";
        symbol = "${u "f0ad"} ";
        style = "bold yellow";
        allowed_msg = "";
        not_allowed_msg = "blocked";
        denied_msg = "denied";
        loaded_msg = "";
        unloaded_msg = "off";
      };

      cmd_duration = {
        min_time = 3000;
        format = "[${u "f252"} $duration]($style) ";
        style = "yellow";
      };

      status = {
        disabled = false;
        format = "[$symbol$status]($style) ";
        symbol = "✘ ";
        style = "bold red";
      };

      jobs = {
        symbol = "${u "f013"} ";
        format = "[$symbol$number]($style) ";
        style = "bold blue";
      };

      # AK's languages. Each only shows inside a project that uses it.
      c = {
        disabled = false;
        symbol = "${u "e61e"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold blue";
      };
      cpp = {
        disabled = false;
        symbol = "${u "e61d"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold blue";
      };
      golang = {
        symbol = "${u "e627"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold cyan";
      };
      rust = {
        symbol = "${u "e7a8"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold red";
      };
      zig = {
        symbol = "${u "e6a9"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold yellow";
      };
      nodejs = {
        symbol = "${u "e718"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold green";
      };
      lua = {
        symbol = "${u "e620"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold blue";
      };
      python = {
        symbol = "${u "e73c"} ";
        format = "[$symbol($version)]($style) ";
        style = "bold yellow";
      };
    };
  };
}
