{ pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.blip.nixosModules.default
  ];

  # ── Boot ────────────────────────────────────────────────────────────────
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # ── Nix ─────────────────────────────────────────────────────────────────
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # cache.nixos.org stays; these are for Sonora and Luciole (see flake.nix).
    extra-substituters = [
      "https://sonora.cachix.org"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nixpkgs.config.allowUnfree = true;

  # ── Networking / locale ─────────────────────────────────────────────────
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # niri reads the keymap from systemd-localed, which NixOS fills from here.
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # ── Desktop: niri + Dux Shell ───────────────────────────────────────────
  programs.niri.enable = true; # also makes Nautilus the portal file chooser
  programs.firefox.enable = true;

  # Dux Shell (formerly DankMaterialShell). It runs as a systemd user service
  # on graphical-session.target and ships its own polkit agent, notifications,
  # lock screen, launcher, clipboard history, etc.
  programs.dux-shell.enable = true;

  # Dux Greeter (formerly DankGreeter) on greetd, running inside niri.
  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/amrit"; # greeter picks up your wallpaper and theme
  };

  # Polkit daemon only. The agent itself is Dux Shell's built-in one,
  # so do not also autostart hyprpolkitagent / polkit-gnome / polkit-kde.
  security.polkit.enable = true;

  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  programs.dconf.enable = true;
  services.gvfs.enable = true; # trash, mtp, smb in Nautilus and Luciole
  services.udisks2.enable = true;
  services.tumbler.enable = true;

  # ── Hardware ────────────────────────────────────────────────────────────
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver # VA-API on Iris Xe
      vpl-gpu-rt
    ];
  };
  hardware.enableRedistributableFirmware = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.libinput.enable = true;
  services.fwupd.enable = true;

  # ── Audio ───────────────────────────────────────────────────────────────
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.printing.enable = true;

  # ── Running generic Linux binaries (Mason LSPs, AppImages, cargo tools) ─
  programs.nix-ld.enable = true;

  # ── File sharing ────────────────────────────────────────────────────────
  programs.blip.enable = true;

  # ── Fonts ───────────────────────────────────────────────────────────────
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      maple-mono.NF # Maple Mono Nerd Font: terminals and editors
      inter # Dux Shell UI
      material-symbols # Dux Shell icons
      fira-code
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      monospace = [ "Maple Mono NF" ];
      sansSerif = [ "Inter" ];
    };
  };

  # ── User ────────────────────────────────────────────────────────────────
  # fish as the login shell. Enabling it system-wide adds it to /etc/shells and wires up
  # completions, so users.users.<name>.shell can point at it.
  programs.fish.enable = true;

  users.users.amrit = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "Amritanshu";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
    ];
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "ghostty";
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  # Only what must exist system-wide. Everything else is in home/.
  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    unzip
    pciutils
    usbutils
  ];

  system.stateVersion = "26.11";
}
