class Tapey < Formula
  include Language::Python::Shebang

  desc "Put a local HTML page online: private, commentable, on your own Cloudflare"
  homepage "https://github.com/feynnon/tapey"
  url "https://github.com/feynnon/tapey/releases/download/v1.3.0/tapey-1.3.0.tar.gz"
  sha256 "224614aa57e836fd85c746f522baba13ccd1eec14887dce04e3e3ec46da52798"
  license "MIT"

  uses_from_macos "python"

  def install
    # On a Mac the system's Python, whatever pyenv or conda put first in the PATH.
    python = OS.mac? ? "/usr/bin/python3" : "/usr/bin/env python3"
    rewrite_shebang python_shebang_rewrite_info(python), "tapey"
    libexec.install "tapey", "worker.js", "ui.js", "agent-rule.md", "package.json"
    bin.install_symlink libexec/"tapey"
  end

  def caveats
    <<~EOS
      Set it up once, in about three minutes:
        tapey setup
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tapey --version")
    (testpath/"page.html").write "<title>Hello</title><h1>Hello</h1>"
    assert_match "run: tapey setup", shell_output("#{bin}/tapey page.html 2>&1", 1)

    # Gets as far as the first call to Cloudflare, so all files are in place.
    conf = testpath/".config/tapey"
    conf.mkpath
    (conf/"account.json").write '{"id":"none","host":"none.invalid"}'
    (conf/"cloudflare-token").write "none"
    ENV["CLOUDFLARE_API_BASE_URL"] = "http://localhost:1"
    assert_match "can't reach Cloudflare", shell_output("#{bin}/tapey page.html 2>&1", 1)
  end
end
