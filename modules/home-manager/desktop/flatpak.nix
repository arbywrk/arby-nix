{ inputs, config, ... }:

# Needs services.flatpak.enable at the NixOS level too, for the `flatpak`
# CLI on $PATH (modules/nixos/desktop/flatpak.nix).
{
  imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];

  services.flatpak = {
    enable = true;

    # Setting `remotes` anywhere replaces nix-flatpak's default (Flathub
    # only), so Flathub is listed explicitly. Modules add their own
    # remotes to this list (e.g. ladybird.nix).
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];

    packages = [
      "com.fastmail.Fastmail"
      "io.ente.auth"
    ];
  };

  # User Flatpaks export .desktop files to
  # ~/.local/share/flatpak/exports/share, but that's not on XDG_DATA_DIRS
  # by default -- without this, no Flatpak launcher shows up in the app
  # grid. /var/lib/flatpak/... is the system-install equivalent, added
  # for completeness though unused here.
  xdg.systemDirs.data = [
    "${config.home.homeDirectory}/.local/share/flatpak/exports/share"
    "/var/lib/flatpak/exports/share"
  ];
}
