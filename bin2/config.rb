if ENV['DOCKER'] == "true"
  $base="/home/scta-rdf"
  $fuseki="/home/fuseki/apache-jena-fuseki-4.9.0"
  $fuseki_builds="/home/scta-rdf/fuseki-builds"
  $textfilesbase="/home/scta-rdf/data/scta-texts/"
  $shacommand="sha1sum"
  $saxoncommand="saxon"
else
  $base="/Users/jcwitt/Projects/scta/scta-rdf"
  #$fuseki="/Users/jcwitt/Applications/fuseki/apache-jena-fuseki-2.3.1"
  #$fuseki="/Users/jcwitt/Applications/fuseki/apache-jena-fuseki-3.14.0"
  $fuseki="/Users/jcwitt/Applications/fuseki/apache-jena-fuseki-4.9.0"
  #$fuseki_builds="/Users/jcwitt/Projects/scta/scta-builds"
  $fuseki_builds="/Users/jcwitt/Projects/scta/scta-rdf/fuseki-builds"
  $textfilesbase="/Users/jcwitt/Projects/scta/scta-rdf/data/scta-texts/"
  $shacommand="shasum"
  $saxoncommand="/Users/jcwitt/Projects/scta/scta-rdf/saxon9.6/bin/saxon"
  #revert back to 9.6 because of this issue https://saxonica.plan.io/issues/4752
  #$saxoncommand="saxon"
end

# For tests: another data folder, another server
if ENV["SCTA_RDF_BASE"]
  $base = ENV["SCTA_RDF_BASE"]
  $textfilesbase = "#{$base}/data/scta-texts/"
end
$xsl = File.expand_path("../xsl_stylesheets", __dir__)
$fuseki_service = ENV.fetch("FUSEKI_SERVICE", "http://localhost:3030/ds")
