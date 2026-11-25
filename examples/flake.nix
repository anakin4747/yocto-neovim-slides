{
  description = "Language servers used in the Yocto Neovim slides";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    make-ls = {
      url = "path:./make-ls";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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

  outputs = { nixpkgs, make-ls, kconfig-language-server, wksls, dtls, bpfls, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      language-server-bitbake = pkgs.callPackage ./language-server-bitbake/package.nix { };

      make-language-server = pkgs.runCommand "make-language-server" { } ''
        mkdir -p $out/bin
        ln -s ${make-ls.packages.${system}.default}/bin/make-ls $out/bin/make-language-server
      '';

      languageServers = with pkgs; [
        autotools-language-server
        awk-language-server
        bash-language-server
        language-server-bitbake
        bpfls.packages.${system}.default
        clang-tools
        neocmakelsp
        docker-language-server
        dtls.packages.${system}.default
        kconfig-language-server.packages.${system}.default
        make-language-server
        zuban
        systemd-language-server
        wksls.packages.${system}.default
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
