cask "warm" do
  version "0.1.0"
  sha256 "efacf57ed7366a5faca824519439c82f9eb1c84c766a6e402b22d7f19638488b"

  url "https://github.com/feynnon/warm/releases/download/v#{version}/Warm-#{version}.zip"
  name "Warm"
  desc "Warmer screen colours at night, scheduled by sunset and sunrise, run from the CLI"
  homepage "https://github.com/feynnon/warm"

  depends_on macos: ">= :ventura"

  app "Warm.app"
  binary "#{appdir}/Warm.app/Contents/MacOS/warm"

  # start the background service (and restart it on upgrades)
  postflight do
    system_command "#{appdir}/Warm.app/Contents/MacOS/warm", args: ["install"]
  end

  uninstall launchctl: "io.github.feynnon.warm",
            delete:    "~/Library/LaunchAgents/io.github.feynnon.warm.plist"

  zap trash: [
    "~/.config/warm",
    "~/Library/Logs/warm.log",
  ]
end
