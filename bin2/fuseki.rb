require "net/http"
require "uri"

# Requests to Fuseki's graph store. Used in place of Jena's s-put, s-post and s-delete, which have a fixed 60 s write
# timeout: too short for large graphs such as quotes.rdf.
module Fuseki
  # Seconds to wait for the server to take the data, and then to answer. A large graph can take many minutes.
  TIMEOUT = Integer(ENV.fetch("FUSEKI_TIMEOUT", "7200"))

  CONTENT_TYPES = {
    ".rdf" => "application/rdf+xml",
    ".ttl" => "text/turtle;charset=utf-8",
    ".jsonld" => "application/ld+json"
  }

  # Each returns nil if it worked, else a one-line message.
  def self.put(graph, file)
    send_file(Net::HTTP::Put, graph, file)
  end

  def self.post(graph, file)
    send_file(Net::HTTP::Post, graph, file)
  end

  def self.delete(graph)
    # 404: there is no such graph, which is what was wanted
    request(Net::HTTP::Delete, graph) { |response| response.is_a?(Net::HTTPNotFound) }
  end

  def self.send_file(method, graph, file)
    type = CONTENT_TYPES[File.extname(file)]
    # a file called just ".rdf" has no extname
    type ||= CONTENT_TYPES[File.basename(file)]
    return "unknown file type" if type.nil?
    return "no such file" if !File.file?(file)
    File.open(file, "rb") do |body|
      request(method, graph, { "Content-Type" => type, "Content-Length" => body.size.to_s }, body)
    end
  end

  def self.request(method, graph, headers = {}, body = nil)
    uri = URI("#{$fuseki_service}/data")
    uri.query = URI.encode_www_form("graph" => "http://scta.info/graph/#{graph}")
    http = Net::HTTP.new(uri.host, uri.port, nil)
    http.open_timeout = 30
    http.write_timeout = TIMEOUT
    http.read_timeout = TIMEOUT
    http.max_retries = 0 # a retry would send the rest of a file that is already partly read
    req = method.new(uri.request_uri, headers)
    req.body_stream = body if body
    response = http.start { http.request(req) }
    return nil if response.is_a?(Net::HTTPSuccess) || (block_given? && yield(response))
    "#{response.code} #{response.message} #{response.body}".gsub(/\s+/, " ").strip[0, 400]
  rescue StandardError => e
    "#{e.class}: #{e.message}".gsub(/\s+/, " ")
  end
end
