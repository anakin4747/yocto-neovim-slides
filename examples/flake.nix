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

  outputs = { nixpkgs, kconfig-language-server, wksls, dtls, bpfls, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      language-server-bitbake = pkgs.callPackage ./language-server-bitbake/package.nix { };
      make-ls = pkgs.callPackage ./make-ls/package.nix { };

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
        make-ls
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
