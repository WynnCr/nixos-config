{ lib, pkgs, ... }:

{
  # niri config: read-only, edit dotfiles/niri/config.kdl in this flake.
  xdg.configFile."niri/config.kdl".source = ../dotfiles/niri/config.kdl;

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
