{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  home.packages =
    [
      # ── Your apps (all prebuilt: Helium tarball, Sonora from Cachix, Motrix AppImage) ──
      inputs.helium.packages.${system}.helium
      inputs.sonora.packages.${system}.default
      inputs.luciole.packages.${system}.default # from the noctalia Cachix
    ]
    ++ (with pkgs; [
      motrix
      nautilus

      # ── Needed by niri / Dux Shell ──
      xwayland-satellite # X11 apps under niri
      wl-clipboard
      brightnessctl
      playerctl
      adwaita-icon-theme
      gnome-themes-extra

      # ── Everyday apps ──
      loupe # images
      papers # PDFs
      mpv
      file-roller
      seahorse

      # ── Terminal tools ──
      btop
      fastfetch
      ripgrep
      fd
      jq
      p7zip
      lazygit
      gh
    ]);
}
