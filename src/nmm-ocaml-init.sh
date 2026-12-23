#!/usr/bin/bash

set -eu

if [ "$#" -ne 1 ]; then
  echo 'usage: nmm-ocaml-init <project-name>'
  exit 1
fi

name="$1"

mkdir "$name"

cd "$name"

# nmm
echo \
"START	PREAMBLE
	auto-numbering=1ai
END	PREAMBLE

TITLE:
	$name

AUTHOR:
	Some Author

DATE:
	auto

This is the default nmm-ocaml-init document.
" > "$name.nmm"

# Makefile
echo \
"
.PHONY: default clean format

default: $name.txt $name.html $name.pdf

clean:
	rm -f *.txt *.html *.pdf iosevka.css

format: $name.nmm
	nmm-ocaml nmm-of-nmm --trim $name.nmm > $name.format.nmm
	mv $name.format.nmm $name.nmm

$name.txt: $name.nmm
	nmm-ocaml txt-of-nmm \\
		$name.nmm > $name.txt

$name.blind.txt: $name.nmm
	nmm-ocaml txt-of-nmm \\
		--blind \\
		$name.nmm > $name.blind.txt

$name.pdf: $name.html
	chromium --headless \\
		--disable-gpu \\
		--no-sandbox \\
		--print-to-pdf=$name.pdf $name.html

$name.blind.pdf: $name.blind.html
	chromium --headless \\
		--disable-gpu \\
		--no-sandbox \\
		--print-to-pdf=$name.blind.pdf $name.blind.html

$name.plain.pdf: $name.plain.html
	chromium --headless \\
		--disable-gpu \\
		--no-sandbox \\
		--print-to-pdf=$name.plain.pdf $name.plain.html

$name.plain.html: $name.nmm
	nmm-ocaml html-of-nmm \\
		$name.nmm > $name.plain.html

$name.html: $name.iosevka.html
	make-subset-font-css $name.iosevka.html $name.iosevka.html \\
		> $name.html

$name.blind.html: $name.blind.iosevka.html
	make-subset-font-css $name.blind.iosevka.html $name.blind.iosevka.html \\
		> $name.blind.html

$name.iosevka.html: $name.nmm $name.css iosevka.css
	nmm-ocaml html-of-nmm \\
		--internal-css $name.css \\
		--internal-css iosevka.css \\
		$name.nmm | insert-links-and-images > $name.iosevka.html

$name.blind.iosevka.html: $name.nmm $name.css iosevka.css
	nmm-ocaml html-of-nmm \\
		--blind \\
		--internal-css $name.css \\
		--internal-css iosevka.css \\
		$name.nmm | insert-links-and-images > $name.blind.iosevka.html

iosevka.css:
	iosevka-custom-css 'iosevka' > iosevka.css
	echo '.doc { font-family : iosevka; }' >> iosevka.css
	echo '@media print { html { font-family : iosevka; } }' >> iosevka.css
" > Makefile

# .gitignore
echo \
"
*.txt
*.html
*.pdf
iosevka.css
" > .gitignore

# css
echo \
'
/* default nmm-ocaml-init stylesheet */

.doc {
  background-color : #eee;
  padding : 10mm;
}

.txt_unit_emph {
  text-decoration : none;
  font-style : italic;
}

.blk.qtn {
  font-style : italic;
  margin-right : 6ch;
}

.THM p {
  font-style : italic;
}

.LMA p {
  font-style : italic;
}

.bib_custom > .blk_itm_lbl {
  float : left;
}

.bib_custom > .blk_itm_lbl::after {
  content: ": ";
}


@media print {

 .doc {
    background-color : white;
    padding : 0;
  }

}
' > "$name.css"

# flake.nix
echo \
"
{
  description = \"$name\";

  inputs = {
    nixpkgs.url = \"github:nixos/nixpkgs/nixos-26.05\";

    nmm-ocaml = {
      url = \"github:ericjohannesson/nmm-ocaml\";
      inputs.nixpkgs.follows = \"nixpkgs\";
    };

    insert-links-and-images = {
      url = \"github:ericjohannesson/insert-links-and-images\";
      inputs.nixpkgs.follows = \"nixpkgs\";
    };

    iosevka-custom = {
      url = \"github:ericjohannesson/iosevka-custom-fixed-sans-extended\";
      inputs.nixpkgs.follows = \"nixpkgs\";
    };

    make-subset-font-css = {
      url = \"github:ericjohannesson/make-subset-font-css\";
      inputs.nixpkgs.follows = \"nixpkgs\";
      inputs.iosevka-custom.follows = \"iosevka-custom\";
    };
  };

  outputs = inputs: {
    devShells = builtins.mapAttrs (system: pkgs: {
      default = pkgs.callPackage ./shell.nix { inherit inputs; };
    }) inputs.nixpkgs.legacyPackages;

  };
}
" > flake.nix

# shell.nix
echo \
"
{ pkgs ? import <nixpkgs> { }, inputs, ... }:

let
  flakes = builtins.mapAttrs (key: value:
    value.packages.\${pkgs.stdenv.hostPlatform.system}.default
  ) inputs;
in

pkgs.mkShell {
  packages = [
    flakes.nmm-ocaml
    flakes.insert-links-and-images
    flakes.iosevka-custom
    flakes.make-subset-font-css
    pkgs.ungoogled-chromium
  ];
  shellHook = ''
    export PS1=\"($name-shell) \$PS1\";
  '';
}
" > shell.nix

# README.md
echo \
"# $name

To get started with the project, first run
\`\`\`
nix develop
\`\`\`
This will create shell where you can run
\`\`\`
make [<target>]
\`\`\`
" > README.md
