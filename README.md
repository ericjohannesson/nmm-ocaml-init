# nmm-ocaml-utils

All the tools you need for producing documents with nmm-ocaml,
including a custom iosevka font.

To install the tools using nix with flakes, run
```
nix profile add github:ericjohannesson/nmm-ocaml-utils
```
Once the custom iosevka font has compiled (which may take a while),
get started with a project by running
```
nmm-ocaml-init <project-name>
```
This will create a folder named <project-name> with the following structure:
```
<project-name>
    ├── flake.nix
    ├── .gitignore
    ├── Makefile
    ├── README.md
    ├── shell.nix
    ├── <project-name>.css
    └── <project-name>.nmm
```
