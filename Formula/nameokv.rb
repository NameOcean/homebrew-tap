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
      url "https://github.com/NameOcean/nameokv/releases/download/v0.2.0/nameokv-0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "d4dafe3442d79446c716ddcdf7fdf1604851175a568aadb15e171d1fde96f3e0"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.2.0/nameokv-0.2.0-x86_64-apple-darwin.tar.gz"
      sha256 "d54742bde558612095b5090420f11139879777ead2c52bf754ad2206f2635db7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.2.0/nameokv-0.2.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b817ae8d578d9b72209e3dcccbd5443b674b0a7d4b82f6d46720c2dda1a60d79"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.2.0/nameokv-0.2.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "08cef4bc2c5bfe236e4aec9f52677e97eb2789a912558a6207e4139132868ab1"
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
