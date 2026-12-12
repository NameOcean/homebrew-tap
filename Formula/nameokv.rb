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
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.0/nameokv-0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "f22baee8c9a2ebdb79d4245ccac7828b194732254643a1c05d92b3fbb656fdc4"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.0/nameokv-0.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "7f446e64f237a5f493fb705357308632e37504defe7e97070207fc6ab00a847e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.0/nameokv-0.1.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "3e460bfd9b4aa352b57d3a4ec49d2d7ae25bd17c582c500e1ea15c8c42399f2c"
    end
    on_intel do
      url "https://github.com/NameOcean/nameokv/releases/download/v0.1.0/nameokv-0.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "b9a58e111eb90cc2b429c149c7b3b822ccb886d7da172eaf52631c8fb89744cc"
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
