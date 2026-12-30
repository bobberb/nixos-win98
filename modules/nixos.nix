# nixos-redmond-plasma — NixOS module
#
# Two-stage opt-in:
#
#   redmond-plasma.enable        — install the eight theme packages
#                                  (Plasma look-and-feel, desktop theme,
#                                  wallpaper, Aurorae, color schemes,
#                                  icons, cursor, GTK theme, SDDM theme,
#                                  Plymouth theme)
#                                  and register the Plymouth theme so the
#                                  CLI / System Settings can pick it up.
#                                  Boot, SDDM and Plasma stay untouched.
#
#   redmond-plasma.setAsDefault  — actually flip the system: SDDM theme
#                                  → reactionary, Plymouth theme → se98.
#                                  Set with `mkDefault` so downstream can
#                                  override individual pieces. Requires
#                                  `enable = true`.
#
# Per-user Plasma + GTK defaults are applied separately by the
# home-manager module in this flake.
{
  lib,
  pkgs,
  config,
  ...
}: {
  options.redmond-plasma = {
    enable = lib.mkEnableOption ''
      install the Reactionary98 / Win98 theme bundle for Plasma 6 (the
      eight theme packages, the Login Screen KCM and the Plymouth theme
      registration). Themes become available in System Settings, but no
      defaults are changed — flip `redmond-plasma.setAsDefault` for that
    '';

    setAsDefault = lib.mkEnableOption ''
      apply the Win98 theme as the system's actual default — SDDM theme
      = reactionary, Plymouth theme = se98. Values are written with
      `mkDefault` so downstream config can still override individual
      pieces. Requires `redmond-plasma.enable`
    '';
  };

  config = lib.mkMerge [
    (lib.mkIf config.redmond-plasma.enable {
      # Apply the package overlay so the eight theme derivations resolve
      # under pkgs.<name>. Consumers don't need to wire the overlay
      # manually — `enable = true` is enough.
      nixpkgs.overlays = [(import ../overlay.nix)];

      environment.systemPackages = with pkgs; [
        die4ever-kde-win98-theme
        reactplus-plasma-theme
        reactionary-wallpaper
        se98-icons
        se98-gtk-theme
        modernxp-cursors
        reactionary-sddm-theme
        se98-plymouth-theme

        # Chicago95 is SE98's parent theme — SE98's index.theme has
        # `Inherits=Chicago95`, so installing it here fills the gaps
        # SE98 doesn't cover (network indicators, action sub-icons,
        # mimetype fallbacks). Without this the inheritance chain drops
        # straight to hicolor, which is sparse.
        chicago95

        # Plasma 6 base doesn't ship the System Settings → Login Screen
        # (SDDM) configuration module — install it so the user can pick
        # the SDDM theme/wallpaper from KDE Settings without the CLI.
        kdePackages.sddm-kcm
      ];

      # Register the Plymouth theme so the CLI tool and KCMs can find
      # it, but DON'T set boot.plymouth.theme — that's the
      # `setAsDefault` job.
      boot.plymouth.themePackages = [pkgs.se98-plymouth-theme];
    })

    (lib.mkIf config.redmond-plasma.setAsDefault {
      # ---- SDDM login theme ------------------------------------------
      # NB: plain assignment (not mkDefault). Plasma 6's
      # services.desktopManager.plasma6 module already sets sddm.theme
      # to mkDefault "breeze" — two mkDefaults at the same priority
      # would conflict. The user explicitly flipped setAsDefault, so a
      # higher-priority override is the intended semantics.
      # Downstream consumers can still override with lib.mkForce.
      services.displayManager.sddm.theme = "reactionary";

      # ---- Plymouth boot splash --------------------------------------
      # The consumer must set boot.plymouth.enable = true themselves
      # (typically already done on workstation NixOS configs).
      boot.plymouth.theme = "se98";
    })

    {
      assertions = [
        {
          assertion = !config.redmond-plasma.setAsDefault || config.redmond-plasma.enable;
          message = "redmond-plasma.setAsDefault requires redmond-plasma.enable = true";
        }
      ];
    }
  ];
}
