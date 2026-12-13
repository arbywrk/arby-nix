{ inputs, ... }:

{
  imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

  # Desktop-only GUI apps get installed as Flatpaks instead of nixpkgs
  # packages, declaratively via nix-flatpak (the apps themselves are
  # declared per user, in modules/home-manager/desktop/flatpak.nix).
  # This single `enable` turns on the system flatpak service/portal
  # (services.flatpak is a shared option namespace between nixpkgs' own
  # module and nix-flatpak's) AND puts the `flatpak` CLI on $PATH via
  # nixpkgs' own flatpak module -- without it, GLib can't resolve any
  # flatpak-exported .desktop file's `Exec=flatpak run ...` line, so
  # desktops silently exclude those apps from search/the app grid
  # (looks installed, just invisible). Bazaar (in
  # modules/home-manager/desktop/gnome.nix) needs it too.
  services.flatpak.enable = true;
}
