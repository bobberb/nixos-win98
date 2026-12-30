{self, home-manager}: {
  name = "win98-gallery";
  node.pkgsReadOnly = false; # The desktop module installs its own overlay.
  nodes.desktop = {pkgs, ...}: {
    imports = [self.nixosModules.default home-manager.nixosModules.home-manager];
    virtualisation = { memorySize = 4096; cores = 4; };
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
    };
    environment.systemPackages = [self.packages.x86_64-linux.libreoffice-win98 pkgs.kdePackages.dolphin];
  };
  testScript = ''
    desktop.start()
    desktop.wait_for_unit("graphical.target")
    desktop.wait_until_succeeds("pgrep -u demo plasmashell")
    desktop.wait_until_succeeds("grep Reactionary98 /home/demo/.config/kdeglobals")
    bus = "runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 busctl --user list"
    for service in ("org.kde.KWin", "org.kde.plasmashell"):
        desktop.wait_until_succeeds(f"{bus} | grep -F '{service} '", timeout=90)
    desktop.sleep(30)
    desktop.screenshot("desktop")
    desktop.send_key("meta_l-e")
    desktop.wait_until_succeeds(f"{bus} | grep -i dolphin", timeout=60)
    desktop.sleep(20)
    desktop.screenshot("files")
  '';
}
