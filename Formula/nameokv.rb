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
      url "https://github.com/NameOcean/nameokv/releases/download/v0.3.0/nameokv-0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "9b7cea2ee4459f2f1cbf1ed374f75ee3a06df57fc6fd6d392de7d9b9eb0d2b4a"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.3.0/nameokv-0.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "670fa593cea639c88573876d7bff682bf15c16ec1472b47557870b10ff322c16"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.3.0/nameokv-0.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "dab91950ce40525c4a2e8d070f6ac98c001f4a4ed7139563dc963255ddb19659"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.3.0/nameokv-0.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "e01a3e42b34070664130f4c15cb4d282ea1fcc84ce06df22e8700f405856e16e"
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
