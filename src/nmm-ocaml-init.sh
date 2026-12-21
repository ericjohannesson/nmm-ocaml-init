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

This is the default nmm-ocaml-init document.
" > "$name.nmm"

# Makefile
echo \
"
.PHONY: default clean format

default: $name.txt $name.html #$name.pdf

$name.txt: $name.nmm
	nmm-ocaml txt-of-nmm \\
		$name.nmm > $name.txt

$name.html: $name.nmm $name.css
	nmm-ocaml html-of-nmm \\
		--internal-css $name.css \\
		$name.nmm | insert-links-and-images > $name.html

$name.pdf: $name.html
	chromium --headless \\
		--disable-gpu \\
		--print-to-pdf=$name.pdf $name.html

clean:
	rm -f $name.txt $name.html $name.pdf

format: $name.nmm
	nmm-ocaml nmm-of-nmm --trim $name.nmm > $name.temp
	mv $name.temp $name.nmm
" > Makefile

# .gitignore
echo \
"
$name.txt
$name.html
$name.pdf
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
