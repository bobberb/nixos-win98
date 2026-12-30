{self, home-manager}: {
  name = "win98-gallery";
  node.pkgsReadOnly = false; # The desktop module installs its own overlay.
  enableOCR = true;
  nodes.desktop = {pkgs, ...}: {
    imports = [self.nixosModules.default home-manager.nixosModules.home-manager];
    virtualisation = { memorySize = 4096; cores = 4; };
    environment.etc."teal.png".source = pkgs.runCommand "teal.png" {} ''
      ${pkgs.imagemagick}/bin/magick -size 16x10 xc:'#008080' png:"$out"
    '';
    services.desktopManager.plasma6.enable = true;
    services.displayManager = {
      sddm.enable = true;
      autoLogin = { enable = true; user = "demo"; };
    };
    users.users.demo = { isNormalUser = true; uid = 1000; };
    redmond-plasma = { enable = true; setAsDefault = true; };
    home-manager.useGlobalPkgs = true;
    home-manager.users.demo = {
      imports = [self.homeModules.default];
      redmond-plasma.enable = true;
      home.stateVersion = "26.05";
      # Keep the disposable guest visible during slow software rendering.
      programs.plasma.configFile.kscreenlockerrc.Daemon.Autolock = false;
    };
    environment.systemPackages = [
      self.packages.x86_64-linux.libreoffice-win98
      pkgs.kdePackages.dolphin
      pkgs.kdePackages.kate
      pkgs.kdePackages.kcalc
    ];
  };
  testScript = ''
    desktop.start()
    desktop.wait_for_unit("graphical.target")
    desktop.wait_until_succeeds("pgrep -u demo plasmashell")
    desktop.wait_until_succeeds("grep Reactionary98 /home/demo/.config/kdeglobals")
    bus = "runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 busctl --user list"
    for service in ("org.kde.KWin", "org.kde.plasmashell"):
        desktop.wait_until_succeeds(f"{bus} | grep -F '{service} '", timeout=90)
    def launch(command: str) -> None:
        desktop.succeed("runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --collect /run/current-system/sw/bin/" + command)

    def capture(name: str, text: str) -> None:
        desktop.wait_for_text(text, timeout=180)
        desktop.sleep(4)
        desktop.screenshot(name)

    desktop.wait_until_succeeds("grep -i windows98 /home/demo/.config/kdedefaults/kwinrc", timeout=180)
    desktop.sleep(25)
    desktop.succeed("runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --wait --collect /run/current-system/sw/bin/plasma-apply-wallpaperimage /etc/teal.png")
    desktop.sleep(5)
    desktop.screenshot("desktop")
    desktop.send_key("meta_l-e")
    capture("files", "Documents|Downloads")
    desktop.send_key("alt-f4")
    launch("libreoffice --writer --nologo")
    capture("writer", "Page Style|characters|Styles Table")
    desktop.send_key("alt-f4")
    desktop.sleep(5)
    desktop.succeed("runuser -u demo -- sh -c 'printf \"Welcome to NixOS Win98\\n\\nDesktop notes\\n\\n- Plasma 6\\n- Reactionary98\\n- SE98 icons\\n\" > /home/demo/Notes.txt'")
    launch("kwrite /home/demo/Notes.txt")
    desktop.wait_for_text("Desktop notes|SE98 icons|Welcome to NixOS", timeout=180)
    desktop.send_key("meta_l-left")
    desktop.sleep(2)
    launch("kcalc")
    desktop.wait_until_succeeds("pgrep -u demo kcalc", timeout=90)
    desktop.sleep(15)
    desktop.send_key("meta_l-right")
    desktop.sleep(3)
    desktop.send_chars("98")
    for mode in ("day", "night"):
        if mode == "night":
            launch("plasma-apply-lookandfeel -a Reactionary98Dark")
            desktop.wait_until_succeeds("grep -i windows98-dark /home/demo/.config/kdedefaults/kwinrc", timeout=90)
        desktop.sleep(35)
        desktop.screenshot("apps-" + mode)
        desktop.send_key("meta_l-d")
        desktop.sleep(5)
        desktop.send_key("meta_l")
        desktop.sleep(25)
        desktop.screenshot("start-" + mode)
        desktop.send_key("esc")
        desktop.sleep(10)
        desktop.send_key("meta_l-d")
        desktop.sleep(5)
  '';
}
