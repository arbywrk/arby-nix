{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Ladybird has no extension support (so no Bitwarden/Ente Auth) and no
  # pinned tabs; bookmarks on the bookmarks bar are the closest thing.
  # ids are arbitrary UUIDs but must stay fixed: they're how the
  # activation script below recognises bookmarks it already added.
  bookmarks = [
    {
      id = "c9803b7c-72ac-4b19-82a4-04b390c2cca2";
      title = "YouTube Music";
      url = "https://music.youtube.com";
    }
    {
      id = "313a4134-04c7-4138-a911-7d123a1a6345";
      title = "Microsoft Teams";
      url = "https://teams.microsoft.com";
    }
  ];

  profile = "${config.home.homeDirectory}/.var/app/org.ladybird.Ladybird/config/Ladybird/Profiles/default";
in
{
  # Not on Flathub: the project publishes its Flatpak in its own repo,
  # which is its officially supported way to install on Linux.
  services.flatpak = {
    remotes = [
      {
        name = "ladybird";
        location = "https://flatpak.ladybird.org/ladybird.flatpakrepo";
      }
    ];
    packages = [
      {
        appId = "org.ladybird.Ladybird";
        origin = "ladybird";
      }
    ];
  };

  # Adds any missing bookmark (matched by id, anywhere in the tree) to
  # Bookmarks.json; everything else in the file is left alone. Ladybird
  # owns the file and rewrites it, so this seeds rather than manages:
  # removing a bookmark here doesn't delete it there. Close Ladybird
  # before switching, or it may overwrite the file with its own copy.
  home.activation.ladybirdBookmarks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    file="${profile}/Bookmarks.json"
    current='{"version":2,"items":[]}'
    if [ -s "$file" ]; then current=$(cat "$file"); fi

    tmp=$(mktemp)
    printf '%s' "$current" | ${lib.getExe pkgs.jq} -c \
      --argjson new ${lib.escapeShellArg (builtins.toJSON bookmarks)} \
      --argjson now "$(date +%s%3N)" '
        [.. | objects | .id? | strings] as $have
        | .items += [
            $new[]
            | select(.id as $id | $have | index($id) | not)
            | . + { type: "bookmark", dateAdded: $now, lastModified: $now }
          ]
      ' > "$tmp"

    # Only write when a bookmark was actually added.
    if ! [ -s "$file" ] || ! cmp -s "$tmp" <(printf '%s' "$current" | ${lib.getExe pkgs.jq} -c .); then
      run mkdir -p "${profile}"
      run cp "$tmp" "$file"
    fi
    rm -f "$tmp"
  '';
}
