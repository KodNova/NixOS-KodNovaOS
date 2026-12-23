_: {
  # Catppuccin Mocha for KDE/Qt and GTK apps
  flake.nixosModules.workstation = {pkgs, ...}: let
    accent = "mauve";
    kdeTheme = pkgs.catppuccin-kde.override {
      flavour = ["mocha"];
      accents = [accent];
    };
  in {
    # KDE apps only read kdeglobals through KDE's platform theme
    qt = {
      enable = true;
      platformTheme = "kde";
    };

    environment.systemPackages = [kdeTheme pkgs.kdePackages.breeze];

    # A system default, so KDE apps can still write their own ~/.config/kdeglobals
    environment.etc."xdg/kdeglobals".source = pkgs.runCommand "kdeglobals" {} ''
      cat ${kdeTheme}/share/color-schemes/CatppuccinMochaMauve.colors > $out
      printf '\n[Icons]\nTheme=Papirus-Dark\n' >> $out
    '';

    my.home = {
      gtk = {
        enable = true;
        colorScheme = "dark";
        theme = {
          name = "catppuccin-mocha-${accent}-standard";
          package = pkgs.catppuccin-gtk.override {
            variant = "mocha";
            accents = [accent];
          };
        };
        iconTheme = {
          name = "Papirus-Dark";
          package = pkgs.papirus-icon-theme;
        };

        # libadwaita apps (Files) ignore GTK themes, so only recolor them
        gtk4 = {
          theme = null;
          extraCss = ''
            :root {
              --accent-bg-color: #cba6f7;
              --accent-fg-color: #11111b;
              --accent-color: #cba6f7;
              --destructive-bg-color: #f38ba8;
              --destructive-fg-color: #11111b;
              --window-bg-color: #1e1e2e;
              --window-fg-color: #cdd6f4;
              --view-bg-color: #1e1e2e;
              --view-fg-color: #cdd6f4;
              --headerbar-bg-color: #181825;
              --headerbar-fg-color: #cdd6f4;
              --headerbar-backdrop-color: #181825;
              --sidebar-bg-color: #181825;
              --sidebar-fg-color: #cdd6f4;
              --sidebar-backdrop-color: #181825;
              --secondary-sidebar-bg-color: #181825;
              --secondary-sidebar-fg-color: #cdd6f4;
              --card-bg-color: #313244;
              --card-fg-color: #cdd6f4;
              --dialog-bg-color: #1e1e2e;
              --dialog-fg-color: #cdd6f4;
              --popover-bg-color: #313244;
              --popover-fg-color: #cdd6f4;
            }
          '';
        };
      };
    };
  };
}
