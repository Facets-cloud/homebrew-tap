cask "facets-access" do
  version "0.1.3"
  sha256 "afe54816377ccdfa34739477097c291983a5023d4a69189d6cbd29ce3c76cfbf"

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
  # tunnel, routes and resolver files; then its files are removed.
  uninstall launchctl: "cloud.facets.access.daemon",
            quit:      "cloud.facets.access",
            delete:    [
              "/Library/LaunchDaemons/cloud.facets.access.daemon.plist",
              "/Library/PrivilegedHelperTools/facets-accessd",
              "/var/db/facets-access",
              "/var/log/facets-accessd.log",
              "/var/run/facets-access.sock",
            ]

  zap trash: "~/Library/Preferences/cloud.facets.access.plist"

  caveats <<~EOS
    Open Facets Access from Applications, then choose "Add this Mac…" in its menu-bar menu.
    This Mac's VPN key is kept by the root helper (/var/db/facets-access, root only); uninstalling
    deletes it. From 0.1.1, the first Connect moves the key out of your login Keychain.
  EOS
end
