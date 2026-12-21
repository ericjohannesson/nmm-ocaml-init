.PHONY: default clean install

default:
	@echo 'No default target'

bin: src/nmm-ocaml-init.sh
	mkdir -p bin
	cp src/nmm-ocaml-init.sh bin/nmm-ocaml-init
	chmod +x bin/nmm-ocaml-init

install: bin
	mkdir -p ~/bin
	cp -f bin/* ~/bin/

test: src/nmm-ocaml-init.sh
	bash src/nmm-ocaml-init.sh 'test'

clean:
	git clean -fdX
