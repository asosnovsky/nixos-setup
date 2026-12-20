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
  version = "1.100.1";

  src = fetchurl {
    url = "https://registry.npmjs.org/command-code/-/command-code-${version}.tgz";
    hash = "sha512-dlVKpkppFIQqGQvJslAb/9QIBBfhbL8Jq+6Qt783uq/8aJ6gk0rNt2WMtBQmkRjbQku5qLyQhiDghUuhhxh7FQ==";
  };

  postPatch = ''
    cp ${./package.json} package.json
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-QsrJTYyDZZ8Vom4lLdT2YjL4YG24jMDT4aGVwW7BiNQ=";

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
