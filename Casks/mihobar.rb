cask "mihobar" do
  arch arm: "apple-silicon", intel: "intel"

  has_core = Dir.glob(File.expand_path("~/Library/Application Support/mihobar/core/*")).any? do |f|
    File.file?(f) && File.executable?(f)
  end
  core_suffix = has_core ? "-no-core" : ""

  version "0.5.6"

  on_arm do
    if has_core
      sha256 "d9a5a9ed4725517c57eed506a0aad4480af388346e42dce1f95878fff6e25de2"
    else
      sha256 "b66ebd75125e0322a65db2f2dab19f21c697b37ba5c2d399cbefb94c4d6586e1"
    end
  end
  on_intel do
    if has_core
      sha256 "cb5dd8bf29901bf62c7abb4720e2e6776abe567e43e6578cde328769cdc0b7b8"
    else
      sha256 "95cf5b431bea26de6ec57df4a2af721a649803f9d9d7d7ab07a9b7a9e9e03173"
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
