_: {
  flake.nixosModules.workstation = _: {
    services = {
      flatpak.enable = true;
    };
  };
}
# Flatpaks are installed by hand. To reinstall them on a new setup, run:
#
# luna
# flatpak install flathub app.zen_browser.zen com.github.tchx84.Flatseal com.plexamp.Plexamp com.stremio.Stremio com.teamspeak.TeamSpeak3 tv.plex.PlexDesktop
#
# sol (pupgui2 is ProtonUp-Qt)
# flatpak install flathub app.zen_browser.zen at.vintagestory.VintageStory com.github.tchx84.Flatseal com.plexamp.Plexamp com.stremio.Stremio com.teamspeak.TeamSpeak3 net.davidotek.pupgui2 org.jdownloader.JDownloader tv.plex.PlexDesktop
