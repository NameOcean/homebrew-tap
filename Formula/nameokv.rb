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
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.1/nameokv-0.1.1-aarch64-apple-darwin.tar.gz"
      sha256 "ca6f211514310955825db9d89c46fb502c3dd08566d779d436da272af63f514f"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.1/nameokv-0.1.1-x86_64-apple-darwin.tar.gz"
      sha256 "cf47d3ee6ffed2073d088cf702109c4f446078b92ac5db540d9746566085c5c3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.1/nameokv-0.1.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "1c7b5e464c7018030164a3c720aeb834c1894d6b451448d6e7c78dad983b0465"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.1/nameokv-0.1.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "e24ff79ea901d7cfab1249260452de14565ee2dcb45b4e30394bc0c0636d215f"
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
