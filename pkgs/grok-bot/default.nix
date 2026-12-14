{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, makeShellWrapper
, electron_43-bin
, addDriverRunpath
, xdg-utils
}:

# Grok Bot desktop agent (https://x.ai/bot). Proprietary Electron app, .deb.
#
# The 1.3.0 deb bundles Electron 43.8.9. Native addons are N-API, so this runs
# app.asar on nixpkgs electron_43-bin instead of patching upstream's Electron.
# If a bump moves to a new Electron major, change electron_43-bin to match
# (`strings` the deb's `opt/Grok Bot/grok-bot` for `Electron/X.Y.Z`).
#
# Bump with ./update.sh. The stable URL is commit-addressed, so a version
# argument only applies when the feed is currently publishing that version.

let
  inherit (stdenv.hostPlatform) system;

  pname = "grok-bot";
  version = "1.11.1";
  commitSha = "67ecf8bbbfe86f0920c3e9f52850c082312efed2";
  hashes = {
    x86_64-linux = "sha256-AGyd4pda+t1o/v7Gp6EIqTBMUFZnhtMnUm9gY5yKr4M=";
    aarch64-linux = "sha256-EqR0JCuz/1bOw4RqmPQdfIA+ArfTY8/FP9IEoiShM+E=";
  };

  archTag = {
    x86_64-linux = "x64";
    aarch64-linux = "arm64";
  };
  debArch = {
    x86_64-linux = "amd64";
    aarch64-linux = "arm64";
  };
in
stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://downloads.cursor.com/grokbot/stable/${commitSha}/linux/${archTag.${system}}/grok-bot_${version}_${debArch.${system}}.deb";
    hash = hashes.${system} or (throw "Unsupported system: ${system}");
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeShellWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/grok-bot"
    cp -a "opt/Grok Bot/resources/app.asar" "$out/share/grok-bot/"
    cp -a "opt/Grok Bot/resources/app.asar.unpacked" "$out/share/grok-bot/"
    chmod -R u+w "$out/share/grok-bot"

    cp -r usr/share/icons "$out/share/"
    install -Dm644 usr/share/applications/grok-bot.desktop \
      "$out/share/applications/grok-bot.desktop"
    if ! grep -q '^Exec=' "$out/share/applications/grok-bot.desktop"; then
      echo "error: grok-bot.desktop has no Exec= line" >&2
      exit 1
    fi
    # Keep "--" so a grokbot:// or sand:// URL is not parsed as an Electron flag.
    sed -i "s|^Exec=.*|Exec=$out/bin/grok-bot -- %U|" \
      "$out/share/applications/grok-bot.desktop"

    runHook postInstall
  '';

  preFixup = ''
    makeShellWrapper ${lib.getExe electron_43-bin} "$out/bin/grok-bot" \
      --add-flags "$out/share/grok-bot/app.asar" \
      --add-flags --class=grok-bot \
      --add-flags --name=grok-bot \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --prefix LD_LIBRARY_PATH : ${addDriverRunpath.driverLink}/lib \
      --prefix XDG_DATA_DIRS : "$out/share" \
      --set-default CHROME_DESKTOP grok-bot.desktop \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"

    ln -s grok-bot "$out/bin/sand"
  '';

  meta = {
    description = "Grok Bot desktop agent";
    homepage = "https://x.ai/bot";
    downloadPage = "https://x.ai/bot";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "grok-bot";
  };
}
