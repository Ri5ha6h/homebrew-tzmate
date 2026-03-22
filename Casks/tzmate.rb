cask "tzmate" do
  version "1.0.0"
  sha256 "ee08aa7ff1ceac6ca66d4b9adf69cfff2e08f922f84c6e50f1aec575e7d38ab0"

  url "https://github.com/Ri5ha6h/homebrew-tzmate/releases/download/v#{version}/tzmate-#{version}.dmg"
  name "tzmate"
  desc "Menu bar app to check time across curated timezones"
  homepage "https://github.com/Ri5ha6h/homebrew-tzmate"

  depends_on macos: ">= :ventura"

  app "tzmate.app"

  zap trash: [
    "~/Library/Preferences/com.ri5ha6h.tzmate.plist",
    "~/Library/Caches/com.ri5ha6h.tzmate",
  ]
end
