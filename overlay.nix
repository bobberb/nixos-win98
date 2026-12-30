# Overlay exposing the Win98 Plasma theme bundle as pkgs.<name>.
# Used internally by modules/nixos.nix and externally exposed as
# flake.overlays.redmond-plasma for consumers who want the packages
# without the module wiring.
final: _prev: {
  die4ever-kde-win98-theme = final.callPackage ./pkgs/die4ever-win98-theme.nix {};
  se98-icons = final.callPackage ./pkgs/se98-icons.nix {};
  modernxp-cursors = final.callPackage ./pkgs/modernxp-cursors.nix {};
  reactplus-plasma-theme = final.callPackage ./pkgs/reactplus-plasma-theme.nix {};
  reactionary-wallpaper = final.callPackage ./pkgs/reactionary-wallpaper.nix {};
  se98-gtk-theme = final.callPackage ./pkgs/se98-gtk-theme.nix {};
  reactionary-sddm-theme = final.callPackage ./pkgs/reactionary-sddm-theme.nix {};
  se98-plymouth-theme = final.callPackage ./pkgs/se98-plymouth-theme.nix {};
}
