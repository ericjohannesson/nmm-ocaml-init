
{
  description = "A toolkit for producing documents with nmm-ocaml";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    nmm-ocaml = {
      url = "github:ericjohannesson/nmm-ocaml";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    insert-links-and-images = {
      url = "github:ericjohannesson/insert-links-and-images";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    iosevka-custom = {
      url = "github:ericjohannesson/iosevka-custom-fixed-sans-extended";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    make-subset-font-css = {
      url = "github:ericjohannesson/make-subset-font-css";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.iosevka-custom.follows = "iosevka-custom";
    };
  };

  outputs = inputs: 

  let mypkgs =
    builtins.mapAttrs (system: pkgs: {
        gnumake = pkgs.gnumake;
        chromium = pkgs.ungoogled-chromium;
        nmm-ocaml = inputs.nmm-ocaml.packages.${system}.default;
        insert-links-and-images = inputs.insert-links-and-images.packages.${system}.default;
        iosevka-custom = inputs.iosevka-custom.packages.${system}.default;
        make-subset-font-css = inputs.make-subset-font-css.packages.${system}.default;
        nmm-ocaml-init = pkgs.callPackage ./default.nix { };
    }) inputs.nixpkgs.legacyPackages;
  in
  {
    packages = builtins.mapAttrs (system: pkgs: {
      default = pkgs.symlinkJoin {
        name = "nmm-ocaml-utils";
        paths = with mypkgs.${system}; [
          gnumake
          chromium
          nmm-ocaml
          insert-links-and-images
          iosevka-custom
          make-subset-font-css
          nmm-ocaml-init
        ];
      };

    }) inputs.nixpkgs.legacyPackages;

  };
}



