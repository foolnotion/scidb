{ lib, stdenv, fetchurl, fetchFromGitHub, llvmPackages }:

let
  version = "14";
  network = fetchurl {
    url = "https://github.com/jhonnold/berserk/releases/download/${version}/berserk-9b84c340af7e.nn";
    hash = "sha256-m4TDQK9+RfbgfwBGI1zLMn9K4IQMjuLEuXuZEh5cUIQ=";
  };
in
stdenv.mkDerivation {
  pname = "berserk";
  inherit version;

  src = fetchFromGitHub {
    owner = "jhonnold";
    repo = "berserk";
    rev = version;
    hash = "sha256-UxgKCXNV8NqFlciPKhParq7OwufxeQEUvy0Vz7llI/U=";
  };

  nativeBuildInputs = [ llvmPackages.clang ];

  preConfigure = ''
    cd src
    substituteInPlace makefile \
      --replace-fail native x86-64-v3 \
      --replace-fail ': download-network' ':'
    cp ${network} berserk-9b84c340af7e.nn
  '';

  makeFlags = [ "ARCH=avx2" "VERSION=${version}" ];

  buildPhase = ''
    runHook preBuild
    make all ARCH=avx2 VERSION=${version}
    runHook postBuild
  '';

  installPhase = ''
    install -Dm755 berserk "$out/bin/berserk"
    install -Dm644 berserk-9b84c340af7e.nn "$out/bin/berserk-9b84c340af7e.nn"
  '';

  meta = {
    description = "Strong open-source UCI chess engine";
    homepage = "https://github.com/jhonnold/berserk";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
  };
}
