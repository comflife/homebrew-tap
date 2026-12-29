class Noctex < Formula
  desc "Native macOS LaTeX editor with PDF preview and Git collaboration"
  homepage "https://github.com/comflife/noctex"
  url "https://github.com/comflife/noctex.git",
      tag:      "v0.1.1",
      revision: "0d4dd2c92ffc291cf2c2dde412e1f18c7adbfdae"
  license "PolyForm-Strict-1.0.0"

  depends_on macos: :sonoma

  def install
    # SwiftPM cannot start a nested sandbox inside Homebrew's build sandbox.
    ENV["CLANG_MODULE_CACHE_PATH"] = buildpath/".module-cache"
    inreplace "Scripts/build_app.sh", "swift build -c", "swift build --disable-sandbox -c"
    system "Scripts/build_app.sh", "release"
    libexec.install "dist/Noctex.app"
    bin.install_symlink libexec/"Noctex.app/Contents/MacOS/noctex-mcp"
    (bin/"noctex").write <<~SH
      #!/bin/sh
      exec /usr/bin/open -a "#{opt_libexec}/Noctex.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Run 'noctex' to launch the app or 'noctex /path/to/paper' to open a project.
      Typesetting requires Tectonic (brew install tectonic) or a TeX distribution.
    EOS
  end

  test do
    assert_equal "noctex-mcp #{version}", shell_output("#{bin}/noctex-mcp --version").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", libexec/"Noctex.app"
  end
end
