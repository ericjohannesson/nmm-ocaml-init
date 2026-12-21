.PHONY: default install

default: install

install: nmm-ocaml-init.sh
	mkdir -p ~/bin
	cp nmm-ocaml-init.sh ~/bin/nmm-ocaml-init
	chmod +x ~/bin/nmm-ocaml-init


