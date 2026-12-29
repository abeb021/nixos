# Bloodshot CLI — code-first film studio written in Blood (prebuilt Linux x86_64 release).
# https://github.com/anomalyco/bloodshot
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wayland,
  libxkbcommon,
  libxcb,
  harfbuzz,
  fontconfig,
  freetype,
  libGLU,
  libGL,
  fribidi,
  libexif,
  cairo,
  ffmpeg_8,
  zlib,
  libpng,
  vulkan-loader,
}:

stdenv.mkDerivation rec {
  pname = "bloodshot";
  version = "0.1.1";

  src = fetchurl {
    url = "https://anoma.ly/release/bloodshot/files/81e318b5fcd81b150e132d4a982801979933cabb27cb2b17d537fe5045decb1f/bloodshot-${version}-linux-x64.tar.gz";
    hash = "sha256-geMYtfzYGxUOEy1KmCgBl5kzyrsnyysX1Tf+UEXeyx8=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    wayland
    libxkbcommon
    libxcb
    harfbuzz
    fontconfig
    freetype
    libGLU
    libGL
    fribidi
    libexif
    cairo
    (lib.getLib ffmpeg_8)
    zlib
    libpng
    vulkan-loader
  ];

  runtimeDependencies = [ vulkan-loader ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 bloodshot "$out/bin/bloodshot"
    install -Dm644 LICENSE "$out/share/licenses/${pname}/LICENSE"
    install -Dm644 THIRD-PARTY-NOTICES.md "$out/share/doc/${pname}/THIRD-PARTY-NOTICES.md"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Code-first film studio written in Blood";
    homepage = "https://github.com/anomalyco/bloodshot";
    license = licenses.mit;
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "bloodshot";
  };
}
