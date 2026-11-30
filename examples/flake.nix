{
  description = "Language servers used in the Yocto Neovim slides";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    kconfig-language-server = {
      url = "github:anakin4747/kconfig-language-server";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wksls = {
      url = "github:anakin4747/wksls";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dtls = {
      url = "github:anakin4747/anakins-dtls";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bpfls = {
      url = "git+https://github.com/anakin4747/bpfls?submodules=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      language-server-bitbake = pkgs.callPackage ./language-server-bitbake/package.nix { };
      make-ls = pkgs.callPackage ./make-ls/package.nix { };

      inputPackages = builtins.mapAttrs (_: input: input.packages.${system}.default) {
        inherit (inputs) kconfig-language-server wksls dtls bpfls;
      };

      languageServers = with pkgs; with inputPackages; [
        autotools-language-server
        awk-language-server
        bash-language-server
        language-server-bitbake
        bpfls
        clang-tools
        neocmakelsp
        docker-language-server
        dtls
        kconfig-language-server
        make-ls
	mesonlsp
        zuban
        systemd-language-server
        wksls
        yaml-language-server
      ];
    in
    {
      packages.${system}.default = pkgs.buildEnv {
        name = "language-servers";
        paths = languageServers;
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = languageServers;
      };
    };
}
