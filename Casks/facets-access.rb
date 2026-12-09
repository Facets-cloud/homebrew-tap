cask "facets-access" do
  version "0.1.0"
  sha256 "e79dbed2709b9864ad7d7b4a8c6e92a74839f047b2be1c68cb09ee244aa7bc81"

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
              "/var/log/facets-accessd.log",
              "/var/run/facets-access.sock",
            ]

  zap trash: "~/Library/Preferences/cloud.facets.access.plist"

  caveats <<~EOS
    Open Facets Access from Applications, then choose "Add this Mac…" in its menu-bar menu.
    The device key stays in your login Keychain ("Facets Access WireGuard key"). Remove it with
    "Remove from this Mac…" in the app before uninstalling, or delete it in Keychain Access.
  EOS
end
