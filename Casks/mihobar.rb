cask "mihobar" do
  arch arm: "apple-silicon", intel: "intel"

  has_core = Dir.glob(File.expand_path("~/Library/Application Support/mihobar/core/*")).any? do |f|
    File.file?(f) && File.executable?(f)
  end
  core_suffix = has_core ? "-no-core" : ""

  version "0.5.5"

  on_arm do
    if has_core
      sha256 "17f127fd4ac1799a9de11468ed9dcaf57937b155011091c03b9414563a51e45e"
    else
      sha256 "a1324165bc9a3ce5f633badcdb3f20471a91318734697ca5d919078af4319473"
    end
  end
  on_intel do
    if has_core
      sha256 "9546d19c1135adf7184e04afa6a2cecad03c49a5219b3f40090719123dba2b35"
    else
      sha256 "4d6323d64880ab24d6fc38deb89c629ce3e690703e81f26bd6f3bb12fcbba174"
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
