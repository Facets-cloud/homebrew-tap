cask "facets-access" do
  version "0.1.4"
  sha256 "afad2aefe6ad1990433710009ca707d4f632a15d8b83b8899ca45416b7dee7fd"

  url "https://github.com/Facets-cloud/facets-access-releases/releases/download/v#{version}/Facets-Access-#{version}.zip"
  name "Facets Access"
  desc "Facets staff VPN: menu-bar app with its own WireGuard tunnel"
  homepage "https://github.com/Facets-cloud/facets-access-releases"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "Facets Access.app"

  # Ad-hoc signed (no Apple Developer ID yet), so the quarantine flag is removed.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Facets Access.app"]
  end

  # The root helper the app installs on first Connect: stopping its launchd job tears down the
  # tunnel, routes and resolver files; then the helper itself is removed. This also runs on every
  # `brew upgrade` (the old version's stanza), so it must not touch this Mac's VPN key: the key
  # and the log are user data, removed only by `brew uninstall --zap` or the app's
  # "Remove from this Mac". (0.1.2 and 0.1.3 deleted /var/db/facets-access here, so upgrading
  # from them still loses the key once.)
  uninstall launchctl: "cloud.facets.access.daemon",
            quit:      "cloud.facets.access",
            delete:    [
              "/Library/LaunchDaemons/cloud.facets.access.daemon.plist",
              "/Library/PrivilegedHelperTools/facets-accessd",
              "/var/run/facets-access.sock",
            ]

  zap delete: [
        "/Library/Application Support/Facets Access",
        "/var/db/facets-access",
        "/var/log/facets-accessd.log",
      ],
      trash:  "~/Library/Preferences/cloud.facets.access.plist"

  caveats <<~EOS
    Open Facets Access from Applications, then choose "Add this Mac…" in its menu-bar menu.
    This Mac's VPN key is kept by the root helper in /Library/Application Support/Facets Access
    (root only). Upgrades and `brew uninstall` keep it; for a full removal use "Remove from this
    Mac" in the app, or `brew uninstall --zap --cask facets-access`.
    Upgrading from 0.1.2 or 0.1.3 deletes the old key once: choose "Add this Mac…" again.
  EOS
end
