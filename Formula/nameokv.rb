# typed: false
# frozen_string_literal: true

# Written by `fab homebrew` in NameOcean/nameokv from
# packaging/homebrew/nameokv.rb.in and the release's SHA256SUMS. Don't edit
# by hand: change the template and run `fab homebrew --tag vX.Y.Z`.
class Nameokv < Formula
  desc "Multi-core Redis-protocol-compatible key-value server"
  homepage "https://nameocean.net/nameokv/"
  license "BSD-3-Clause"

  on_macos do
    on_arm do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.2/nameokv-0.1.2-aarch64-apple-darwin.tar.gz"
      sha256 "e086f77ff27724c0167c2c947a053cac4a642fdaee127a4f831cb267566ec529"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.2/nameokv-0.1.2-x86_64-apple-darwin.tar.gz"
      sha256 "2788429daffe9cd95c430eb96f7bb1f3f212d53bcf649c23695d59d213ffe708"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.2/nameokv-0.1.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2a2074448c9361785092dd044f225c1541a4fcd76c2413928b7e54f0800ed7f2"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.2/nameokv-0.1.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "10f164da1dc62e906a47783d5917711bf347554c37675cd89a55f99b5c942e28"
    end
  end

  def install
    bin.install "nameokv-server"
    # The shipped config is for the systemd unit; point it at Homebrew's paths.
    inreplace "nameokv.conf" do |s|
      s.gsub! /^dir .*$/, "dir #{var}/db/nameokv"
      s.gsub! /^logfile .*$/, "logfile \"\""
    end
    etc.install "nameokv.conf"
  end

  # `brew services` makes these itself; running the server by hand needs them too.
  def post_install
    (var/"db/nameokv").mkpath
    (var/"log").mkpath
  end

  service do
    run [opt_bin/"nameokv-server", etc/"nameokv.conf"]
    keep_alive true
    working_dir var/"db/nameokv"
    log_path var/"log/nameokv.log"
    error_log_path var/"log/nameokv.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nameokv-server --version")

    port = free_port
    pid = spawn bin/"nameokv-server", "--port", port.to_s, "--save", "", "--dir", testpath
    reply = nil
    50.times do
      TCPSocket.open("127.0.0.1", port) do |s|
        s.write "PING\r\n"
        reply = s.gets
      end
      break
    rescue Errno::ECONNREFUSED
      sleep 0.1
    end
    assert_equal "+PONG\r\n", reply
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end
