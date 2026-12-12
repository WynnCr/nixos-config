{
  description = "AK's NixOS: niri + Dux Shell (formerly DankMaterialShell)";

  # Needed so Sonora and Luciole download from its Cachix instead of compiling Rust + GPUI.
  # Build the first time with:  sudo nixos-rebuild switch --flake .#nixos --accept-flake-config
  nixConfig = {
    extra-substituters = [
      "https://sonora.cachix.org"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        # IMPORTANT: To ensure compatibility with the latest Firefox version, use nixpkgs-unstable.
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Prebuilt upstream tarball (imputnet/helium-linux), only patched with patchelf.
    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Deliberately NOT following our nixpkgs: the Cachix builds are keyed to Sonora's own
    # lockfile, and following ours would change the store path and force a compile.
    sonora.url = "github:sonorahq/sonora/stable";

    # The `cachix` branch always points at the latest commit CI has cached. Also not
    # following our nixpkgs, for the same reason as Sonora.
    luciole.url = "github:noctalia-dev/luciole/cachix";

    blip.url = "github:blip-net/nix";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/nixos
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              extraSpecialArgs = { inherit inputs; };
              users.amrit = import ./home;
            };
          }
        ];
      };
    };
}
