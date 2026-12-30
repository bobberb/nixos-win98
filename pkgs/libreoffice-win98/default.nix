# LibreOffice dressed for the win98 desktop theme (nixos/modules/desktop-theme.nix).
#
# WHY. Stock libreoffice-qt under Reactionary98 uses the kf6 VCL plugin, which
# draws through the Qt widget style the look-and-feel sets: `widgetStyle=Windows`
# (plain QWindowsStyle). LibreOffice's Qt plugin is built and tested against
# Breeze/Fusion; under QWindowsStyle its menus come out flat with no bevel, and
# disabled entries are light grey on grey and close to unreadable. The toolbar
# icons are Colibre (flat 2020s) on top. That mix is the "looks like trash".
#
# WHAT. Same LibreOffice build, re-wrapped (nothing is recompiled):
#   - SAL_USE_VCLPLUGIN=gtk3 + GTK_THEME=SE98: the gtk3 plugin drawn by the SE98
#     GTK theme the win98 generation already installs for GTK apps. Real Win98
#     bevels: sunken combo boxes, raised toggle buttons, the 98 scrollbar.
#     GTK_THEME is set, not left to ~/.config/gtk-3.0, because kde-gtk-config
#     rewrites that file on every Plasma login.
#     The plugin is pinned only for an interactive start with a display and
#     no SAL_USE_VCLPLUGIN of the caller's own. With it forced, LibreOffice
#     stops falling back to its display-less plugin, so `soffice --headless
#     --convert-to` over ssh, from cron or a pipeline fails with "Can't open
#     display". Both variables are defaults: `SAL_USE_VCLPLUGIN=kf6
#     libreoffice` still gets the old look for comparison.
#     Known leak: programs LibreOffice starts (xdg-open on a link, say) inherit
#     GTK_THEME=SE98. Harmless here, the session's GTK theme is SE98 anyway;
#     the stock wrapper leaks LD_LIBRARY_PATH and QT_PLUGIN_PATH the same way.
#   - Chicago95's LibreOffice toolbar icon set ("chicago95", a Word 95 look,
#     Extras/libreoffice-chicago95-iconset in the Chicago95 source nixpkgs
#     already fetches). It covers ~400 toolbar icons; anything it lacks falls
#     back to LibreOffice's default set.
#
# HOW THE ICONS GET IN. LibreOffice only scans its own install dir for
# images_*.zip, and the usual route (an .oxt via unopkg) is per-user mutable
# state. Instead the wrapper passes one more configuration layer:
#   -env:CONFIGURATION_LAYERS=<LibreOffice's own layers> xcsxcu:<ours> user:...
# Our layer sits just below the user layer and adds the icon directory to
# Paths/Iconset and sets Common/Misc/SymbolStyle=chicago95. SymbolStyle is
# finalized, so a choice left in an old registrymodifications.xcu can't hide
# it; the win7 boot does not use this package, so nothing there is locked.
#
# The base layer string is copied from the unwrapped build's fundamentalrc.
# The checks appended to buildCommand fail the build if LibreOffice ever
# changes it, rather than silently starting without our layer (or without a
# layer of its own). They also convert a file with --headless and no display,
# the case a forced gtk3 plugin broke.
{
  lib,
  runCommand,
  libreoffice-qt,
  chicago95,
  se98-gtk-theme,
  zip,
  unzip,
}: let
  iconTheme = "chicago95";

  # The layers LibreOffice 26.8 ships in program/fundamentalrc, verbatim.
  baseLayers = lib.concatStringsSep " " [
    "xcsxcu:\${BRAND_BASE_DIR}/share/registry"
    "res:\${BRAND_BASE_DIR}/share/registry"
    "bundledext:\${\${BRAND_BASE_DIR}/program/lounorc:BUNDLED_EXTENSIONS_USER}/registry/com.sun.star.comp.deployment.configuration.PackageRegistryBackend/configmgr.ini"
    "sharedext:\${\${BRAND_BASE_DIR}/program/lounorc:SHARED_EXTENSIONS_USER}/registry/com.sun.star.comp.deployment.configuration.PackageRegistryBackend/configmgr.ini"
    "userext:\${\${BRAND_BASE_DIR}/program/lounorc:UNO_USER_PACKAGES_CACHE}/registry/com.sun.star.comp.deployment.configuration.PackageRegistryBackend/configmgr.ini"
    userLayer
  ];
  userLayer = "user:!\${$BRAND_BASE_DIR/program/bootstraprc:UserInstallation}/user/registrymodifications.xcu";

  layer =
    runCommand "libreoffice-win98-layer" {
      nativeBuildInputs = [zip unzip];
      src = "${chicago95.src}/Extras/libreoffice-chicago95-iconset/iconsets/c95";
    } ''
      cfg=$out/data/org/openoffice/Office
      mkdir -p $out/iconsets $cfg

      # sources/ (palette, xcf) and fixme (a todo note) are not icons.
      (cd $src && zip -qrX $out/iconsets/images_${iconTheme}.zip . -x 'sources/*' fixme)
      ! unzip -l $out/iconsets/images_${iconTheme}.zip | grep -qE ' (fixme|sources/)' \
        || { echo "icon zip still carries fixme or sources/"; exit 1; }
      unzip -l $out/iconsets/images_${iconTheme}.zip | grep -q ' cmd/lc_save.png$' \
        || { echo "icon zip has no cmd/lc_save.png; Chicago95 layout changed"; exit 1; }

      cat > $cfg/Paths.xcu <<EOF
      <?xml version="1.0" encoding="UTF-8"?>
      <oor:component-data xmlns:oor="http://openoffice.org/2001/registry" oor:name="Paths" oor:package="org.openoffice.Office">
       <node oor:name="Paths">
        <node oor:name="Iconset" oor:op="fuse">
         <node oor:name="InternalPaths">
          <node oor:name="file://$out/iconsets" oor:op="fuse"/>
         </node>
        </node>
       </node>
      </oor:component-data>
      EOF

      cat > $cfg/Common.xcu <<EOF
      <?xml version="1.0" encoding="UTF-8"?>
      <oor:component-data xmlns:oor="http://openoffice.org/2001/registry" oor:name="Common" oor:package="org.openoffice.Office">
       <node oor:name="Misc">
        <prop oor:name="SymbolStyle" oor:finalized="true"><value>${iconTheme}</value></prop>
       </node>
      </oor:component-data>
      EOF
    '';

  layers = lib.replaceStrings [" ${userLayer}"] [" xcsxcu:file://${layer} ${userLayer}"] baseLayers;

  wrapped = libreoffice-qt.override {
    extraMakeWrapperArgs = map lib.escapeShellArg [
      "--run"
      ''
        if [ -z "''${SAL_USE_VCLPLUGIN:-}" ] && [ -n "''${DISPLAY:-}''${WAYLAND_DISPLAY:-}" ]; then
          case " $* " in
            *" --headless "* | *" --convert-to "* | *" --print-to-file "* | *" --cat "*) ;;
            *) export SAL_USE_VCLPLUGIN=gtk3 ;;
          esac
        fi''
      "--set-default"
      "GTK_THEME"
      "SE98"
      "--prefix"
      "XDG_DATA_DIRS"
      ":"
      "${se98-gtk-theme}/share"
      "--add-flag"
      "-env:CONFIGURATION_LAYERS=${layers}"
    ];
  };
in
  wrapped.overrideAttrs (old: {
    pname = "libreoffice-win98";
    name = "libreoffice-win98-${old.version}";
    passthru =
      old.passthru
      // {
        inherit layer layers;
        upstreamLayers = baseLayers;
      };
    # runCommand has no install phases, so the checks run at the end of the
    # build script itself.
    buildCommand =
      old.buildCommand
      + ''
        rc=${wrapped.unwrapped}/lib/libreoffice/program/fundamentalrc
        want=${lib.escapeShellArg "CONFIGURATION_LAYERS=${baseLayers}"}
        got=$(grep '^CONFIGURATION_LAYERS=' "$rc")
        if [ "$got" != "$want" ]; then
          echo "LibreOffice changed CONFIGURATION_LAYERS in $rc."
          echo "  packages/libreoffice-win98 expects: $want"
          echo "  this build ships:                   $got"
          echo "Copy the new value into baseLayers."
          exit 1
        fi
        grep -q -- ${lib.escapeShellArg "xcsxcu:file://${layer} user:"} $out/bin/soffice \
          || { echo "soffice wrapper is missing the win98 layer"; exit 1; }
        grep -q 'export SAL_USE_VCLPLUGIN=gtk3' $out/bin/soffice \
          || { echo "soffice wrapper does not pin gtk3"; exit 1; }

        # Regression: a forced gtk3 plugin made a display-less --convert-to
        # fail ("Can't open display") instead of falling back to svp.
        t=$(mktemp -d)
        echo "win98 headless check" > $t/a.txt
        env -u DISPLAY -u WAYLAND_DISPLAY HOME=$t TMPDIR=$t \
          $out/bin/soffice --headless --convert-to pdf --outdir $t $t/a.txt >$t/log 2>&1 || true
        [ -s $t/a.pdf ] || { cat $t/log; echo "headless --convert-to without a display failed"; exit 1; }

        # The pin applies with a display and yields to the caller's choice.
        # Runs only the wrapper's pin block (from its `if` to the next `fi`),
        # never soffice or the wrapper's dbus start.
        pin=$(sed -n '/^if \[ -z "''${SAL_USE_VCLPLUGIN:-}" \]/,/^fi$/p' $out/lib/libreoffice/program/soffice)
        [ -n "$pin" ] || { echo "gtk3 pin block not found in the soffice wrapper"; exit 1; }
        plug() { # plug "<env assignments>" <soffice args...>
          local e=$1; shift
          env -i $e "$BASH" -c "$pin"'
            echo "''${SAL_USE_VCLPLUGIN:-unset}"' soffice "$@"
        }
        [ "$(plug DISPLAY=:0 --writer)" = gtk3 ] || { echo "no gtk3 pin with a display"; exit 1; }
        [ "$(plug WAYLAND_DISPLAY=wayland-0 --writer)" = gtk3 ] || { echo "no gtk3 pin on Wayland"; exit 1; }
        [ "$(plug X=1 --writer)" = unset ] || { echo "gtk3 pinned without a display"; exit 1; }
        [ "$(plug 'DISPLAY=:0 SAL_USE_VCLPLUGIN=kf6' --writer)" = kf6 ] || { echo "caller's plugin overridden"; exit 1; }
        [ "$(plug DISPLAY=:0 --headless --convert-to pdf x)" = unset ] || { echo "gtk3 pinned for --headless"; exit 1; }
        [ "$(plug DISPLAY=:0 --convert-to pdf x)" = unset ] || { echo "gtk3 pinned for --convert-to"; exit 1; }
      '';
  })
