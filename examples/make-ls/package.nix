{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "make-ls";
  version = "0.1.26";

  src = fetchFromGitHub {
    owner = "owenrumney";
    repo = "make-ls";
    rev = "v${version}";
    hash = "sha256-C/6IRKdrOQQjrx//OWM51oid/LnuyW7/Njk0EPv3wHA=";
  };

  # upstream pins a patch-level go version newer than nixpkgs may have
  postPatch = ''
    sed -i 's/^go .*/go 1.26/' go.mod
  '';

  vendorHash = "sha256-HJYqbYDN7HslR4Zar2JnO/xbwgKFffH8tMrUAHYnzFU=";

  subPackages = [ "cmd/make-ls" ];

  ldflags = [ "-s" "-w" ];

  meta = {
    description = "Language server for Makefiles";
    homepage = "https://github.com/owenrumney/make-ls";
    license = lib.licenses.mit;
    mainProgram = "make-ls";
  };
}
