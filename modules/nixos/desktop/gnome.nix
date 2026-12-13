{ pkgs, ... }:

{
  services.desktopManager.gnome.enable = true;

  # Drop GNOME's whole default app bundle (text editor, calculator, maps,
  # weather, yelp, ...) -- install back explicitly if you want any of them.
  services.gnome.core-apps.enable = false;

  # gnome-tour and gnome-control-center (Settings) are core-shell, not
  # core-apps, so core-apps.enable = false above doesn't touch them.
  # gnome-tour: first-run onboarding app, not needed.
  # gnome-control-center: excluded here only so it can be re-added below explicitly.
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-control-center
  ];

  environment.systemPackages = with pkgs; [
    nautilus
    nautilus-python
    gnome-control-center
  ];
}
