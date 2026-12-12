{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Points at the real file in ~/nixos-config, so edits apply without a rebuild.
  link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/${path}";
in
{
  # niri reloads this file by itself when it changes.
  xdg.configFile."niri/config.kdl".source = link "dotfiles/niri/config.kdl";

  # Cursor: Bibata Modern Ice for GTK, X11/Xwayland and niri.
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # Dux Shell writes dms/*.kdl itself (colours, layout, outputs, ...). Binds are seeded once,
  # as a writable file, so its keybind editor keeps working.
  home.activation.seedDmsBinds = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="$HOME/.config/niri/dms/binds.kdl"
    if [ ! -e "$dst" ]; then
      run mkdir -p "$HOME/.config/niri/dms"
      run install -m 0644 ${../dotfiles/niri/dms-binds.kdl} "$dst"
    fi
  '';
}
