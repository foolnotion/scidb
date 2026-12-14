{ lib, stdenv, fetchFromGitHub }:

stdenv.mkDerivation rec {
  pname = "koivisto";
  version = "9.0";

  src = fetchFromGitHub {
    owner = "Luecx";
    repo = "Koivisto";
    rev = "v${version}";
    hash = "sha256-X/wAhMrUhabugA7jFZRWDzoio/9v8/yk60OkJuo7260=";
    fetchSubmodules = true;
  };

  preConfigure = ''
    cd src_files
    substituteInPlace makefile \
      --replace-fail native x86-64-v3 \
      --replace-fail ': updateNetwork' ':'
  '';

  makeFlags = [ "PEXT=0" "POPCNT=1" "AVX=1" "AVX2=1" "PGO=0" ];

  installPhase = ''
    rm -f ../bin/*.gcda
    install -Dm755 ../bin/* "$out/bin/koivisto"
  '';

  meta = {
    description = "Strong open-source UCI chess engine";
    homepage = "https://github.com/Luecx/Koivisto";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
  };
}
