class RsyncSidekick < Formula
  desc "Propagate file renames, moves, and timestamp changes before rsync"
  homepage "https://github.com/m-manu/rsync-sidekick"
  url "https://github.com/m-manu/rsync-sidekick/archive/refs/tags/v2.11.0.tar.gz"
  sha256 "86b1ef62483e519fdba7120e8155d68706cc5d5d99ac16d613bc8d9992478195"
  license "Apache-2.0"
  head "https://github.com/m-manu/rsync-sidekick.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  test do
    src = testpath/"src"
    dst = testpath/"dst"
    src.mkpath
    dst.mkpath

    (src/"vacation.jpg").write "photo-bytes"
    (dst/"holiday.jpg").write "photo-bytes"

    output = shell_output("#{bin}/rsync-sidekick --dry-run #{src} #{dst}")
    assert_match "dry run", output, ignore_case: true
    assert_match "holiday.jpg", output

    list = shell_output("#{bin}/rsync-sidekick --list #{src} #{dst}")
    assert_match "vacation.jpg", list
  end
end
