# nixos-redmond-plasma — home-manager module
#
# Per-user Plasma 6 defaults so a fresh login lands on Reactionary98 + SE98C
# icons + ModernXP2 cursor without touching System Settings.
#
# Requires plasma-manager. The consuming flake must add it as an input and
# pass it through home-manager's extraSpecialArgs (most setups already do
# this — see README).
{
  config,
  lib,
  ...
}: {
  # plasma-manager itself is wired in by the flake's homeManagerModules
  # output (which combines this module + plasma-manager.homeManagerModules.
  # plasma-manager). Consumers don't need to add plasma-manager to their
  # own flake inputs.
  options.redmond-plasma = {
    enable = lib.mkEnableOption ''
      Apply the Reactionary98 / SE98 / ModernXP2 theme set to this user's
      Plasma 6 session at login. Off by default — importing this module is
      a no-op until enabled.
    '';

    autoDarkLight = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Switch automatically between Reactionary98 (light) and
        Reactionary98Dark (dark) per Plasma's Day-Night Cycle. Writes
        DefaultLightLookAndFeel / DefaultDarkLookAndFeel /
        AutomaticLookAndFeel to kdeglobals[KDE] — the keys read by
        kcm_lookandfeel (see plasma-workspace's
        share/config.kcfg/lookandfeelsettings.kcfg).

        The actual schedule (location-based sunrise/sunset vs fixed
        times) is configured in System Settings → Day-Night Cycle
        (kcm_nighttime); this option just enables the swap. Note that
        `workspace.lookAndFeel = "Reactionary98"` above is then only
        the initial value at first login — knighttimed will flip it
        at the next transition.

        Set to false to keep a single fixed look-and-feel.
      '';
    };
  };

  config = lib.mkIf config.redmond-plasma.enable {
    programs.plasma = {
      enable = true;

      workspace = {
        # Each value is wrapped in lib.mkDefault so a downstream
        # consumer can opt into the bundle but override individual
        # pieces (e.g. keep Reactionary98 layout but use a custom icon
        # theme) without lib.mkForce gymnastics.
        lookAndFeel = lib.mkDefault "Reactionary98";
        colorScheme = lib.mkDefault "Win98";
        iconTheme = lib.mkDefault "SE98C";
        cursor = {
          theme = lib.mkDefault "ModernXP2";
          size = lib.mkDefault 24;
        };

        # Deliberately NOT set here: workspace.windowDecorations.
        #
        # Reactionary98's own contents/defaults already ships
        #     [kwinrc][org.kde.kdecoration2]
        #     library=org.kde.kwin.aurorae
        #     theme=__aurorae__svg__windows98-aurorae
        # so setting it here was pure duplication — and actively wrong
        # under autoDarkLight: plasma-manager writes those keys into
        # ~/.config/kwinrc, which outranks the ~/.config/kdedefaults/
        # kwinrc that applying a look-and-feel writes. That froze the
        # light decoration even after the session flipped to
        # Reactionary98Dark, whose defaults ask for
        # __aurorae__svg__windows98-dark-aurorae.
        #
        # Downstream note: plasma-manager asserts that
        # windowDecorations.library and .theme are set together or not
        # at all, so a consumer wanting a different decoration must set
        # both.
        #
        # Also NOT set here: workspace.splashScreen — see the
        # configFile.ksplashrc block below.
      };

      # Plasma session splash, written as raw config keys rather than via
      # workspace.splashScreen.theme.
      #
      # That option is a thin wrapper emitting exactly these two keys
      # (Engine is auto-derived as KSplashQML for any theme but "None"),
      # but plasma-manager warns at eval time whenever splashScreen or
      # windowDecorations is combined with lookAndFeel, and offers no way
      # to suppress it. Writing the keys directly is byte-for-byte the
      # same generated config, without the warning.
      #
      # We state the theme explicitly rather than leaving it to the
      # look-and-feel: Reactionary98's `defaults` carries no [ksplashrc]
      # entry, and Plasma only lands on the right splash because
      # KLookAndFeelManager::save() falls back to the look-and-feel's own
      # plugin id. That fallback is an undocumented Plasma 6.6
      # implementation detail, so we don't lean on it. (Reactionary98Dark's
      # splash is byte-identical to the light one, so pinning the light
      # value costs nothing under autoDarkLight.)
      configFile.ksplashrc.KSplash = {
        Theme = lib.mkDefault "Reactionary98";
        Engine = lib.mkDefault "KSplashQML";
      };

      # Don't smother the user with overrides — leave panels / widgets /
      # shortcuts to their personal preference. Reactionary98's
      # layouts/desktop-layout.js sets up a Win95-style task bar on first
      # apply.
    };

    # Auto-toggle Reactionary98 ↔ Reactionary98Dark via Plasma's
    # Day-Night Cycle. plasma-manager has no first-class options for
    # these keys (yet), so we write them directly through configFile.
    # plasma-manager's apply_themes startup script only runs once on
    # first login (unless cfg.overrideConfig is set), so it won't
    # fight knighttimed's runtime flips on subsequent days.
    # Wallpaper caveat: Reactionary98Dark's look-and-feel references
    # the same `Image=Reactionary` as the light variant, so the
    # background does NOT change with the toggle — only the chrome
    # (panels/colors/decorations) flips. A dark wallpaper variant
    # would have to be shipped separately.
    # Decoration caveat: the decoration half of that flip only works on
    # a machine whose ~/.config/kwinrc has no [org.kde.kdecoration2]
    # library/theme keys. Versions of this module before the
    # windowDecorations removal wrote them there, and with
    # overrideConfig off plasma-manager never removes keys it stops
    # managing — so on an already-provisioned machine those two lines
    # survive and keep pinning the light decoration. Applying the theme
    # from System Settings does NOT clear them: kcm_lookandfeel writes
    # ~/.config/kdedefaults/kwinrc, which loses to ~/.config/kwinrc in
    # the KConfig cascade. Clear them once, per machine, after checking
    # the look-and-feel defaults are in place:
    #   grep -A3 org.kde.kdecoration2 ~/.config/kdedefaults/kwinrc
    #   kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme   --delete
    #   kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library --delete
    #   qdbus6 org.kde.KWin /KWin reconfigure
    # If the kdedefaults group is missing, run
    # `plasma-apply-lookandfeel -a Reactionary98` first — otherwise the
    # decoration falls back to Breeze.
    programs.plasma.configFile.kdeglobals.KDE =
      lib.mkIf config.redmond-plasma.autoDarkLight {
        DefaultLightLookAndFeel = lib.mkDefault "Reactionary98";
        DefaultDarkLookAndFeel = lib.mkDefault "Reactionary98Dark";
        AutomaticLookAndFeel = lib.mkDefault true;
      };

    # GTK theme for non-Qt apps (Firefox, Chromium, GIMP, etc) under
    # Plasma. We *don't* use home-manager's `gtk` module here: KDE's
    # kde-gtk-config rewrites ~/.gtkrc-2.0 and ~/.config/gtk-{3,4}.0/
    # settings.ini at every session start to keep GTK apps' colours in
    # lockstep with the Plasma colour scheme — that replaces HM's
    # symlinks with real files. On the next rebuild HM tries to back the
    # real file up and collides with the previous .hm-backup, aborting
    # activation.
    #
    # Writing the files directly via `home.file` / `xdg.configFile` with
    # `force = true` makes HM clobber whatever kde-gtk-config wrote
    # rather than try to preserve it. The dynamic colour-scheme
    # integration is lost; we want SE98 specifically.
    home.file.".gtkrc-2.0" = {
      force = true;
      text = ''
        gtk-theme-name="SE98"
        gtk-icon-theme-name="SE98C"
        gtk-cursor-theme-name="ModernXP2"
        gtk-cursor-theme-size=24
      '';
    };
    xdg.configFile."gtk-3.0/settings.ini" = {
      force = true;
      text = ''
        [Settings]
        gtk-theme-name=SE98
        gtk-icon-theme-name=SE98C
        gtk-cursor-theme-name=ModernXP2
        gtk-cursor-theme-size=24
      '';
    };
    xdg.configFile."gtk-4.0/settings.ini" = {
      force = true;
      text = ''
        [Settings]
        gtk-theme-name=SE98
        gtk-icon-theme-name=SE98C
        gtk-cursor-theme-name=ModernXP2
        gtk-cursor-theme-size=24
      '';
    };
  };
}
