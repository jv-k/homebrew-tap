class Verbump < Formula
  desc "Release tool for Git projects: SemVer bump, CHANGELOG, tag, push"
  homepage "https://github.com/jv-k/VerBump"
  url "https://github.com/jv-k/VerBump/archive/refs/tags/v4.5.0.tar.gz"
  sha256 "59170be619d6ecc61b22b0eba40dff951aa873696cc48950ac9c58c40f977cc1"
  license "MIT"

  depends_on "bash"
  depends_on "jq"

  def install
    inreplace "verbump.sh", %r{\A#!/bin/bash}, "#!#{formula_opt_bin("bash")}/bash"
    # verbump.sh resolves its real path (realpath), then sources lib/*.sh and
    # reads package.json from that directory — keep all three together.
    libexec.install "verbump.sh", "lib", "package.json"
    bin.install_symlink libexec/"verbump.sh" => "VerBump"
  end

  test do
    assert_match "VerBump #{version}", shell_output("#{bin}/VerBump --version")
    system bin/"VerBump", "--help"
  end
end
