# A launcher entry that starts Firefox on a profile kept inside ~/Personal, so
# personal bookmarks, cookies and history stay encrypted at rest. The normal
# Firefox entry is untouched.

{ config, pkgs, ... }:

{
  xdg.desktopEntries.firefox-personal = {
    name = "Firefox Personal";
    genericName = "Web Browser";
    comment = "Personal Firefox profile (data in ~/Personal)";
    exec = "firefox --profile ${config.home.homeDirectory}/Personal/.mozilla/firefox/personal %u";
    icon = "firefox";
    terminal = false;
    categories = [
      "Network"
      "WebBrowser"
    ];
    mimeType = [
      "text/html"
      "text/xml"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ];
  };

  # ── PassFF native messaging host ──────────────────────────────────────────
  # Lets the PassFF extension run `pass`. Firefox looks for the manifest in this
  # fixed place for every profile.
  home.file.".mozilla/native-messaging-hosts/passff.json".source =
    "${pkgs.passff-host}/lib/mozilla/native-messaging-hosts/passff.json";
}
