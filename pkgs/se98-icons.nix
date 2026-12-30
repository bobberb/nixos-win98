# SE98 — Win98-style icon theme by nestoris (extends Chicago95 / Memphis-era
# Microsoft icons). The KDE store mirror by die4ever (id 2330873) is just a
# rebundle of this repo for one-click install via System Settings; we fetch
# from the canonical github source so the build is reproducible.
# License: GPL-2.0
{
  stdenv,
  lib,
  fetchFromGitHub,
  gtk3,
  imagemagick,
}:
stdenv.mkDerivation {
  pname = "se98-icons";
  version = "0-unstable-2026-07-14";

  src = fetchFromGitHub {
    owner = "nestoris";
    repo = "Win98SE";
    rev = "f69861182c2569eec0028394fa09b9ed99597996";
    hash = "sha256-SVMYUB6qjW/y2pITjwAwMPgmqb13sx2IMYa/9j7BY8U=";
  };

  nativeBuildInputs = [gtk3 imagemagick];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -dm755 $out/share/icons
    # Install as SE98C to match Reactionary98 look-and-feel's defaults.
    # The upstream github source dir is named SE98; the KDE store mirror
    # ships it as SE98C ("Combined") which is what defaults expects.
    cp -r SE98 $out/share/icons/SE98C
    chmod -R u+w $out/share/icons/SE98C
    # Patch the index.theme Name field (otherwise it still says "SE98",
    # confusing System Settings when the user goes to switch themes).
    sed -i 's|^Name=SE98$|Name=SE98C|' $out/share/icons/SE98C/index.theme
    # Drop dangling symlinks (upstream inherits from Chicago95 for icons
    # it doesn't ship, leaves redirects to absent files).
    find -L $out/share/icons/SE98C -type l -! -exec test -e {} \; -print -delete
    # Six 24px device icons were exported with a flat opaque white background
    # behind a floating object, so they render as white boxes in the KDE tray
    # (network-wireless/-wired flash white on applet state change). Strip only
    # the connected outer white to transparency: add a 1px white border so all
    # four edges join, floodfill-clear from the corner, then shave the border
    # back off — interior/object white is untouched. This is a curated list on
    # purpose; blind white-background detection would wreck legit white-content
    # icons (the login dialog, document mimetype icons).
    for rel in \
      devices/24/network-wired.png \
      devices/24/network-wireless.png \
      devices/24/gnome-dev-ethernet.png \
      devices/24/gnome-dev-wavelan.png \
      devices/24/camera-video.png \
      devices/24/camera_unmount.png; do
      f="$out/share/icons/SE98C/$rel"
      [ -f "$f" ] || continue
      magick "$f" -alpha on -bordercolor white -border 1 -fill none -fuzz 4% -draw 'alpha 0,0 floodfill' -shave 1x1 "$f"
    done
    gtk-update-icon-cache -f -t $out/share/icons/SE98C || true
    runHook postInstall
  '';

  meta = with lib; {
    description = "SE98 — Windows-98-SE-flavoured Linux icon theme";
    homepage = "https://github.com/nestoris/Win98SE";
    license = licenses.gpl2Only;
    platforms = platforms.all;
  };
}
