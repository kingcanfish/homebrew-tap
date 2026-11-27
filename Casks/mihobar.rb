cask "mihobar" do
  arch arm: "apple-silicon", intel: "intel"

  has_core = Dir.glob(File.expand_path("~/Library/Application Support/mihobar/core/*")).any? do |f|
    File.file?(f) && File.executable?(f)
  end
  core_suffix = has_core ? "-no-core" : ""

  version "0.5.2"

  on_arm do
    sha256 has_core ? "8e39358d3f7ab53eeae15580d167b99cdae83a01891b7c39c95ea51482f6b2fb" \
                    : "37e756e3182e31cbe7e16205a25fd967f1bf2746e71822c232d41fc306b7f6c1"
  end
  on_intel do
    sha256 has_core ? "630b746f532afc4383f8d9e9a28ce699b69915ed3158820d5e41586ab73e6d1e" \
                    : "7c5fc3a190bd6540f67d685bcf7c0f6733e2a478fa8d067e1f13977f247f90c3"
  end

  url "https://github.com/kingcanfish/MihoBar/releases/download/v#{version}/MihoBar-#{version}-#{arch}#{core_suffix}.dmg"
  name "MihoBar"
  desc "Lightweight native macOS menu bar network client"
  homepage "https://github.com/kingcanfish/MihoBar"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "MihoBar.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/MihoBar.app"]
  end

  uninstall_postflight_steps do
    run "/bin/launchctl", args: ["bootout", "system/com.mihobar.helper"],
        sudo: true, must_succeed: false
    run "/bin/rm",
        args: ["-f", "/Library/LaunchDaemons/com.mihobar.helper.plist",
               "/Library/PrivilegedHelperTools/com.mihobar.helper",
               "/Library/PrivilegedHelperTools/com.mihobar.helper.version"],
        sudo: true, must_succeed: false
  end

  uninstall launchctl: "com.mihobar.helper",
            quit:      "com.mihobar"

  zap trash: [
    "~/Library/Application Support/com.mihobar",
    "~/Library/Caches/com.mihobar",
    "~/Library/Preferences/com.mihobar.plist",
  ]
end
