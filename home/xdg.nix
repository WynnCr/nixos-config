{ lib, ... }:

let
  cine = "io.github.diegopvlk.Cine.desktop";

  videoTypes = [
    "video/mp4"
    "video/x-matroska"
    "video/webm"
    "video/quicktime"
    "video/x-msvideo"
    "video/mpeg"
    "video/ogg"
    "video/x-flv"
    "video/x-m4v"
    "video/mp2t"
    "video/3gpp"
    "video/x-ms-wmv"
    "application/x-matroska"
  ];
in
{
  # `xdg-terminal-exec` (used by Luciole, Dux Shell, ...) opens Ghostty.
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "org.gnome.Nautilus.desktop";
      "text/html" = "helium.desktop";
      "x-scheme-handler/http" = "helium.desktop";
      "x-scheme-handler/https" = "helium.desktop";
      "x-scheme-handler/about" = "helium.desktop";
      "x-scheme-handler/unknown" = "helium.desktop";
      "application/pdf" = "org.gnome.Papers.desktop";
      "image/png" = "org.gnome.Loupe.desktop";
      "image/jpeg" = "org.gnome.Loupe.desktop";
      "image/webp" = "org.gnome.Loupe.desktop";
      "audio/mpeg" = "sonora.desktop";
      "audio/flac" = "sonora.desktop";
      "text/plain" = "dev.zed.Zed.desktop";
      "x-scheme-handler/magnet" = "motrix.desktop";
    }
    // lib.genAttrs videoTypes (_: cine); # Cine opens all video
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
}
