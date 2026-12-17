class Webports < Formula
  desc "List the web servers running on this machine in a table that fits the terminal"
  homepage "https://github.com/jv-k/webports"
  # url and sha256 are rewritten by bump-formula.yml on each new stable tag.
  # The url names the release's source archive, whose bytes never change.
  url "https://github.com/jv-k/webports/releases/download/v0.3.1/webports-0.3.1.tar.gz"
  sha256 "61f36e805bb724396c07fe945bbd6a1f1f170ab06796522717cbd47c1428b7bc"
  license "MIT"
  head "https://github.com/jv-k/webports.git", branch: "main"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/webports --version")

    # A one-line web server: webports must find it and read its title.
    require "socket"
    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    thread = Thread.new do
      loop do
        client = server.accept
        client.readpartial(4096)
        client.write "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nConnection: close\r\n\r\n" \
                     "<title>brew test page</title>"
        client.close
      end
    end
    output = shell_output("#{bin}/webports --json")
    assert_match "\"port\": #{port}", output
    assert_match "brew test page", output
  ensure
    thread&.kill
    server&.close
  end
end
