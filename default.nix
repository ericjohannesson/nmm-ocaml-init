{ pkgs ? import <nixpkgs> { }, ... }:

pkgs.stdenv.mkDerivation {

  pname = "nmm-ocaml-init";

  version = "0";

  src = ./.;

  buildPhase = ''
    make bin
  '';

  installPhase = ''
    mkdir -p $out
    cp -r bin $out/
  '';

}


