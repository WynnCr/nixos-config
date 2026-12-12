{ pkgs, ... }:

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

    # Zed can still edit settings.json and keymap.json. Keys declared below are
    # re-applied on every rebuild; anything else you change inside Zed is kept.
    userSettings = {
      vim_mode = true;
      relative_line_numbers = true;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      auto_update = false; # Nix updates it
      buffer_font_family = "Maple Mono NF";
      buffer_font_size = 14;
      ui_font_family = "Inter";
      ui_font_size = 15;
      terminal = {
        font_family = "Maple Mono NF";
        shell.program = "fish";
      };
      format_on_save = "on";
      tab_size = 4;
      languages = {
        Go = {
          hard_tabs = true;
          formatter.external = {
            command = "goimports";
          };
        };
        Nix = {
          tab_size = 2;
          formatter.external = {
            command = "nixfmt";
          };
        };
      };
      lsp.rust-analyzer.initialization_options.check.command = "clippy";
    };

    # Space leader and jk/jj to leave insert mode, like syahi.
    userKeymaps = [
      {
        context = "vim_mode == insert";
        bindings = {
          "j k" = "vim::NormalBefore";
          "j j" = "vim::NormalBefore";
        };
      }
      {
        context = "VimControl && !menu && vim_mode != insert";
        bindings = {
          "space f f" = "file_finder::Toggle";
          "space space" = "file_finder::Toggle";
          "space f g" = "pane::DeploySearch";
          "space e" = "project_panel::ToggleFocus";
          "space b b" = "tab_switcher::Toggle";
          "space b d" = "pane::CloseActiveItem";
          "space s s" = "outline::Toggle";
          "space s S" = "project_symbols::Toggle";
          "space c a" = "editor::ToggleCodeActions";
          "space c r" = "editor::Rename";
          "space c f" = "editor::Format";
          "space x x" = "diagnostics::Deploy";
          "space g g" = "git_panel::ToggleFocus";
          "space t" = "terminal_panel::ToggleFocus";
          "g d" = "editor::GoToDefinition";
          "g r" = "editor::FindAllReferences";
          "g i" = "editor::GoToImplementation";
          "g y" = "editor::GoToTypeDefinition";
          "shift-k" = "editor::Hover";
          "[ d" = "editor::GoToPreviousDiagnostic";
          "] d" = "editor::GoToDiagnostic";
        };
      }
    ];
  };
}
