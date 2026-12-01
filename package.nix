# The HTTPWall static release build for Nix.
{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.1.0";
  sources = {
    x86_64-linux = {
      arch = "amd64";
      hash = "sha256-ujd7rC43Mmbr9K3dB9OqsjQ6TAERMmi6N5PNnCmhNYc=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-B3ydDMF64P5nCxVQXeNHAUbNsh3nsnrdw5iBi0iTugI=";
    };
  };
  src =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "httpwall: no build for ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "httpwall";
  inherit version;
  src = fetchurl {
    url = "https://get.httpwall.com/releases/${version}/httpwall-${version}-linux-${src.arch}.tar.gz";
    inherit (src) hash;
  };
  dontBuild = true;
  dontStrip = true;
  installPhase = ''
    mkdir -p $out/bin $out/lib $out/share
    cp -a usr/lib/httpwall $out/lib/httpwall
    cp -a usr/share/doc $out/share/doc
    ln -s $out/lib/httpwall/bin/httpwall $out/bin/httpwall
    ln -s $out/lib/httpwall/bin/httpwall-firewall $out/bin/httpwall-firewall
  '';
  meta = {
    description = "HTTPWall L7 protection script: WAF, bot checks, flood defense";
    homepage = "https://httpwall.com/";
    # Freeware under the HTTPWall EULA: the unmodified binaries may be redistributed, the source is closed.
    license = lib.licenses.unfreeRedistributable;
    platforms = builtins.attrNames sources;
    mainProgram = "httpwall";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
