# Reactionary wallpaper — phob1an's "Reactionary" wallpaper package
# referenced by Reactionary{95,98,ME}{,Dark}'s look-and-feel `defaults`
# (`Image=Reactionary`). Ships the package under `share/wallpapers/` so
# KDE resolves the name and offers it in System Settings → Wallpaper.
# Does NOT set it as the active wallpaper.
#
# Without this package the look-and-feel's `Image=Reactionary` reference
# has nothing to resolve to (die4ever's repo ships no wallpaper and
# reactplus-plasma-theme installs only the desktop theme), so a fresh
# install gets a half-applied bundle: panels/colors/decorations from the
# theme, wallpaper falling back to whatever was already there.
#
# Same fetchgit source as reactplus-plasma-theme — Nix dedupes the fetch.
# License: CC-BY-SA-4.0 (per wallpapers/Reactionary/metadata.json,
# author Phobian347).
{
  stdenv,
  lib,
  fetchgit,
}:
stdenv.mkDerivation {
  pname = "reactionary-wallpaper";
  version = "6.0";

  src = fetchgit {
    url = "https://www.opencode.net/phob1an/reactionary.git";
    rev = "d02946110b87c9c61607ff4913dcbf9d070f6b6a";
    hash = "sha256-u74Mpdj57Ze5uz8vcLOcdvhMEzDfbnjqBJ8qD2/156s=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -dm755 $out/share/wallpapers
    cp -r wallpapers/Reactionary $out/share/wallpapers/Reactionary
    runHook postInstall
  '';

  meta = with lib; {
    description = "Reactionary wallpaper package (blue abstract, 2560×1440)";
    homepage = "https://www.opencode.net/phob1an/reactionary";
    license = licenses.cc-by-sa-40;
    platforms = platforms.all;
  };
}
