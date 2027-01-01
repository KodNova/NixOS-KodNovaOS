_: {
  flake.nixosModules.base = _: {
    nixpkgs.config.allowUnfree = true;
    users.mutableUsers = false;
    nix.settings = {
      experimental-features = ["nix-command" "flakes"];
    };

    # --- LOCALES & TIME ---
    i18n.defaultLocale = "en_US.UTF-8";

    time.timeZone = "Canada/Central";
  };
}
