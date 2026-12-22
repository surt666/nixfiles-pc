# Prebuilt npm release (zero deps); nixpkgs lags behind at 2.1142.0.
{ stdenvNoCC, fetchurl, nodejs, makeWrapper }:
stdenvNoCC.mkDerivation rec {
  pname = "aws-cdk-cli";
  version = "2.1151.0";
  src = fetchurl {
    url = "https://registry.npmjs.org/aws-cdk/-/aws-cdk-${version}.tgz";
    hash = "sha512-4oR/AQfajnFs5x69z/u6qgsimrG9Wv5feqjCqnhIbdojRqJKnAJBW8lqFgV/+7BWfptKlZyByM/3f33Dgy0D0A==";
  };
  nativeBuildInputs = [ makeWrapper ];
  installPhase = ''
    mkdir -p $out/lib/aws-cdk $out/bin
    cp -r . $out/lib/aws-cdk
    makeWrapper ${nodejs}/bin/node $out/bin/cdk --add-flags $out/lib/aws-cdk/bin/cdk
  '';
  meta.mainProgram = "cdk";
}
