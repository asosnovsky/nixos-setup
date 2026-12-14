{ lib
, buildNpmPackage
, fetchurl
, autoPatchelfHook
, stdenv
}:

# Command Code (commandcode.ai) CLI, from the npm release. dist/ is prebuilt.
# The npm package.json lists private dev deps (@commandcode/*) that npm can't
# fetch, so we ship our own package.json (devDependencies and scripts removed)
# and a package-lock.json made from it.
#
# To bump: run ./update.sh [<version>] (sets src hash, remakes both files,
# resets npmDepsHash), then build once and paste the hash from the "got:" line.

buildNpmPackage rec {
  pname = "command-code";
  version = "1.96.1";

  src = fetchurl {
    url = "https://registry.npmjs.org/command-code/-/command-code-${version}.tgz";
    hash = "sha512-tZ9ylDyXNzcVOKZwcAVEE2FOgkDF3GPagWNHttk0HzV5pnsXymC7TwilZ8WB5bpnnxCULhjNBaiGsaaNX/tjeA==";
  };

  postPatch = ''
    cp ${./package.json} package.json
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-QXmiU6UBeF2OxYCihfy2T7I76PSQKJrbF0tg292lsDo=";

  dontNpmBuild = true;

  # Clipboard addon (@crosscopy/clipboard) is a prebuilt .node; rg is static.
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  meta = {
    description = "Command Code, a coding agent CLI";
    homepage = "https://commandcode.ai";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "cmd";
  };
}
