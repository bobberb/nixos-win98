{
  description = "Reactionary98 / Win98 themed Plasma 6 — NixOS + home-manager modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/a70507a5bf7d2cf17e49402ec3da4471a4d2867d";
    home-manager = {
      url = "github:nix-community/home-manager/b6cc56a63aff4bbf35f9b147820d3ff55a4acdce";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager/d6a5bbf2124e734318b295fc6ed482611bf210dc";
      inputs.home-manager.follows = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    plasma-manager,
    home-manager,
  }: let
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);
  in {
    # ---- Overlay -----------------------------------------------------
    # Import as `nixpkgs.overlays = [inputs.nixos-redmond-plasma.overlays.default];`
    # if you want the eight theme packages on pkgs.<name> without
    # importing the modules.
    overlays = {
      default = import ./overlay.nix;
      redmond-plasma = import ./overlay.nix;
    };

    # ---- NixOS module -----------------------------------------------
    # `imports = [inputs.nixos-redmond-plasma.nixosModules.default];`
    # then `redmond-plasma.enable = true;` wherever you want the look.
    # The module applies the overlay itself — no extra wiring needed.
    nixosModules = {
      default = ./modules/nixos.nix;
      redmond-plasma = ./modules/nixos.nix;
    };

    # ---- Home-manager module ----------------------------------------
    # Bundles plasma-manager so consumers don't need to add it to their
    # own flake inputs. Import via:
    #   home-manager.users.<user>.imports = [
    #     inputs.nixos-redmond-plasma.homeModules.default
    #   ];
    # then `redmond-plasma.enable = true;` in that user's HM config.
    #
    # Exposed under both `homeModules` (the post-2025 home-manager
    # convention) and `homeManagerModules` (legacy alias) so consumers
    # on either home-manager generation work without editing.
    homeModules = let
      bundle = {
        imports = [
          ./modules/home-manager.nix
          plasma-manager.homeModules.plasma-manager
        ];
      };
    in {
      default = bundle;
      redmond-plasma = bundle;
    };
    homeManagerModules = self.homeModules;

    # ---- Direct package access --------------------------------------
    # `nix build github:bobberb/nixos-win98#se98-plymouth-theme`
    # etc. Useful for previewing or for users who want to install one
    # piece into their environment manually.
    packages = forAllSystems (
      system: let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [self.overlays.default];
        };
      in {
        libreoffice-win98 = pkgs.callPackage ./pkgs/libreoffice-win98 {};
        inherit
          (pkgs)
          die4ever-kde-win98-theme
          se98-icons
          modernxp-cursors
          reactplus-plasma-theme
          reactionary-wallpaper
          se98-gtk-theme
          reactionary-sddm-theme
          se98-plymouth-theme
          ;
      }
    );

    checks = forAllSystems (system:
      self.packages.${system}
      // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
        boot-gallery = nixpkgs.legacyPackages.${system}.testers.runNixOSTest (import ./boot-gallery.nix {inherit self;});
        gallery = nixpkgs.legacyPackages.${system}.testers.runNixOSTest (import ./gallery.nix {
          inherit self home-manager;
        });
      });
  };
}
