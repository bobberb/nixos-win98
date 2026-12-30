# SE98 — GTK 2/3 + xfwm4 + Metacity theme by nestoris. Pairs with the
# Reactionary98 Plasma theme so GTK apps under Plasma render in Win98
# style instead of Adwaita.
# License: GPL-2.0
{
  stdenv,
  lib,
  fetchFromGitHub,
}:
stdenv.mkDerivation {
  pname = "se98-gtk-theme";
  version = "1.82";

  src = fetchFromGitHub {
    owner = "nestoris";
    repo = "se98-wm-theme";
    rev = "52338149281b51ebdb89eefa5dab1af513200acd";
    hash = "sha256-D2p/INuzILAPnJ+Ck4YE5wwnZ/NbWVQFOEQEVoh6Qhk=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -dm755 $out/share/themes/SE98
    cp -r gtk-2.0 gtk-3.0 metacity-1 xfwm4 $out/share/themes/SE98/
    install -m644 index.theme theme.conf $out/share/themes/SE98/
    runHook postInstall
  '';

  meta = with lib; {
    description = "SE98 — Win98-style GTK 2/3, xfwm4 and Metacity theme";
    homepage = "https://github.com/nestoris/se98-wm-theme";
    license = licenses.gpl2Only;
    platforms = platforms.all;
  };
}
