cask "mihobar" do
  arch arm: "apple-silicon", intel: "intel"

  has_core = Dir.glob(File.expand_path("~/Library/Application Support/mihobar/core/*")).any? do |f|
    File.file?(f) && File.executable?(f)
  end
  core_suffix = has_core ? "-no-core" : ""

  version "0.5.7"

  on_arm do
    if has_core
      sha256 "fa23dc08bb3840edf6f0b48dd9e7d346c933e1af42fb25aeb1e03030209d9b26"
    else
      sha256 "aa66d67dfd8c4ff8eccedd7af38b7df1084c008aadf43b9b4f9e5c86b88d490e"
    end
  end
  on_intel do
    if has_core
      sha256 "bd2d49501dadb59d0c76d34541115ba218bf3481c11c95aec181466f2600307e"
    else
      sha256 "053288cc271a19f27fc5e2ebb8779eeecb9c5cca49ae609513514624065eda3e"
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
