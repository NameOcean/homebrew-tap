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
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.3/nameokv-0.1.3-aarch64-apple-darwin.tar.gz"
      sha256 "fa21e3cd3965eafb9b0b982b214f51dc00c9903ed785b43870b966ab16e6ea68"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.3/nameokv-0.1.3-x86_64-apple-darwin.tar.gz"
      sha256 "a71dac86ffb1ddc6dc1999cb9cde9c8f8b1d7c1213c59e4672373342aadc6936"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.3/nameokv-0.1.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "f24b046b639df0224fa0b546bc3a6528c28bb70f09c60bb8eba86a681383ce83"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.3/nameokv-0.1.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ba5fd67b97d586294fb5e69233052e900e1a508e087aa7576e7b0754bbfc5ffb"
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
