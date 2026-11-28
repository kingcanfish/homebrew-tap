cask "mihobar" do
  arch arm: "apple-silicon", intel: "intel"

  has_core = Dir.glob(File.expand_path("~/Library/Application Support/mihobar/core/*")).any? do |f|
    File.file?(f) && File.executable?(f)
  end
  core_suffix = has_core ? "-no-core" : ""

  version "0.5.4"

  on_arm do
    if has_core
      sha256 "910d47e96b69a61f2f031422de3bda45352f14eee5f1255a502fe0ab68a0a2ba"
    else
      sha256 "c53b3b0550831f8fcbfacf7ccae1dafc2c659e736335f0444573b226f6b3c0ea"
    end
  end
  on_intel do
    if has_core
      sha256 "d8f61284898174f8955ee94e2e05c497171cb54eea4f89567b2a2cf8843f29a1"
    else
      sha256 "1ffd1e8a3bb340d0c4325ab1ae8e0b35975cb5453007dcd89b070cee69177bf0"
    end
  end

  url "https://github.com/kingcanfish/MihoBar/releases/download/v#{version}/MihoBar-#{version}-#{arch}#{core_suffix}.dmg"
  name "MihoBar"
  desc "Lightweight native menu bar network client"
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
