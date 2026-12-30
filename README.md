# NixOS Win98

**Win98** · [XP](https://github.com/bobberb/nixos-xp) · [Win7](https://github.com/bobberb/nixos-win7)

A Windows 98-style desktop on stock KDE Plasma 6. Reactionary98 supplies the window frames and colours, SE98 draws GTK controls, and Chicago95 fills gaps in the icon set. The same look extends to the boot splash, sign-in screen and LibreOffice.

| Boot · SE98 Plymouth | Login · Reactionary SDDM |
| --- | --- |
| ![Boot splash](screenshots/boot.png) | ![Login screen](screenshots/login.png) |

![Plasma desktop in a clean NixOS VM](screenshots/desktop.png)

| Day · Reactionary98 | Night · Reactionary98Dark |
| --- | --- |
| ![KWrite and KCalc by day](screenshots/apps-day.png) | ![KWrite and KCalc at night](screenshots/apps-night.png) |
| ![Start menu by day](screenshots/start-day.png) | ![Start menu at night](screenshots/start-night.png) |

![Dolphin file manager](screenshots/files.png)

![LibreOffice Writer with SE98 controls and Chicago95 toolbar icons](screenshots/writer.png)

## Use it on an existing Plasma desktop

Start with a fresh user. The Home Manager module **replaces existing GTK settings files** and applies the Plasma look-and-feel on login. Back up your settings before using it on an existing profile. This is a theme, not a disk image or a complete machine configuration.

Add this input to your flake:

```nix
inputs.win98.url = "github:bobberb/nixos-win98";
```

With `win98` in scope from your flake outputs, add these entries to your `nixosSystem` modules list. This assumes the Home Manager NixOS module is already imported. Replace `demo` with your account name.

```nix
win98.nixosModules.default
({ pkgs, ... }: {
  redmond-plasma = {
    enable = true;
    setAsDefault = true;
  };
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;
  boot.plymouth.enable = true;

  home-manager.users.demo = {
    imports = [win98.homeModules.default];
    redmond-plasma.enable = true;
  };

  # Optional: use instead of the regular LibreOffice package.
  environment.systemPackages = [win98.packages.${pkgs.stdenv.hostPlatform.system}.libreoffice-win98];
})
```

Rebuild and log into Plasma. The Home Manager module includes plasma-manager. If you already import it separately, use a single matching version. To install only the theme assets, omit the Home Manager block and `setAsDefault`. The latter selects the SDDM and Plymouth themes; it does not enable either service.

## How the pieces fit

- [System module](modules/nixos.nix): installs the theme packages, registers Plymouth and selects the greeter.
- [User module](modules/home-manager.nix): applies Plasma, cursor, splash, day/night and GTK settings without prescribing a panel layout.
- [LibreOffice](pkgs/libreoffice-win98): uses the GTK3 backend with SE98 bevels and Chicago95 toolbar icons. Headless document conversion still works without a display.

## Reproduce the gallery

The desktop gallery uses classic Windows teal (`#008080`) in both light and dark mode. The demo wallpaper is not applied to your account.

On x86-64 Linux with KVM available to the Nix builder:

```sh
nix build .#checks.x86_64-linux.gallery
nix build .#checks.x86_64-linux.boot-gallery -o result-boot
```

[The VM](gallery.nix) signs in automatically as `demo` and captures the guest display, not the host. Auto-login is only for this disposable test. Run `nix flake check` to also build the individual packages.

The [boot VM](boot-gallery.nix) pauses Plymouth before sign-in, then starts SDDM without auto-login. Its screenshots are `result-boot/boot.png` and `result-boot/login.png`.

## Design and contributions

The current Win98 appearance is the baseline. Contributions should address a specific mismatch, not replace the whole desktop. Include before/after captures from the same VM, name the affected toolkit, and check both light and dark colours. Keep alternative styles opt-in.

For ideas, see [win-classic-theme](https://github.com/menduz/win-classic-theme) for cross-toolkit widget comparisons and [Chicago95](https://github.com/grassmunk/Chicago95) for application details. When reusing work, preserve its licence, credit the author and pin the source in the relevant package.

## Credits

The Nix integration is [GPL-3.0](LICENSE). Upstream artwork and software retain their own licences:

- [Die4Ever](https://github.com/Die4Ever/KDE-Windows-98-Theme): Reactionary98, Aurorae and colour schemes (GPL-3.0).
- [phob1an](https://www.opencode.net/phob1an/reactionary): reactplus and SDDM (GPL-2.0+), wallpaper (CC BY-SA 4.0).
- nestoris: [SE98 icons](https://github.com/nestoris/Win98SE) and [GTK](https://github.com/nestoris/se98-wm-theme) (GPL-2.0), [Plymouth](https://github.com/nestoris/plymouth-theme-se98) (GPL-2.0+).
- [na0miluv](https://github.com/na0miluv/modernXP-cursor-theme): ModernXP cursors (GPL-3.0).
- [Chicago95 contributors](https://github.com/grassmunk/Chicago95): fallback icons and LibreOffice artwork.
