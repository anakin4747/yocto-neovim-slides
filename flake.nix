{
  description = "Configuring Neovim for Yocto Development - slides";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = with pkgs; [
          marp-cli
          chromium
          gnumake
          unzip
          libreoffice
          poppler-utils
        ];
        # marp-cli renders PDFs through a Chromium-based browser
        CHROME_PATH = "${pkgs.chromium}/bin/chromium";
      };
    };
}
